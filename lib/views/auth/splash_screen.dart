import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'introduction_screen.dart';

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    // Delay for 2 seconds, then go to IntroductionScreen
    Future.delayed(Duration(seconds: 2), () {
      Get.off(() => IntroductionScreen());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Image.asset("assets/images/splash_image.png", width: 200), // Replace with your custom image
      ),
    );
  }
}
