import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_routes.dart';
import '../core/services/auth_service.dart';
import '../core/utils/app_logger.dart';

class AuthGateController extends GetxController {
  bool _navigated = false;

  @override
  void onReady() {
    super.onReady();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    if (_navigated) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final localLoggedIn = prefs.getBool('isLoggedIn') ?? false;
      final hasValidSession = await AuthService.tryAutoLogin().timeout(
        const Duration(seconds: 7),
      );

      _navigated = true;

      if (localLoggedIn && hasValidSession) {
        Get.offAllNamed(Routes.home);
      } else {
        await prefs.setBool('isLoggedIn', false);
        Get.offAllNamed(Routes.splash);
      }
    } catch (e, st) {
      _navigated = true;
      appLogger.e('Auth gate error', error: e, stackTrace: st);
      Get.offAllNamed(Routes.splash);
    }
  }
}
