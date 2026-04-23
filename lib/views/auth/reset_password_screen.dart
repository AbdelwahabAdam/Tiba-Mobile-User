import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/settings_controller.dart';

class ResetPasswordScreen extends StatefulWidget {
  final String email;
  const ResetPasswordScreen({Key? key, required this.email}) : super(key: key);

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  late final AuthController authController;
  late final SettingsController settingsController;
  late final List<TextEditingController> codeControllers;
  late final List<FocusNode> codeFocusNodes;
  late final TextEditingController newPasswordController;
  late final TextEditingController confirmPasswordController;
  bool obscureNewPassword = true;
  bool obscureConfirmPassword = true;

  @override
  void initState() {
    super.initState();
    authController = Get.find<AuthController>();
    settingsController = Get.find<SettingsController>();
    codeControllers = List.generate(6, (_) => TextEditingController());
    codeFocusNodes = List.generate(6, (_) => FocusNode());
    newPasswordController = TextEditingController();
    confirmPasswordController = TextEditingController();
  }

  @override
  void dispose() {
    for (final c in codeControllers) {
      c.dispose();
    }
    for (final focusNode in codeFocusNodes) {
      focusNode.dispose();
    }
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEnglish = settingsController.isEnglish();
    final theme = Theme.of(context);
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF0A5129),
      ),
      body: Stack(
        children: [
          Positioned(
            top: -40,
            right: -80,
            child: Container(
              width: 210,
              height: 210,
              decoration: BoxDecoration(
                color: const Color(0xFFFCA85B).withOpacity(0.22),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            top: 180,
            left: -100,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                color: const Color(0xFF0A5129).withOpacity(0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: -60,
            right: -70,
            child: Container(
              width: 190,
              height: 190,
              decoration: BoxDecoration(
                color: const Color(0xFFFCA85B).withOpacity(0.16),
                shape: BoxShape.circle,
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: screenHeight - 48),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 32),
                    Text(
                      isEnglish ? 'Reset Password' : 'إعادة تعيين كلمة المرور',
                      style: const TextStyle(
                        fontFamily: 'InriaSerif',
                        fontWeight: FontWeight.w700,
                        fontSize: 32,
                        height: 1.1,
                        color: Color(0xFF0A5129),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      isEnglish
                          ? 'Verify your 6-digit code and choose a strong new password for ${widget.email.isEmpty ? 'your account' : widget.email}.'
                          : 'قم بتأكيد رمز التحقق المكون من 6 أرقام ثم اختر كلمة مرور قوية ${widget.email.isEmpty ? 'لحسابك' : widget.email}.',
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 28),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.94),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF0A5129).withOpacity(0.08),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF7F7F2),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: const Color(0xFFE4E7DF),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: const BoxDecoration(
                                    color: Color(0x1A0A5129),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.mark_email_read_outlined,
                                    color: Color(0xFF0A5129),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        isEnglish
                                            ? 'Verification code'
                                            : 'رمز التحقق',
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF0A5129),
                                            ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        isEnglish
                                            ? 'Enter the 6 digits from your email.'
                                            : 'أدخل الأرقام الستة المرسلة إلى بريدك الإلكتروني.',
                                        style: TextStyle(
                                          color: Colors.grey.shade700,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 22),
                          Text(
                            isEnglish ? 'Code' : 'الرمز',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0A5129),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: List.generate(6, (i) {
                              return SizedBox(
                                width: 46,
                                child: TextField(
                                  controller: codeControllers[i],
                                  focusNode: codeFocusNodes[i],
                                  keyboardType: TextInputType.number,
                                  textInputAction: i == 5
                                      ? TextInputAction.done
                                      : TextInputAction.next,
                                  maxLength: 1,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF0A5129),
                                  ),
                                  decoration: InputDecoration(
                                    counterText: '',
                                    filled: true,
                                    fillColor: const Color(0xFFF9FAF6),
                                    contentPadding: const EdgeInsets.symmetric(
                                      vertical: 16,
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(16),
                                      borderSide: const BorderSide(
                                        color: Color(0xFFD8DED2),
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(16),
                                      borderSide: const BorderSide(
                                        color: Color(0xFF0A5129),
                                        width: 1.5,
                                      ),
                                    ),
                                  ),
                                  onChanged: (val) {
                                    if (val.length == 1 && i < 5) {
                                      codeFocusNodes[i + 1].requestFocus();
                                    } else if (val.isEmpty && i > 0) {
                                      codeFocusNodes[i - 1].requestFocus();
                                    }
                                  },
                                ),
                              );
                            }),
                          ),
                          const SizedBox(height: 22),
                          TextField(
                            controller: newPasswordController,
                            obscureText: obscureNewPassword,
                            decoration: InputDecoration(
                              labelText: isEnglish
                                  ? 'New Password'
                                  : 'كلمة المرور الجديدة',
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                onPressed: () {
                                  setState(() {
                                    obscureNewPassword = !obscureNewPassword;
                                  });
                                },
                                icon: Icon(
                                  obscureNewPassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                              ),
                              filled: true,
                              fillColor: const Color(0xFFF9FAF6),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(18),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          TextField(
                            controller: confirmPasswordController,
                            obscureText: obscureConfirmPassword,
                            decoration: InputDecoration(
                              labelText: isEnglish
                                  ? 'Confirm New Password'
                                  : 'تأكيد كلمة المرور الجديدة',
                              prefixIcon: const Icon(Icons.lock_reset_outlined),
                              suffixIcon: IconButton(
                                onPressed: () {
                                  setState(() {
                                    obscureConfirmPassword =
                                        !obscureConfirmPassword;
                                  });
                                },
                                icon: Icon(
                                  obscureConfirmPassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                              ),
                              filled: true,
                              fillColor: const Color(0xFFF9FAF6),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(18),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            isEnglish
                                ? 'Use at least 6 characters and avoid reusing old passwords.'
                                : 'استخدم 6 أحرف على الأقل وتجنب إعادة استخدام كلمات المرور القديمة.',
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              fontSize: 12.5,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Obx(
                            () => authController.isLoading.value
                                ? const Center(
                                    child: CircularProgressIndicator(),
                                  )
                                : SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      onPressed: () async {
                                        final code = codeControllers
                                            .map((c) => c.text)
                                            .join();
                                        final newPassword =
                                            newPasswordController.text.trim();
                                        final confirm =
                                            confirmPasswordController.text
                                                .trim();

                                        if (code.length != 6 ||
                                            newPassword.isEmpty ||
                                            confirm.isEmpty) {
                                          Get.snackbar(
                                            isEnglish ? 'Error' : 'خطأ',
                                            isEnglish
                                                ? 'All fields are required.'
                                                : 'جميع الحقول مطلوبة.',
                                          );
                                          return;
                                        }

                                        if (newPassword.length < 6) {
                                          Get.snackbar(
                                            isEnglish ? 'Error' : 'خطأ',
                                            isEnglish
                                                ? 'Password must be at least 6 characters.'
                                                : 'يجب أن تكون كلمة المرور 6 أحرف على الأقل.',
                                          );
                                          return;
                                        }

                                        if (newPassword != confirm) {
                                          Get.snackbar(
                                            isEnglish ? 'Error' : 'خطأ',
                                            isEnglish
                                                ? 'Passwords do not match.'
                                                : 'كلمتا المرور غير متطابقتين.',
                                          );
                                          return;
                                        }

                                        if (widget.email.isEmpty) {
                                          Get.snackbar(
                                            isEnglish ? 'Error' : 'خطأ',
                                            isEnglish
                                                ? 'Email is required. Please go back and enter your email.'
                                                : 'البريد الإلكتروني مطلوب. الرجاء العودة وإدخاله.',
                                          );
                                          return;
                                        }

                                        final ok = await authController
                                            .confirmResetPassword(
                                              email: widget.email,
                                              code: code,
                                              newPassword: newPassword,
                                            );

                                        if (ok) {
                                          Get.offAllNamed('/login');
                                        }
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(
                                          0xFF00572D,
                                        ),
                                        foregroundColor: Colors.white,
                                        elevation: 0,
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 16,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            18,
                                          ),
                                        ),
                                      ),
                                      child: Text(
                                        isEnglish
                                            ? 'Set New Password'
                                            : 'تعيين كلمة مرور جديدة',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                          ),
                        ],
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
