import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';

import '../core/api_client.dart';
import 'iran_api.dart';

/// A photo chosen on the device but NOT uploaded yet. The bytes stay in memory so the screen can
/// show a preview (Image.memory) and the user can change or remove it before tapping Save.
class PickedImage {
  PickedImage(this.bytes, this.name);

  final Uint8List bytes;
  final String name;
}

/// What a memory can carry. Photos are Cloudinary "image" resources; videos and voice notes are
/// "video" resources (voice notes are delivered as MP3).
enum MediaKind { photo, video, audio }

/// A photo, video or voice note chosen or recorded on the device but NOT uploaded yet.
/// [localPath] lets the screen preview it (play a voice note) before Save; on web it's a blob: URL.
class PickedMedia {
  PickedMedia(this.kind, this.bytes, this.name, {this.localPath, this.duration});

  factory PickedMedia.photo(PickedImage p) => PickedMedia(MediaKind.photo, p.bytes, p.name);

  final MediaKind kind;
  final Uint8List bytes;
  final String name;
  final String? localPath;
  final Duration? duration;

  String get apiKind => switch (kind) { MediaKind.photo => 'PHOTO', MediaKind.video => 'VIDEO', MediaKind.audio => 'AUDIO' };

  String get sizeLabel {
    final mb = bytes.length / (1024 * 1024);
    return mb >= 1 ? '${mb.toStringAsFixed(1)} MB' : '${(bytes.length / 1024).round()} KB';
  }
}

/// Picking and uploading are separate steps:
///   pick   → preview on screen, change your mind freely (nothing leaves the phone)
///   upload → only when Save is tapped, straight to Cloudinary:
///            1. ask our API for a signature (it checks your role and picks the family's folder)
///            2. send the file + signature to Cloudinary
///            3. Cloudinary answers with a public_id, which we save on the person/memory/family
class Uploader {
  Uploader(this._api);

  final IranApi _api;
  final _picker = ImagePicker();
  final _cloudinary = Dio(BaseOptions(receiveTimeout: const Duration(minutes: 2)));

  /// null if the user cancelled.
  Future<PickedImage?> pickOne({ImageSource source = ImageSource.gallery}) async {
    final file = await _picker.pickImage(source: source, maxWidth: 2000, imageQuality: 85);
    if (file == null) return null;
    return PickedImage(await file.readAsBytes(), file.name); // readAsBytes works on web too
  }

  Future<List<PickedImage>> pickMany({int limit = 10}) async {
    // image_picker requires a limit of at least 2; extra picks are dropped below.
    final files = await _picker.pickMultiImage(maxWidth: 2000, imageQuality: 85, limit: limit < 2 ? 2 : limit);
    return [for (final f in files.take(limit)) PickedImage(await f.readAsBytes(), f.name)];
  }

  /// Largest video Ìran accepts (Cloudinary's free plan allows 100 MB; we keep uploads phone-friendly).
  static const maxVideoBytes = 50 * 1024 * 1024;

  /// Pick a video from the gallery, or record one (camera, 3 minutes at most).
  /// Throws [ApiException] with a friendly message if it's too big.
  Future<PickedMedia?> pickVideo({ImageSource source = ImageSource.gallery}) async {
    final file = await _picker.pickVideo(source: source, maxDuration: const Duration(minutes: 3));
    if (file == null) return null;
    final size = await file.length();
    if (size > maxVideoBytes) {
      throw ApiException('That video is ${(size / 1048576).toStringAsFixed(0)} MB. Videos can be up to 50 MB '
          '(about 3 minutes); trim it and try again.');
    }
    return PickedMedia(MediaKind.video, await file.readAsBytes(), file.name, localPath: file.path);
  }

  /// Uploads one picked image and returns its Cloudinary public_id.
  Future<String> upload(String familyId, PickedImage image) => uploadBytes(familyId, image.bytes, image.name);

  /// Uploads a memory photo, video or voice note as a protected file and returns its public_id.
  /// Readers later get short-lived links from the API, never the file's address.
  Future<String> uploadMedia(String familyId, PickedMedia media, {void Function(double)? onProgress}) =>
      uploadBytes(familyId, media.bytes, media.name, onProgress: onProgress, protect: true);

  /// The signature is for Cloudinary's "auto" endpoint, so the same call takes images, video and audio.
  Future<String> uploadBytes(String familyId, Uint8List bytes, String name,
      {void Function(double)? onProgress, bool protect = false}) async {
    final sig = await _api.uploadSignature(familyId, protect: protect);
    final form = FormData.fromMap({
      'file': MultipartFile.fromBytes(bytes, filename: name),
      'api_key': sig.apiKey,
      'timestamp': sig.timestamp.toString(),
      'folder': sig.folder,
      'signature': sig.signature,
      // Signed by our server together with the rest, so it can't be dropped on the way.
      if (sig.type != null) 'type': sig.type!,
    });
    try {
      final res = await _cloudinary.post(
        sig.uploadUrl,
        data: form,
        onSendProgress: onProgress == null
            ? null
            : (sent, total) {
                if (total > 0) onProgress(sent / total);
              },
      );
      return (res.data as Map<String, dynamic>)['public_id'] as String;
    } on DioException catch (e) {
      final msg = (e.response?.data is Map) ? (e.response!.data['error']?['message'] as String?) : null;
      throw ApiException(msg ?? 'Upload failed. Check your connection and try again.');
    }
  }
}
