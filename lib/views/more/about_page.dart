import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/settings_controller.dart';

class AboutPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    final SettingsController settingsController = Get.put(SettingsController());

    return Scaffold(
      body: Stack(
        children: [
          // 🎨 Background Decorations (same as orders page)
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

          // 📦 Foreground Content
          SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 🧭 Top Row with Back button and Title
                  Row(
                    children: [
                      BackButton(color: Colors.black),
                      SizedBox(width: 10),
                      Text(
                        settingsController.isEnglish()?"About Us": "من نحن",
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Company Information
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 3,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            settingsController.isEnglish()?"Company Information":"معلومات عن الشركة",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 15),
                          Text(
                            settingsController.isEnglish()?"Tiba Company, founded in 2017, excels in providing specialized distribution and supply services for leading hotels, restaurants,"
                                "and private resorts. We are committed to delivering exceptional solutions tailored to the hospitality sector’s needs "
                                "ensuring seamless operations and high-quality service for our clients. ": "تتفوق شركة طيبة، التي تأسست عام 2017، في تقديم خدمات التوزيع والتوريد المتخصصة للفنادق والمطاعم والمنتجعات الخاصة الرائدة. نحن ملتزمون بتقديم حلول استثنائية مصممة خصيصًا لتلبية احتياجات قطاع الضيافة، مما يضمن عمليات سلسة وخدمة عالية الجودة لعملائنا",
                            style: TextStyle(fontSize: 16),
                          ),
                          SizedBox(height: 20),
                          Text(
                            settingsController.isEnglish()?"Contact Information:": "معلومات الاتصال",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 10),
                          ListTile(
                            leading: Icon(Icons.email),
                            title: Text("info@tibatrade.net"),
                          ),
                          ListTile(
                            leading: Icon(Icons.phone),
                            title: Text("+20 12 20273603"),
                          ),
                          ListTile(
                            leading: Icon(Icons.location_on),
                            title: Text(settingsController.isEnglish()?"Nahda Sector, First Section, Amriya, Alexandria, Egypt": "قطاع النهضة، قسم أول العامرية، محافظة الإسكندرية "),
                          ),
                        ],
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