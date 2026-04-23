import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:math';

import '../../controllers/auth_controller.dart';
import '../../controllers/settings_controller.dart';

class ProfilePage extends StatelessWidget {
  ProfilePage({super.key});

  final SettingsController settingsController = Get.find<SettingsController>();
  final AuthController authController = Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: Stack(
        children: [
          // Background images
          Positioned(
            top: -50,
            right: -80,
            child: Transform.rotate(
              angle: 0 * (pi / 180),
              child: ClipOval(
                child: Image.asset(
                  'assets/images/side_image_2.png',
                  width: 550,
                  height: 500,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          Positioned(
            top: 20,
            right: 0,
            child: Transform.rotate(
              angle: 0 * (pi / 180),
              child: ClipOval(
                child: Image.asset(
                  'assets/images/side_image_3.png',
                  width: 100,
                  height: 100,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          Positioned(
            top: screenHeight / 2,
            right: screenWidth - 100,
            child: Transform.rotate(
              angle: 0 * (pi / 180),
              child: ClipOval(
                child: Image.asset(
                  'assets/images/side_image_1.png',
                  width: 200,
                  height: 200,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),

          // Foreground page content
          SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // AppBar imitation
                  Row(
                    children: [
                      BackButton(color: Colors.black),
                      SizedBox(width: 10),
                      Text(
                        settingsController.isEnglish()
                            ? "Account Settings"
                            : "إعدادات الحساب",
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Full Name Section
                  _buildSectionTitle(
                    settingsController.isEnglish()
                        ? "Full Name"
                        : "الاسم بالكامل",
                  ),
                  const SizedBox(height: 5),
                  TextField(
                    enabled: false,
                    decoration: InputDecoration(
                      hintText:
                          "${settingsController.userFirstName.value} ${settingsController.userLastName.value}",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Phone Number Section
                  _buildSectionTitle(
                    settingsController.isEnglish()
                        ? "Login phone"
                        : "هاتف الدخول",
                  ),
                  _buildInfoRow(
                    settingsController.isEnglish()
                        ? "Phone Number"
                        : "رقم الهاتف",
                    settingsController.userPhoneNumber.value,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Text(
                      settingsController.isEnglish()
                          ? "You Must Save The Phone Number"
                          : "يجب حفظ رقم الهاتف",
                      style: TextStyle(color: Colors.red, fontSize: 14),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Divider(),
                  const SizedBox(height: 10),

                  // Password Section
                  _buildSectionTitle(
                    settingsController.isEnglish()
                        ? "Login password"
                        : "كلمة مرور الدخول",
                  ),
                  _buildInfoRow(
                    settingsController.isEnglish() ? "Password" : "كلمة المرور",
                    "********",
                  ),
                  _buildEditButton(
                    settingsController.isEnglish()
                        ? "Edit Password"
                        : "تعديل كلمة المرور",
                    () {
                      Get.toNamed("/changePassword");
                    },
                  ),
                  const SizedBox(height: 10),
                  Divider(),
                  const SizedBox(height: 10),

                  // Email Section
                  _buildSectionTitle(
                    settingsController.isEnglish()
                        ? "Login email"
                        : "بريد الدخول",
                  ),
                  _buildInfoRow(
                    settingsController.isEnglish()
                        ? "Email"
                        : "البريد الإلكتروني",
                    settingsController.userEmail.value,
                  ),
                  const SizedBox(height: 20),
                  Divider(),
                  const SizedBox(height: 10),

                  // Receive Emails Toggle
                  _buildSectionTitle(
                    settingsController.isEnglish()
                        ? "Notifications"
                        : "الإشعارات",
                  ),
                  const SizedBox(height: 8),
                  Obx(
                    () => SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        settingsController.isEnglish()
                            ? "Receive emails"
                            : "استقبال الإيميلات",
                        style: const TextStyle(fontSize: 15),
                      ),
                      subtitle: Text(
                        settingsController.isEnglish()
                            ? "Get email updates when your order status changes"
                            : "احصل على تحديثات بالبريد عند تغيير حالة الطلب",
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black54,
                        ),
                      ),
                      value: settingsController.receiveEmails.value,
                      activeColor: Colors.green.shade800,
                      onChanged: (val) async {
                        final ok = await settingsController.toggleReceiveEmails(
                          val,
                        );
                        if (!ok) {
                          Get.snackbar(
                            settingsController.isEnglish() ? 'Error' : 'خطأ',
                            settingsController.isEnglish()
                                ? 'Failed to update preference'
                                : 'فشل تحديث التفضيل',
                          );
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  Divider(),
                  const SizedBox(height: 20),

                  // Delete Account Button
                  Center(
                    child: Obx(
                      () => TextButton.icon(
                        onPressed: authController.isLoading.value
                            ? null
                            : () => _confirmDeleteAccount(context),
                        icon: authController.isLoading.value
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.red,
                                  ),
                                ),
                              )
                            : const Icon(Icons.delete, color: Colors.red),
                        label: Text(
                          settingsController.isEnglish()
                              ? "Delete Account"
                              : "حذف الحساب",
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 18,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        color: Colors.green.shade900,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: Colors.black54, fontSize: 14),
          textDirection: settingsController.isEnglish()
              ? TextDirection.ltr
              : TextDirection.rtl,
        ),
        Text(
          value,
          style: TextStyle(
            color: Colors.black,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
          textDirection: settingsController.isEnglish()
              ? TextDirection.ltr
              : TextDirection.rtl,
        ),
      ],
    );
  }

  Widget _buildEditButton(String label, VoidCallback onPressed) {
    return GestureDetector(
      onTap: onPressed,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Text(
          label,
          style: TextStyle(
            color: Colors.green.shade900,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
          textDirection: settingsController.isEnglish()
              ? TextDirection.ltr
              : TextDirection.rtl,
        ),
      ),
    );
  }

  Future<void> _confirmDeleteAccount(BuildContext context) async {
    final isEnglish = settingsController.isEnglish();
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: Text(isEnglish ? 'Delete Account' : 'حذف الحساب'),
        content: Text(
          isEnglish
              ? 'This will permanently deactivate your account and sign you out. Continue?'
              : 'سيتم تعطيل حسابك نهائيا وتسجيل خروجك. هل تريد المتابعة؟',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text(isEnglish ? 'Cancel' : 'إلغاء'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: Text(
              isEnglish ? 'Delete' : 'حذف',
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await authController.deleteAccount();
    }
  }
}
