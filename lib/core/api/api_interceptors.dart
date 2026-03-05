import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:couples_app/core/api/endpoints.dart';

const String _kAccessTokenKey = 'access_token';
const String _kRefreshTokenKey = 'refresh_token';

class AuthInterceptor extends Interceptor {
  final FlutterSecureStorage _storage;

  AuthInterceptor(this._storage);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _storage.read(key: _kAccessTokenKey);
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }
}

class TokenRefreshInterceptor extends Interceptor {
  final Dio _dio;
  final FlutterSecureStorage _storage;
  final void Function() _onLogout;

  bool _isRefreshing = false;
  final List<_QueuedRequest> _pendingRequests = [];

  TokenRefreshInterceptor({
    required Dio dio,
    required FlutterSecureStorage storage,
    required void Function() onLogout,
  })  : _dio = dio,
        _storage = storage,
        _onLogout = onLogout;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode != 401) {
      return handler.next(err);
    }

    final requestOptions = err.requestOptions;

    if (requestOptions.path == Endpoints.refresh ||
        requestOptions.path == Endpoints.login) {
      return handler.next(err);
    }

    if (_isRefreshing) {
      final completer = Completer<Response>();
      _pendingRequests.add(_QueuedRequest(requestOptions, completer));
      try {
        final response = await completer.future;
        return handler.resolve(response);
      } catch (e) {
        return handler.next(err);
      }
    }

    _isRefreshing = true;

    try {
      final refreshToken = await _storage.read(key: _kRefreshTokenKey);
      if (refreshToken == null || refreshToken.isEmpty) {
        _clearAndLogout();
        return handler.next(err);
      }

      final refreshDio = Dio(BaseOptions(baseUrl: Endpoints.baseUrl));
      final response = await refreshDio.post(
        Endpoints.refresh,
        data: {'refreshToken': refreshToken},
      );

      final newAccessToken = response.data['accessToken'] as String;
      final newRefreshToken = response.data['refreshToken'] as String;

      await _storage.write(key: _kAccessTokenKey, value: newAccessToken);
      await _storage.write(key: _kRefreshTokenKey, value: newRefreshToken);

      requestOptions.headers['Authorization'] = 'Bearer $newAccessToken';
      final retryResponse = await _dio.fetch(requestOptions);

      for (final pending in _pendingRequests) {
        pending.options.headers['Authorization'] = 'Bearer $newAccessToken';
        try {
          final pendingResponse = await _dio.fetch(pending.options);
          pending.completer.complete(pendingResponse);
        } catch (e) {
          pending.completer.completeError(e);
        }
      }
      _pendingRequests.clear();
      _isRefreshing = false;

      return handler.resolve(retryResponse);
    } on DioException catch (_) {
      _pendingRequests.clear();
      _isRefreshing = false;
      _clearAndLogout();
      return handler.next(err);
    } catch (_) {
      _pendingRequests.clear();
      _isRefreshing = false;
      _clearAndLogout();
      return handler.next(err);
    }
  }

  Future<void> _clearAndLogout() async {
    await _storage.delete(key: _kAccessTokenKey);
    await _storage.delete(key: _kRefreshTokenKey);
    _onLogout();
  }
}

class _QueuedRequest {
  final RequestOptions options;
  final Completer<Response> completer;

  _QueuedRequest(this.options, this.completer);
}
