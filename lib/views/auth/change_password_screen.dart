import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/settings_controller.dart';

class ChangePasswordScreen extends StatelessWidget {
  final AuthController authController = Get.find<AuthController>();
  final TextEditingController oldPasswordController = TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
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
                          ? 'Change Password'
                          : 'تغيير كلمة السر',
                      style: TextStyle(
                        fontFamily: 'InriaSerif',
                        fontWeight: FontWeight.w700,
                        fontSize: 32,
                        height: 1.14,
                        color: Color(0xFF0A5129),
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.1),
                    Text(
                      settingsController.isEnglish()
                          ? 'Current Password'
                          : 'كلمة السر الحالية',
                      style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold),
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
                          controller: oldPasswordController,
                          obscureText: true,
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            labelText: settingsController.isEnglish()
                                ? 'Current Password'
                                : 'كلمة السر الحالية',
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      settingsController.isEnglish()
                          ? 'New Password'
                          : 'كلمة السر الجديدة',
                      style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold),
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
                          controller: newPasswordController,
                          obscureText: true,
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            labelText: settingsController.isEnglish()
                                ? 'New Password'
                                : 'كلمة السر الجديدة',
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.25),
                    Obx(() => authController.isLoading.value
                        ? Center(child: CircularProgressIndicator())
                        : SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          authController.changePassword(
                            oldPasswordController.text.trim(),
                            newPasswordController.text.trim(),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00572D),
                          padding: const EdgeInsets.all(16.0),
                        ),
                        child: Text(
                          settingsController.isEnglish()
                              ? 'Update Password'
                              : 'تحديث كلمة السر',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16.0,
                          ),
                        ),
                      ),
                    )),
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
