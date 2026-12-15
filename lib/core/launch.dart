import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens phone calls, maps and social profiles in the right app.
class Launch {
  /// "+234 803 123 4567" → tel:+2348031234567 (opens the dialler, the user taps call).
  static Future<void> call(BuildContext context, String phone) =>
      _open(context, Uri(scheme: 'tel', path: phone.replaceAll(RegExp(r'[^0-9+]'), '')));

  static Future<void> map(BuildContext context, String address) => _open(
        context,
        Uri.https('www.google.com', '/maps/search/', {'api': '1', 'query': address}),
      );

  /// Social links: externalApplication opens the Instagram/X/WhatsApp app when installed,
  /// otherwise the browser.
  static Future<void> web(BuildContext context, String url) {
    final uri = Uri.tryParse(url);
    // The API only stores http(s) links; check again so a bad link can never run anything.
    if (uri == null || !(uri.scheme == 'https' || uri.scheme == 'http')) return Future.value();
    return _open(context, uri);
  }

  static Future<void> _open(BuildContext context, Uri uri) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok) messenger.showSnackBar(SnackBar(content: Text('Could not open $uri')));
  }
}
