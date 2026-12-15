import 'package:dio/dio.dart';

import 'offline.dart';

import 'config.dart';
import 'token_store.dart';

/// A clean error the UI can show. Built from the API's ProblemDetail JSON:
///   { "status": 422, "detail": "That would make someone their own ancestor" }
class ApiException implements Exception {
  ApiException(this.message, {this.status});

  final String message;
  final int? status;

  factory ApiException.from(DioException e) {
    final data = e.response?.data;
    final status = e.response?.statusCode;
    if (data is Map) {
      final errors = data['errors'];
      if (errors is Map && errors.isNotEmpty) {
        return ApiException(errors.entries.map((x) => '${x.key} ${x.value}').join('\n'), status: status);
      }
      if (data['detail'] is String) return ApiException(data['detail'] as String, status: status);
    }
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError) {
      return ApiException(OfflineCache.online.value
          ? "Can't reach the server. If it was asleep, try again in a minute."
          : "You're offline. You can look around what you saw last; changes need a connection.");
    }
    return ApiException('Something went wrong (${status ?? 'no response'})', status: status);
  }

  @override
  String toString() => message;
}

/// Dio with two jobs done in an interceptor, so no screen ever thinks about tokens:
///  1. add "Authorization: Bearer <access token>" to every request
///  2. when a request gets 401 (access token expired), use the refresh token ONCE,
///     save the new pair and replay the request.
///
/// QueuedInterceptorsWrapper handles errors one at a time. If five requests fail with 401
/// together, the first one refreshes; the other four see the token already changed and just
/// retry. Without the queue, five refreshes would race and, with rotation, log the user out.
class ApiClient {
  ApiClient(this._tokens, {required this.onSessionExpired}) {
    final options = BaseOptions(
      baseUrl: '${AppConfig.apiUrl}/api/v1',
      // Render's free server sleeps; waking up takes about a minute.
      connectTimeout: const Duration(seconds: 75),
      receiveTimeout: const Duration(seconds: 75),
      contentType: 'application/json',
    );
    dio = Dio(options);
    _plain = Dio(options);
    dio.interceptors.add(QueuedInterceptorsWrapper(onRequest: _onRequest, onError: _onError));
    dio.interceptors.add(OfflineInterceptor()); // last good answers for offline use
  }

  final TokenStore _tokens;
  final void Function() onSessionExpired;
  late final Dio dio;
  late final Dio _plain; // no interceptors: used for refresh and retries

  Future<void> _onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    if (!options.path.startsWith('/auth/')) {
      final token = await _tokens.accessToken();
      if (token != null) options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  Future<void> _onError(DioException e, ErrorInterceptorHandler handler) async {
    final request = e.requestOptions;
    final unauthorized = e.response?.statusCode == 401;
    if (!unauthorized || request.path.startsWith('/auth/') || request.extra['retried'] == true) {
      handler.next(e);
      return;
    }

    // Step 1: make sure we hold a fresh access token. Failure here means the session is over.
    String? access;
    try {
      // Another queued request may already have refreshed: then just retry with the new token.
      final usedHeader = request.headers['Authorization'];
      access = await _tokens.accessToken();
      if (access == null || usedHeader == 'Bearer $access') {
        final refresh = await _tokens.refreshToken();
        if (refresh == null) throw StateError('no refresh token');
        final res = await _plain.post('/auth/refresh', data: {'refreshToken': refresh});
        access = res.data['accessToken'] as String;
        await _tokens.save(access, res.data['refreshToken'] as String);
      }
    } catch (err) {
      // Only a REJECTED refresh ends the session; a network blip (server asleep) must not log you out.
      final rejected = err is StateError || (err is DioException && err.response?.statusCode == 401);
      if (rejected) {
        await _tokens.clear();
        onSessionExpired();
      }
      handler.next(e);
      return;
    }

    // Step 2: replay the original request once. Its own errors (403, 422...) go to the caller.
    request.headers['Authorization'] = 'Bearer $access';
    request.extra['retried'] = true;
    try {
      handler.resolve(await _plain.fetch(request));
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }
}
