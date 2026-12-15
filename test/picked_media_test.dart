import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:iran_app/data/uploader.dart';

void main() {
  test('each kind maps to the API value the backend stores', () {
    final bytes = Uint8List(10);
    expect(PickedMedia(MediaKind.photo, bytes, 'a.jpg').apiKind, 'PHOTO');
    expect(PickedMedia(MediaKind.video, bytes, 'a.mp4').apiKind, 'VIDEO');
    expect(PickedMedia(MediaKind.audio, bytes, 'a.m4a').apiKind, 'AUDIO');
  });

  test('sizes read in KB or MB', () {
    expect(PickedMedia(MediaKind.video, Uint8List(512 * 1024), 'v.mp4').sizeLabel, '512 KB');
    expect(PickedMedia(MediaKind.video, Uint8List(3 * 1024 * 1024 + 300000), 'v.mp4').sizeLabel, '3.3 MB');
  });
}
