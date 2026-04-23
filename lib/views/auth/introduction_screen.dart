import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'login_screen.dart';
import 'package:animated_introduction/animated_introduction.dart';

class IntroductionScreen extends StatelessWidget {
  final List<SingleIntroScreen> pages = [
    const SingleIntroScreen(
      title: 'All you need and more!',
      description:
      'Lorem Lorem Lorem Lorem Lorem Lorem Lorem Lorem Lorem Lorem Lorem Lorem Lorem!  ',
      imageAsset: 'assets/images/splash_1.png',
      imageWithBubble: false,

      sideDotsBgColor: Color(0xFF0F8945),
    ),
    const SingleIntroScreen(
      title: 'Get your package delivered safely to you',
      description:
      'Lorem Lorem Lorem Lorem Lorem Lorem Lorem Lorem Lorem Lorem Lorem Lorem Lorem!  ',
      imageAsset: 'assets/images/splash_20.png',
      imageWithBubble: false,

      sideDotsBgColor: Color(0xFF0F8945),
    ),
  ];


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedIntroduction(
        slides: pages,
        indicatorType: IndicatorType.circle,
        footerBgColor: Colors.transparent,
        onDone: () => Get.offAllNamed("/login"),
        footerPadding: EdgeInsets.only(bottom: 40, right: 10, left: 10),
        // onSkip: () => Get.offAllNamed("/login"),
        textColor:  Color(0xFF00481B),


        nextWidget: Container(
          padding: EdgeInsets.symmetric(horizontal: 40, vertical: 14),
          decoration: BoxDecoration(
            color: Color(0xFF1A8442),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Text(
            "Next",
            style: TextStyle(
              color: Colors.white,
              fontSize: 16.0,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        doneWidget: Container(
          padding: EdgeInsets.symmetric(horizontal: 40, vertical: 14),
          decoration: BoxDecoration(
            color: Color(0xFF1A8442),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Text(
            "Continue",
            style: TextStyle(
              color: Colors.white,
              fontSize: 16.0,
              fontWeight: FontWeight.bold,

            ),
          ),
        ),
      ),
    );
  }
}
