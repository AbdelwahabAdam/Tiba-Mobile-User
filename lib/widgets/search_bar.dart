import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/home_controller.dart';
import '../controllers/settings_controller.dart';

class SearchBarWidget extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final Function(String)? onChanged;
  final bool autofocus;

  SearchBarWidget({
    required this.controller,
    this.focusNode,
    this.onChanged,
    this.autofocus = false,
  });

  @override
  Widget build(BuildContext context) {
    final SettingsController settingsController = Get.find();

    return TextField(
      controller: controller,
      focusNode: focusNode,
      autofocus: autofocus,
      decoration: InputDecoration(
        hintText: settingsController.isEnglish()
            ? 'Search Products'
            : 'ابحث عن منتج',
        hintStyle: TextStyle(color: Colors.grey[400]),
        contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 20),
        border: InputBorder.none,
        filled: true,
        fillColor: Colors.transparent,
        suffixIcon: Container(
          decoration: BoxDecoration(
            color: Color(0xFFFFE0B2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(Icons.search, color: Colors.white, size: 30),
        ),
      ),
      onChanged: onChanged,
    );
  }
}
