import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../config/app_routes.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/settings_controller.dart';

class ForgetPasswordScreen extends StatelessWidget {
  final AuthController authController = Get.find<AuthController>();
  final TextEditingController emailController = TextEditingController();
  final SettingsController settingsController = Get.put(SettingsController());

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // 🔸 Background circles
          Positioned(
            top: -59,
            right: -90,
            child: Container(
              width: 204,
              height: 210,
              decoration: BoxDecoration(
                color: const Color(0xFFFCA85B).withOpacity(0.21),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: -50,
            left: -96,
            child: Container(
              width: 230,
              height: 210,
              decoration: BoxDecoration(
                color: const Color(0xFFFCA85B).withOpacity(0.21),
                shape: BoxShape.circle,
              ),
            ),
          ),

          // 🔸 Main content
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: SizedBox(
                height: screenHeight,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 91),
                    Text(
                      settingsController.isEnglish()
                          ? 'Forget Password'
                          : 'نسيت كلمة السر',
                      style: const TextStyle(
                        fontFamily: 'InriaSerif',
                        fontWeight: FontWeight.w700,
                        fontSize: 32,
                        height: 1.14,
                        color: Color(0xFF0A5129),
                      ),
                    ),

                    SizedBox(height: screenHeight * 0.1),

                    Text(
                      settingsController.isEnglish() ? 'Email' : 'الايميل',
                      style: const TextStyle(
                        fontSize: 16.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10.0),

                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(5.0),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10.0),
                        child: TextField(
                          controller: emailController,
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            labelText: settingsController.isEnglish()
                                ? 'Email'
                                : 'الايميل',
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: screenHeight * 0.25),

                    Obx(
                      () => authController.isLoading.value
                          ? const Center(child: CircularProgressIndicator())
                          : SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () async {
                                  final isEnglish = settingsController
                                      .isEnglish();
                                  final email = emailController.text.trim();
                                  if (!GetUtils.isEmail(email)) {
                                    Get.snackbar(
                                      isEnglish ? 'Error' : 'خطأ',
                                      isEnglish
                                          ? 'Please enter a valid email.'
                                          : 'يرجى إدخال بريد إلكتروني صالح.',
                                    );
                                    return;
                                  }

                                  final ok = await authController.resetPassword(
                                    email,
                                  );
                                  if (ok) {
                                    Get.toNamed(
                                      Routes.resetPassword,
                                      arguments: email,
                                    );
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF00572D),
                                  padding: const EdgeInsets.all(16.0),
                                ),
                                child: Text(
                                  settingsController.isEnglish()
                                      ? 'Send Reset Link'
                                      : 'إرسال رابط إعادة التعيين',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16.0,
                                  ),
                                ),
                              ),
                            ),
                    ),
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: () {
                        final email = emailController.text.trim();
                        Get.toNamed(Routes.resetPassword, arguments: email);
                      },
                      child: Text(
                        settingsController.isEnglish()
                            ? 'Already have a token? Reset now'
                            : 'لديك رمز بالفعل؟ أعد التعيين الآن',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
