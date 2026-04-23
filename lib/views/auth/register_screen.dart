import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tibatradeapp/views/auth/login_screen.dart';
import '../../controllers/auth_controller.dart';
import 'package:country_code_picker/country_code_picker.dart';

import '../../controllers/settings_controller.dart';

class RegisterScreen extends StatefulWidget {
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final AuthController authController = Get.put(AuthController());
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+4');

  final TextEditingController firstNameController = TextEditingController();

  final TextEditingController lastNameController = TextEditingController();

  final TextEditingController emailController = TextEditingController();

  final TextEditingController passwordController = TextEditingController();

  final TextEditingController confirmPasswordController =
      TextEditingController();

  final TextEditingController locationController = TextEditingController();

  final TextEditingController phoneController = TextEditingController();

  final TextEditingController businessNameController = TextEditingController();

  final SettingsController settingsController = Get.put(SettingsController());

  ScrollController _scrollController = ScrollController();
  bool _isScrolled = false;

  @override
  void initState() {
    super.initState();

    // Listen to the scroll event to adjust AppBar transparency
    _scrollController.addListener(() {
      if (_scrollController.offset > 100 && !_isScrolled) {
        setState(() {
          _isScrolled = true;
        });
      } else if (_scrollController.offset <= 100 && _isScrolled) {
        setState(() {
          _isScrolled = false;
        });
      }
    });
  }

  // Default country code
  String countryCode = "+1";

  bool _isValidEmail(String value) {
    return _emailPattern.hasMatch(value.trim());
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(
      context,
    ).size.height; // Get the screen height
    return Scaffold(
      extendBodyBehindAppBar: true, // Extends the body behind the AppBar
      appBar: AppBar(
        backgroundColor: _isScrolled
            ? Colors
                  .white // AppBar becomes solid after scrolling
            : Colors.transparent, // Initially transparent
        elevation: _isScrolled ? 4 : 0, // Show shadow only when scrolled
        title: Text(
          settingsController.isEnglish() ? 'Sign Up' : 'اشترك معنا',
          style: TextStyle(
            fontFamily: 'InriaSerif',
            fontWeight: FontWeight.w700,
            fontSize: 32,
            height: 1.14, // Line height
            color: Color(0xFF0A5129),
          ),
        ),
      ),
      body: Stack(
        children: [
          // Background half circles
          Positioned(
            top: -59, // Adjust to position correctly
            right: -90, // Adjust to position correctly
            child: Container(
              width: 204,
              height: 210,
              decoration: BoxDecoration(
                color: const Color(
                  0xFFFCA85B,
                ).withOpacity(0.21), // Set the text color here
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: -50, // Adjust to position correctly
            left: -96, // Adjust to position correctly
            child: Container(
              width: 230,
              height: 210,
              decoration: BoxDecoration(
                color: const Color(
                  0xFFFCA85B,
                ).withOpacity(0.21), // Set the text color here
                shape: BoxShape.circle,
              ),
            ),
          ),
          SingleChildScrollView(
            controller: _scrollController, // Assign the scroll controller
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: screenHeight * 0.18,
                  ), // Adjust space under the AppBar
                  Text(
                    settingsController.isEnglish()
                        ? 'First Name'
                        : 'الاسم الاول',
                    style: TextStyle(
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
                        controller: firstNameController,
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          labelText: settingsController.isEnglish()
                              ? 'First Name'
                              : 'الاسم الاول',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    settingsController.isEnglish()
                        ? 'Last Name'
                        : 'الاسم الاخير',
                    style: TextStyle(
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
                        controller: lastNameController,
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          labelText: settingsController.isEnglish()
                              ? 'Last Name'
                              : 'الاسم الاخير',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    settingsController.isEnglish() ? 'Email' : 'الايميل',
                    style: TextStyle(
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
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          labelText: settingsController.isEnglish()
                              ? 'Email'
                              : 'الايميل',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    // 'Business Name',
                    settingsController.isEnglish()
                        ? 'Business Name'
                        : ' اسم الشركة',
                    style: TextStyle(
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
                        controller: businessNameController,
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          labelText: settingsController.isEnglish()
                              ? 'Business Name'
                              : ' اسم الشركة',
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),
                  Text(
                    settingsController.isEnglish()
                        ? 'Phone Number'
                        : 'رقم الهاتف',
                    style: TextStyle(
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
                    child: Row(
                      children: [
                        CountryCodePicker(
                          onChanged: (countryCode) {
                            this.countryCode = countryCode.dialCode ?? "+1";
                          },
                          initialSelection: '+20',
                          favorite: ['+20'],
                          showCountryOnly: false,
                          showOnlyCountryWhenClosed: false,
                          alignLeft: false,
                        ),
                        Expanded(
                          child: TextField(
                            controller: phoneController,
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              labelText: settingsController.isEnglish()
                                  ? 'Phone Number'
                                  : 'رقم الهاتف',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    settingsController.isEnglish() ? 'Password' : 'كلمة السر',
                    style: TextStyle(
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
                        controller: passwordController,
                        obscureText: true,
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          labelText: settingsController.isEnglish()
                              ? 'Password'
                              : 'كلمة السر',
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.1),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        settingsController.isEnglish()
                            ? 'Have An Account Already ?'
                            : 'لديك حساب بالفعل؟',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 16,
                          color: Color(0xFF3A3A3A),
                        ),
                      ),
                      TextButton(
                        onPressed: () => Get.off(() => LoginScreen()),
                        child: Text(
                          settingsController.isEnglish()
                              ? 'Login'
                              : 'تسجيل الدخول',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            color: Color(0xFFC2430D),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Obx(
                    () => authController.isLoading.value
                        ? const CircularProgressIndicator()
                        : SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () {
                                final email = emailController.text.trim();
                                if (!_isValidEmail(email)) {
                                  Get.snackbar(
                                    settingsController.isEnglish()
                                        ? 'Invalid Email'
                                        : 'بريد إلكتروني غير صالح',
                                    settingsController.isEnglish()
                                        ? 'Enter a valid email address like name@example.com.'
                                        : 'أدخل بريدا إلكترونيا صحيحا مثل name@example.com.',
                                  );
                                  return;
                                }

                                String fullPhoneNumber =
                                    countryCode + phoneController.text;

                                authController.register(
                                  firstNameController.text,
                                  lastNameController.text,
                                  email,
                                  fullPhoneNumber,
                                  passwordController.text,
                                  businessNameController.text,
                                  "",
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF00572D),
                              ),
                              child: Padding(
                                padding: EdgeInsets.all(16.0),
                                child: Text(
                                  settingsController.isEnglish()
                                      ? 'Sign Up'
                                      : 'اشترك معنا',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16.0,
                                  ),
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
}
