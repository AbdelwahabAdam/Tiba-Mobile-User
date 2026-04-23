import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:get/get.dart';
import '../../controllers/settings_controller.dart';
import 'package:flutter_phone_direct_caller/flutter_phone_direct_caller.dart';


class OrderTrackingDialog extends StatelessWidget {
  final Map<String, dynamic> statusHistory;
  final String currentStatus;
  final String deliveryPhone;

  OrderTrackingDialog({
    required this.statusHistory,
    required this.currentStatus,
    required this.deliveryPhone,
  });

  final SettingsController settingsController = Get.find<SettingsController>();

  final Map<String, String> statusKeysEn = {
    "Order received": "pending",
    "In progress": "in_progress",
    "Shipped": "shipped",
    "Delivered": "delivered",
  };

  final Map<String, String> statusKeysAr = {
    "تم استلام الطلب": "pending",
    "قيد التحضير": "in_progress",
    "تم الشحن": "shipped",
    "تم التوصيل": "delivered",
  };

  final Map<String, IconData> futureIcons = {
    "pending": Icons.inventory_2,
    "in_progress": Icons.sync,
    "shipped": Icons.local_shipping,
    "delivered": Icons.home_work_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final formatter = DateFormat('dd MMM yyyy, hh:mm a');
    final statusMap = settingsController.isEnglish() ? statusKeysEn : statusKeysAr;
    final statusKeysList = statusMap.entries.toList();

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: statusKeysList.asMap().entries.map((entry) {
            final index = entry.key;
            final label = entry.value.key;
            final key = entry.value.value;
            final time = statusHistory[key];
            final isDone = time != null;
            final isCurrent = currentStatus == key;

            bool nextDone = false;
            if (index < statusKeysList.length - 1) {
              final nextKey = statusKeysList[index + 1].value;
              nextDone = statusHistory[nextKey] != null;
            }

            return Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isDone ? Colors.green : Colors.grey.shade200,
                          ),
                          padding: EdgeInsets.all(4),
                          child: Icon(
                            isDone ? Icons.check_sharp : futureIcons[key],
                            color: isDone ? Colors.white : Colors.grey,
                            size: 20,
                          ),
                        ),
                        if (index < statusKeysList.length - 1)
                          Container(
                            width: 2,
                            height: 40,
                            color: (isDone && nextDone) ? Colors.green : Colors.grey.shade300,
                          ),
                      ],
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(label, style: TextStyle(fontWeight: FontWeight.bold)),
                          if (isDone)
                            Text(
                              formatter.format(DateTime.parse(time)),
                              style: TextStyle(color: Colors.grey),
                            ),
                          if (key == "shipped" && isCurrent)
                            Padding(
                              padding: const EdgeInsets.only(top: 6.0),
                              child: GestureDetector(
                                onTap: () {
                                  // Call action here
                                },
                                child: Container(
                                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.green,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      GestureDetector(
                                        onTap: () async {
                                          final String number = deliveryPhone.trim(); // e.g., "01220273603"
                                          bool? callMade = await FlutterPhoneDirectCaller.callNumber(number);
                                          if (callMade == false) {
                                            Get.snackbar("Error", "Could not place the call.");
                                          }
                                        },
                                        child: Container(
                                          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                          decoration: BoxDecoration(
                                            color: Colors.green,
                                            borderRadius: BorderRadius.circular(30),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                settingsController.isEnglish()
                                                    ? "Call Deliveryman"
                                                    : "اتصل بالمندوب",
                                                style: TextStyle(color: Colors.white),
                                              ),
                                              const SizedBox(width: 4),
                                              Icon(Icons.call, color: Colors.white, size: 16),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  )
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}
