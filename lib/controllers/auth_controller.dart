import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:tibatradeapp/controllers/product_controller.dart';
import 'package:tibatradeapp/controllers/settings_controller.dart';
import '../core/services/auth_service.dart';
import '../core/services/api_service.dart';
import '../core/services/local_storage.dart';
import '../core/utils/api_error_mapper.dart';
import 'category_controller.dart';
import 'home_controller.dart';

class AuthController extends GetxController {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final SettingsController settingsController = Get.find<SettingsController>();

  var isLoading = false.obs; // Observable for loading state

  /// 🔹 **Register User**
  Future<void> register(
    String firstName,
    String lastName,
    String email,
    String phoneNumber,
    String password,
    String businessName,
    String location,
  ) async {
    final isEnglish = settingsController.isEnglish();
    try {
      isLoading.value = true;
      String? deviceToken = await _messaging.getToken();

      await AuthService.register(
        firstName: firstName,
        lastName: lastName,
        email: email,
        password: password,
        phoneNumber: phoneNumber,
        businessName: businessName,
        location: location,
        deviceUid: deviceToken,
      );

      await login(email, password);

      // 🔹 Save Login State Locally
      await LocalStorage.saveUserLoggedIn(true);
      await LocalStorage.saveUserEmail(email);

      Get.snackbar(
        isEnglish ? "Success" : "تم بنجاح",
        isEnglish ? "Account created successfully!" : "تم إنشاء الحساب بنجاح!",
      );
    } on DioException catch (e) {
      Get.snackbar(
        isEnglish ? "Error" : "خطأ",
        isEnglish
            ? ApiErrorMapper.message(e, fallback: "Registration failed")
            : "فشل في تسجيل الحساب",
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteAccount() async {
    final isEnglish = settingsController.isEnglish();
    try {
      isLoading.value = true;
      await AuthService.deleteAccount();
      await LocalStorage.clearUserData();

      Get.delete<HomeController>();
      Get.delete<ProductController>();
      Get.delete<CategoryController>();

      Get.offAllNamed("/login");
      Get.snackbar(
        isEnglish ? "Success" : "تم بنجاح",
        isEnglish
            ? "Your account is suspended for 7 days and will then be permanently deleted. Contact the admin to undo this process."
            : "تم تعليق حسابك لمدة 7 أيام وبعدها سيتم حذفه نهائيا. إذا أردت التراجع، تواصل مع الإدارة.",
      );
    } on DioException catch (e) {
      Get.snackbar(
        isEnglish ? "Error" : "خطأ",
        ApiErrorMapper.message(
          e,
          fallback: isEnglish ? "Failed to delete account." : "فشل حذف الحساب.",
        ),
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// 🔹 Change User Password
  Future<void> changePassword(String oldPassword, String newPassword) async {
    try {
      await AuthService.changePassword(
        oldPassword: oldPassword,
        newPassword: newPassword,
      );

      Get.snackbar("Success", "Password updated successfully");
      logout();
    } on DioException catch (e) {
      Get.snackbar(
        "Error",
        ApiErrorMapper.message(e, fallback: "Password change failed"),
      );
    }
  }

  /// 🔹 **Login User**
  Future<void> login(String email, String password) async {
    try {
      isLoading.value = true;
      print(
        "**************************************************************************",
      );

      String? newDeviceToken = await _messaging.getToken();
      await AuthService.login(email, password, deviceUid: newDeviceToken);

      // 🔹 Save Login State Locally
      await LocalStorage.saveUserLoggedIn(true);
      await LocalStorage.saveUserEmail(email);

      try {
        await Get.find<SettingsController>().fetchUserData();
      } catch (_) {}

      Get.offAllNamed("/home"); // Navigate to home screen
    } on DioException catch (e) {
      Get.snackbar(
        "Error",
        ApiErrorMapper.message(e, fallback: "Login failed"),
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await AuthService.logoutCurrentDevice();
    await LocalStorage.clearUserData(); // Clear saved login state

    // 👇 Ensure all Firebase listeners are removed
    Get.delete<HomeController>();
    Get.delete<ProductController>();
    Get.delete<CategoryController>();

    Get.offAllNamed("/login"); // Redirect to login page
  }

  // Request password reset email
  Future<bool> resetPassword(String email) async {
    final isEnglish = settingsController.isEnglish();
    try {
      isLoading(true);
      await ApiService.authDio.post(
        '/auth/forgot-password',
        data: {'email': email},
      );
      Get.snackbar(
        isEnglish ? 'Success' : 'تم بنجاح',
        isEnglish
            ? 'Password reset email sent'
            : 'تم إرسال رابط إعادة تعيين كلمة المرور',
      );
      return true;
    } on DioException catch (e) {
      Get.snackbar(
        isEnglish ? 'Error' : 'خطأ',
        ApiErrorMapper.message(
          e,
          fallback: isEnglish
              ? 'Failed to send reset email.'
              : 'تعذر إرسال بريد إعادة التعيين.',
        ),
      );
      return false;
    } catch (e) {
      Get.snackbar(
        isEnglish ? 'Error' : 'خطأ',
        isEnglish
            ? 'Unexpected error. Please try again.'
            : 'حدث خطأ غير متوقع. حاول مرة أخرى.',
      );
      return false;
    } finally {
      isLoading(false);
    }
  }

  Future<bool> confirmResetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    final isEnglish = settingsController.isEnglish();
    try {
      isLoading(true);
      await AuthService.resetPassword(
        email: email,
        code: code,
        newPassword: newPassword,
      );

      Get.snackbar(
        isEnglish ? 'Success' : 'تم بنجاح',
        isEnglish
            ? 'Password has been reset. Please sign in.'
            : 'تمت إعادة تعيين كلمة المرور. يرجى تسجيل الدخول.',
      );
      return true;
    } on DioException catch (e) {
      Get.snackbar(
        isEnglish ? 'Error' : 'خطأ',
        ApiErrorMapper.message(
          e,
          fallback: isEnglish
              ? 'Reset password failed.'
              : 'فشلت إعادة تعيين كلمة المرور.',
        ),
      );
      return false;
    } finally {
      isLoading(false);
    }
  }
}
