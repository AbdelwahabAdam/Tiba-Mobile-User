import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'login_screen.dart';
import 'register_screen.dart';

class WelcomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Welcome to TibaTrade", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Get.to(() => LoginScreen()),
              child: Text("Login"),
            ),
            ElevatedButton(
              onPressed: () => Get.to(() => RegisterScreen()),
              child: Text("Register"),
            ),
          ],
        ),
      ),
    );
  }
}
