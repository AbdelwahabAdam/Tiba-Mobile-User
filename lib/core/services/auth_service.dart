import 'api_service.dart';
import 'token_storage.dart';
import 'device_id_service.dart';
import '../utils/app_logger.dart';
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import '../config/api_config.dart';

class TokenRefreshResult {
  final bool success;
  final bool shouldLogout;
  final int? statusCode;

  const TokenRefreshResult({
    required this.success,
    required this.shouldLogout,
    this.statusCode,
  });
}

class AuthService {
  static Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    await ApiService.authDio.post(
      '/auth/reset-password',
      data: {'email': email, 'code': code, 'new_password': newPassword},
    );
  }

  static Future<Map<String, dynamic>> login(
    String email,
    String password, {
    String? deviceUid,
  }) async {
    final deviceId = await DeviceIdService.getOrCreateDeviceId();
    print("******************************************************************");
    print({
      'email': email,
      'password': password,
      if (deviceUid != null && deviceUid.isNotEmpty) 'device_uid': deviceUid,
      'device_id': deviceId,
      'device_name': _deviceName,
    });
    print(ApiConfig.baseUrl);
    print("******************************************************************");
    final res = await ApiService.authDio.post(
      '/auth/login',
      data: {
        'email': email,
        'password': password,
        if (deviceUid != null && deviceUid.isNotEmpty) 'device_uid': deviceUid,
        'device_id': deviceId,
        'device_name': _deviceName,
      },
    );

    await TokenStorage.save('access_token', res.data['access_token']);
    await TokenStorage.save('refresh_token', res.data['refresh_token']);
    await TokenStorage.save('role', res.data['user']['role']);

    return res.data;
  }

  static Future<void> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    String? phoneNumber,
    String? businessName,
    String? location,
    String? deviceUid,
  }) async {
    await ApiService.authDio.post(
      '/auth/register',
      data: {
        'first_name': firstName,
        'last_name': lastName,
        'email': email,
        'password': password,
        if (phoneNumber != null && phoneNumber.isNotEmpty)
          'phone_number': phoneNumber,
        if (businessName != null && businessName.isNotEmpty)
          'business_name': businessName,
        if (location != null && location.isNotEmpty) 'location': location,
        if (deviceUid != null && deviceUid.isNotEmpty) 'device_uid': deviceUid,
      },
    );
  }

  static Future<TokenRefreshResult> refreshTokenWithResult() async {
    final refresh = await TokenStorage.read('refresh_token');
    if (refresh == null) {
      return const TokenRefreshResult(success: false, shouldLogout: true);
    }

    final deviceId = await DeviceIdService.getOrCreateDeviceId();

    appLogger.d('Attempting token refresh');

    try {
      final res = await ApiService.authDio.post(
        '/auth/refresh',
        data: {'refresh_token': refresh, 'device_id': deviceId},
      );

      await TokenStorage.save('access_token', res.data['access_token']);
      await TokenStorage.save('refresh_token', res.data['refresh_token']);

      return const TokenRefreshResult(success: true, shouldLogout: false);
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;

      appLogger.w(
        'Token refresh failed',
        error: 'status=$statusCode body=${e.response?.data}',
      );

      // 400/401 means refresh token/session is invalid and user must re-login.
      if (statusCode == 400 || statusCode == 401) {
        return TokenRefreshResult(
          success: false,
          shouldLogout: true,
          statusCode: statusCode,
        );
      }

      // Other failures are transient (network/server), avoid hard logout.
      return TokenRefreshResult(
        success: false,
        shouldLogout: false,
        statusCode: statusCode,
      );
    } catch (e) {
      appLogger.w('Token refresh failed', error: e);
      return const TokenRefreshResult(success: false, shouldLogout: false);
    }
  }

  static Future<bool> refreshToken() async {
    final result = await refreshTokenWithResult();
    return result.success;
  }

  static Future<bool> tryAutoLogin() async {
    final access = await TokenStorage.read('access_token');
    final refresh = await TokenStorage.read('refresh_token');

    if (access == null || refresh == null) {
      appLogger.d('No stored tokens – redirecting to login');
      return false;
    }

    return refreshToken();
  }

  static Future<bool> logoutCurrentDevice() async {
    final refresh = await TokenStorage.read('refresh_token');
    final deviceId = await DeviceIdService.getOrCreateDeviceId();

    try {
      await ApiService.dio.post(
        '/auth/logout',
        data: {
          ...?(refresh == null ? null : {'refresh_token': refresh}),
          'device_id': deviceId,
        },
      );
      return true;
    } catch (e) {
      appLogger.w(
        'Logout request failed; clearing local session only',
        error: e,
      );
      return false;
    } finally {
      await TokenStorage.clear();
    }
  }

  static Future<bool> logoutAllDevices() async {
    try {
      await ApiService.dio.post('/auth/logout-all');
      return true;
    } catch (e) {
      appLogger.w(
        'Logout-all request failed; clearing local session only',
        error: e,
      );
      return false;
    } finally {
      await TokenStorage.clear();
    }
  }

  static Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    await ApiService.dio.post(
      '/auth/change-password',
      data: {'old_password': oldPassword, 'new_password': newPassword},
    );
  }

  static Future<void> deleteAccount() async {
    await ApiService.dio.delete('/auth/delete-account');
    await TokenStorage.clear();
  }

  static String get _deviceName => switch (defaultTargetPlatform) {
    TargetPlatform.android => 'android-user',
    TargetPlatform.iOS => 'ios-user',
    TargetPlatform.windows => 'windows-user',
    TargetPlatform.macOS => 'macos-user',
    TargetPlatform.linux => 'linux-user',
    _ => 'unknown-user',
  };
}
