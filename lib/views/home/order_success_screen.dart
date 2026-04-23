import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/settings_controller.dart';

class OrderSuccessScreen extends StatelessWidget {
  final SettingsController settingsController = Get.find<SettingsController>();

  @override
  Widget build(BuildContext context) {
    final isEnglish = settingsController.isEnglish();

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 40,
                backgroundColor: Colors.green,
                child: Icon(Icons.check, color: Colors.white, size: 40),
              ),
              SizedBox(height: 24),
              Text(
                isEnglish ? 'Order Placed Successfully' : 'تم تقديم الطلب بنجاح',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                isEnglish ? 'Thank You For Your Purchase' : 'شكرًا لطلبك',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    shape: StadiumBorder(),
                  ),
                  onPressed: () {
                    Get.offAllNamed('/home', arguments: {'tab': 3});
                  },
                  child: Text(
                    isEnglish ? 'View Order' : 'عرض الطلب',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
              SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    shape: StadiumBorder(),
                    side: BorderSide(color: Colors.green),
                  ),
                  onPressed: () {
                    Get.offAllNamed('/home', arguments: {'tab': 0});
                  },
                  child: Text(
                    isEnglish ? 'Home' : 'الرئيسية',
                    style: TextStyle(color: Colors.green),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
