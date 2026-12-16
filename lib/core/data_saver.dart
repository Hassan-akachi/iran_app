import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Data saver: smaller, more compressed photos (for prepaid data and slow networks).
class DataSaver {
  DataSaver._();

  static final on = ValueNotifier<bool>(false);
  static const _key = 'iran.dataSaver';

  static Future<void> load() async {
    on.value = (await SharedPreferences.getInstance()).getBool(_key) ?? false;
  }

  static Future<void> set(bool value) async {
    on.value = value;
    await (await SharedPreferences.getInstance()).setBool(_key, value);
  }

  /// The URL to load for a picture shown [width] logical pixels wide. Cloudinary resizes and
  /// recompresses on the fly when the delivery URL asks for it: f_auto picks WebP/AVIF where
  /// supported, q_auto:eco trades a little quality for much smaller files. Other URLs pass through.
  static String image(String url, {required double width}) => lite(url, width: width, saver: on.value);

  /// Pure version, unit tested.
  static String lite(String url, {required double width, required bool saver}) {
    // Memory files come as our own signed links (/api/v1/media/...): the API passes the size on.
    if (url.contains('/api/v1/media/')) {
      final px = ((width * (saver ? 1 : 2)) / 100).ceil() * 100;
      return '$url${url.contains('?') ? '&' : '?'}w=$px${saver ? '&eco=1' : ''}';
    }
    const marker = '/upload/';
    if (!url.contains('res.cloudinary.com') || !url.contains(marker)) return url;
    // 2× for sharp screens normally; 1× in data saver. Rounded up to 100 px so caches are shared.
    final px = ((width * (saver ? 1 : 2)) / 100).ceil() * 100;
    final t = saver ? 'f_auto,q_auto:eco,w_$px' : 'f_auto,q_auto,w_$px';
    final i = url.indexOf(marker) + marker.length;
    return '${url.substring(0, i)}$t/${url.substring(i)}';
  }
}
