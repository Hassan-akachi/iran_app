import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Offline mode: the last good answer for each of the main screens is kept on the phone. When
/// the network is down, that copy is served (marked as such) and the app shows an offline
/// banner instead of error screens. Changes still need a connection.
///
/// Stored in SharedPreferences (localStorage on the web), with a size budget so a huge family
/// can't fill the phone. Cleared on logout: one person's family data must not stay on a phone
/// that someone else logs in on.
class OfflineCache {
  OfflineCache._();
  static final instance = OfflineCache._();

  /// true while the last request reached the server. The offline banner listens to this.
  static final online = ValueNotifier<bool>(true);

  static const _prefix = 'iran.offline.';
  static const _indexKey = 'iran.offline.index';
  static const maxEntryChars = 600 * 1024;
  static const maxTotalChars = 3 * 1024 * 1024;

  /// GET endpoints worth keeping: what people open most when the signal drops.
  static final _worthKeeping = [
    RegExp(r'^/families$'),
    RegExp(r'^/families/[^/]+$'),
    RegExp(r'^/families/[^/]+/(graph|map|calendar|dues|generations)$'),
    RegExp(r'^/families/[^/]+/(dues|events)/[^/]+$'),
    RegExp(r'^/families/[^/]+/persons/[^/]+/remembrance$'),
    RegExp(r'^/families/[^/]+/memories$'), // first page only (see key)
    // Health records are deliberately NOT kept: sensitive data stays on the server.
    RegExp(r'^/me$'),
    RegExp(r'^/me/notifications$'),
  ];

  /// The cache key for a request, or null if it isn't kept. Paged memory requests after the
  /// first page aren't kept.
  static String? keyFor(RequestOptions o) {
    if (o.method != 'GET') return null;
    final path = o.path.split('?').first;
    if (!_worthKeeping.any((r) => r.hasMatch(path))) return null;
    if (o.queryParameters['cursor'] != null) return null;
    final query = (o.queryParameters.entries.toList()..sort((a, b) => a.key.compareTo(b.key)))
        .map((e) => '${e.key}=${e.value}')
        .join('&');
    return query.isEmpty ? path : '$path?$query';
  }

  /// Which entries to drop so the newest fit in [budget]: oldest first. Pure, unit tested.
  static List<String> evictions(List<({String key, int size})> newestFirst, int budget) {
    var total = 0;
    final drop = <String>[];
    for (final e in newestFirst) {
      total += e.size;
      if (total > budget) drop.add(e.key);
    }
    return drop;
  }

  Future<void> put(String key, Object? data) async {
    final text = jsonEncode(data);
    if (text.length > maxEntryChars) return;
    final prefs = await SharedPreferences.getInstance();
    final index = prefs.getStringList(_indexKey) ?? [];
    index
      ..remove(key)
      ..insert(0, key);
    await prefs.setString('$_prefix$key', text);
    final sized = [for (final k in index) (key: k, size: prefs.getString('$_prefix$k')?.length ?? 0)];
    for (final k in evictions(sized, maxTotalChars)) {
      index.remove(k);
      await prefs.remove('$_prefix$k');
    }
    await prefs.setStringList(_indexKey, index);
  }

  Future<Object?> get(String key) async {
    final text = (await SharedPreferences.getInstance()).getString('$_prefix$key');
    return text == null ? null : jsonDecode(text);
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    for (final k in prefs.getStringList(_indexKey) ?? const <String>[]) {
      await prefs.remove('$_prefix$k');
    }
    await prefs.remove(_indexKey);
    online.value = true;
  }

  static bool isNetworkError(DioException e) =>
      e.type == DioExceptionType.connectionError ||
      e.type == DioExceptionType.connectionTimeout ||
      e.type == DioExceptionType.sendTimeout ||
      (e.type == DioExceptionType.unknown && e.response == null);
}

/// Saves good answers; when the network fails, answers from the saved copy.
class OfflineInterceptor extends Interceptor {
  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    OfflineCache.online.value = true;
    final key = OfflineCache.keyFor(response.requestOptions);
    if (key != null && response.statusCode == 200) {
      OfflineCache.instance.put(key, response.data); // not awaited: never slows the screen down
    }
    handler.next(response);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    if (!OfflineCache.isNetworkError(err)) {
      if (err.response != null) OfflineCache.online.value = true; // the server answered
      return handler.next(err);
    }
    OfflineCache.online.value = false;
    final key = OfflineCache.keyFor(err.requestOptions);
    final saved = key == null ? null : await OfflineCache.instance.get(key);
    if (saved == null) return handler.next(err);
    handler.resolve(Response<dynamic>(
      requestOptions: err.requestOptions,
      data: saved,
      statusCode: 200,
      headers: Headers.fromMap({'x-from-cache': ['true']}),
    ));
  }
}
