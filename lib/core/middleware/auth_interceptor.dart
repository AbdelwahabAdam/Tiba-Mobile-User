import 'dart:async';
import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response;
import '../config/api_config.dart';
import '../services/token_storage.dart';
import '../services/auth_service.dart';
import '../services/device_id_service.dart';
import '../services/local_storage.dart';
import '../utils/app_logger.dart';
import '../../config/app_routes.dart';

class AuthInterceptor extends Interceptor {
  static bool _isRefreshing = false;
  static final List<Completer<String?>> _waiters = [];
  static DateTime? _lastTransientNoticeAt;
  static const Set<String> _authBypassPaths = {
    '/auth/login',
    '/auth/register',
    '/auth/refresh',
    '/auth/forgot-password',
    '/auth/reset-password',
  };

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await TokenStorage.read('access_token');
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';

      final deviceId = await DeviceIdService.getOrCreateDeviceId();
      options.headers['X-Device-Id'] = deviceId;
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode != 401) {
      handler.next(err);
      return;
    }

    final path = err.requestOptions.path;
    appLogger.w(
      'Received 401 response',
      error:
          'path=$path method=${err.requestOptions.method} body=${err.response?.data}',
    );

    if (_authBypassPaths.contains(path)) {
      appLogger.d('Skipping refresh for auth endpoint: $path');
      handler.next(err);
      return;
    }

    if (_isRefreshing) {
      // Another request triggered a refresh – wait then retry
      final waiter = Completer<String?>();
      _waiters.add(waiter);
      try {
        final newToken = await waiter.future;
        if (newToken == null) throw Exception('Refresh failed');
        handler.resolve(await _retry(err.requestOptions, newToken));
      } catch (_) {
        handler.next(err);
      }
      return;
    }

    _isRefreshing = true;
    appLogger.d('Access token expired – attempting refresh');

    try {
      final refreshResult = await AuthService.refreshTokenWithResult();

      if (!refreshResult.success) {
        if (refreshResult.shouldLogout) {
          appLogger.w('Token refresh failed (invalid session) – logging out');
          await _forceLogout();
        } else {
          appLogger.w(
            'Token refresh failed (transient) – keeping session',
            error: 'status=${refreshResult.statusCode}',
          );
          _showTransientRefreshNotice();
        }
        _notifyWaiters(null);
        handler.next(err);
        return;
      }

      final newToken = await TokenStorage.read('access_token');
      appLogger.d('Token refreshed – retrying original request');

      _notifyWaiters(newToken);
      handler.resolve(await _retry(err.requestOptions, newToken));
    } catch (e) {
      appLogger.e('Token refresh threw an error', error: e);
      await _forceLogout();
      _notifyWaiters(null);
      handler.next(err);
    } finally {
      _isRefreshing = false;
    }
  }

  void _notifyWaiters(String? token) {
    for (final c in _waiters) {
      if (token != null) {
        c.complete(token);
      } else {
        c.complete(null);
      }
    }
    _waiters.clear();
  }

  void _showTransientRefreshNotice() {
    final now = DateTime.now();
    final last = _lastTransientNoticeAt;

    // Avoid spamming users when many requests fail together.
    if (last != null && now.difference(last) < const Duration(seconds: 12)) {
      return;
    }

    _lastTransientNoticeAt = now;

    if (Get.currentRoute == Routes.login) return;

    Get.snackbar(
      'Connection issue',
      'Session refresh failed due to network/server issue. Please try again.',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 3),
    );
  }

  Future<Response<dynamic>> _retry(
    RequestOptions options,
    String? token,
  ) async {
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
      final deviceId = await DeviceIdService.getOrCreateDeviceId();
      options.headers['X-Device-Id'] = deviceId;
    }
    final retryDio = Dio(BaseOptions(baseUrl: ApiConfig.baseUrl));
    return retryDio.request(
      options.path,
      options: Options(
        method: options.method,
        headers: options.headers,
        responseType: options.responseType,
        contentType: options.contentType,
      ),
      data: options.data,
      queryParameters: options.queryParameters,
    );
  }

  Future<void> _forceLogout() async {
    await TokenStorage.clear();
    await LocalStorage.saveUserLoggedIn(false);
    if (Get.currentRoute != Routes.login) {
      Get.offAllNamed(Routes.login);
    }
  }
}
