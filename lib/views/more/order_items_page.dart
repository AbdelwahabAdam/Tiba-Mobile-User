import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../widgets/app_network_image.dart';
import '../../controllers/settings_controller.dart';

class OrderItemsPage extends StatelessWidget {
  final List<Map<String, dynamic>> items;
  final SettingsController settingsController = Get.find<SettingsController>();

  OrderItemsPage({required this.items});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          settingsController.isEnglish() ? "My Orders" : "طلباتي",
          style: TextStyle(
            color: Colors.black,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView.builder(
        padding: EdgeInsets.symmetric(vertical: 30),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          return _buildProductCard(item);
        },
      ),
    );
  }

  Widget _buildProductCard(Map<String, dynamic> item) {
    final imageUrl = item['url'] ?? '';
    final name = settingsController.isEnglish()
        ? item['product_name'] ?? ''
        : item['product_name_arabic'] ?? '';
    final category = settingsController.isEnglish()
        ? item['category_name'] ?? ''
        : item['category_name_arabic'] ?? '';
    final quantity = item['quantity']?.toString() ?? '0';
    final status = item['status']?.toString() ?? 'unknown';
    final price = item['price']?.toString() ?? '0';

    Color statusColor = status.toLowerCase() == 'available'
        ? Colors.green
        : Colors.red;
    String statusText = settingsController.isEnglish()
        ? (status == "available" ? "Available" : "Unavailable")
        : (status == "available" ? "متاح" : "غير متاح");

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
        color: Colors.white,
      ),
      child: Row(
        children: [
          // Use standardized cached image widget
          AppNetworkImage(
            imageUrl: imageUrl,
            width: 70,
            height: 70,
            fit: BoxFit.cover,
            memCacheWidth: 140,
            memCacheHeight: 140,
            borderRadius: BorderRadius.circular(10),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: 4),
                Text(
                  "$category  |  ${settingsController.isEnglish() ? 'Qty' : '\u0627\u0644\u0643\u0645\u064a\u0629'}: $quantity",
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
                SizedBox(height: 6),
                Text(
                  "$price ${settingsController.isEnglish() ? 'EGP' : '\u062c\u0646\u064a\u0629'}",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          Text(
            statusText,
            style: TextStyle(color: statusColor, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
