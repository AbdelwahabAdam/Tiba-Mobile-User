import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/home_controller.dart';
import '../../controllers/settings_controller.dart';
import '../../controllers/storage_controller.dart';
import '../../data/models/product_model.dart';
import '../../data/repositories/order_repository.dart';
import '../../widgets/order_tracking_dialog.dart';
import 'order_items_page.dart';

class OrdersPage extends StatelessWidget {
  final SettingsController settingsController = Get.find<SettingsController>();
  final OrderRepository _orderRepository = OrderRepository();
  // settingsController.isEnglish()

  final RxString selectedStatus = "pending".obs;

  OrdersPage({super.key});

  Future<List<Map<String, dynamic>>> _fetchFilteredOrders() async {
    final userId = settingsController.currentUserId.value;
    if (userId == null) {
      await settingsController.fetchUserData();
    }

    final resolvedUserId = settingsController.currentUserId.value;
    if (resolvedUserId == null) return [];

    final userOrders = await _orderRepository.fetchOrdersByUser(
      userId: resolvedUserId,
      limit: 200,
    );

    return userOrders.where((order) {
      final status = (order["status"] ?? "").toString().toLowerCase();
      switch (selectedStatus.value) {
        case "active":
          return status == "processing" || status == "shipped";
        case "pending":
          return status == "pending";
        case "completed":
          return status == "completed";
        case "cancelled":
          return status == "cancelled";
        default:
          return false;
      }
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: Stack(
        children: [
          // 🎨 Background Decorations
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

          SafeArea(
            child: Obx(
              () => SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        BackButton(color: Colors.black),
                        SizedBox(width: 10),
                        Text(
                          settingsController.isEnglish()
                              ? "My Orders"
                              : "طلباتي",
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children:
                            [
                              "active",
                              "pending",
                              "completed",
                              "cancelled",
                            ].map((status) {
                              final isSelected = selectedStatus.value == status;
                              return Padding(
                                padding: const EdgeInsets.only(right: 8.0),
                                child: GestureDetector(
                                  onTap: () => selectedStatus.value = status,
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? Colors.green.shade900
                                          : Colors.grey.shade200,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      settingsController.isEnglish()
                                          ? status.capitalizeFirst!
                                          : status == "active"
                                          ? "نشطة"
                                          : status == "pending"
                                          ? "قيد الانتظار"
                                          : status == "completed"
                                          ? "مكتملة"
                                          : "ملغاة",
                                      style: TextStyle(
                                        color: isSelected
                                            ? Colors.white
                                            : Colors.black,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                      ),
                    ),
                    const SizedBox(height: 20),

                    FutureBuilder<List<Map<String, dynamic>>>(
                      future: _fetchFilteredOrders(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return Center(child: CircularProgressIndicator());
                        }

                        if (snapshot.hasError) {
                          return Center(
                            child: Text(
                              settingsController.isEnglish()
                                  ? "Could not load orders right now"
                                  : "تعذر تحميل الطلبات حالياً",
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey.shade700,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          );
                        }

                        if (!snapshot.hasData || snapshot.data!.isEmpty) {
                          return _buildNoOrdersView();
                        }

                        final filteredOrders = snapshot.data!;

                        if (filteredOrders.isEmpty) {
                          return _buildNoOrdersView();
                        }

                        return ListView.builder(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          itemCount: filteredOrders.length,
                          itemBuilder: (context, index) {
                            return _buildOrderCard(
                              context,
                              filteredOrders[index],
                            );
                          },
                        );
                      },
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

  Widget _buildNoOrdersView() {
    return Center(
      child: Column(
        children: [
          SizedBox(height: 100),
          Image.asset("assets/images/orders_placeholder.png", height: 200),
          SizedBox(height: 20),
          Text(
            settingsController.isEnglish()
                ? "No Orders Found"
                : "لا يوجد طلبات هنا",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(BuildContext context, Map<String, dynamic> order) {
    final status = (order["status"] ?? "").toString().toLowerCase();
    final address = (order['address'] as Map<String, dynamic>?) ?? const {};

    Color statusColor;
    switch (status) {
      case "shipped":
        statusColor = Color(0xFF43BE1D);
        break;
      case "pending":
        statusColor = Color(0xFFE19E38);
        break;
      case "completed":
        statusColor = Color(0xFFA7A7A7);
        break;
      case "cancelled":
        statusColor = Color(0xFFD73636);
        break;
      default:
        statusColor = Colors.grey;
    }

    return Container(
      margin: EdgeInsets.symmetric(vertical: 10),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            (address["title"] ?? "BRANCH").toString().toUpperCase(),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: Color(0xFF907419),
            ),
          ),
          const SizedBox(height: 10),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _infoLabel(
                      settingsController.isEnglish() ? "Order Id" : "رقم الطلب",
                      color: Color(0xFFA7A7A7),
                    ),
                    SizedBox(height: 8),
                    _infoLabel(
                      settingsController.isEnglish() ? "Status" : "حالة الطلب",
                    ),
                    SizedBox(height: 8),
                    _infoLabel(
                      settingsController.isEnglish() ? "Price" : "سعر الطلب",
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "#${(order["id"] ?? '').toString()}",
                      style: TextStyle(color: Colors.grey),
                    ),
                    SizedBox(height: 8),
                    Text(
                      settingsController.isEnglish()
                          ? status
                          : status == "processing"
                          ? "قيد التنفيذ"
                          : status == "shipped"
                          ? "تم الشحن"
                          : status == "pending"
                          ? "قيد الانتظار"
                          : status == "completed"
                          ? "مكتملة"
                          : status == "cancelled"
                          ? "ملغاة"
                          : status,
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      settingsController.isEnglish()
                          ? "${order["total"]} EGP"
                          : "${order["total"]} جنية",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF202020),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    if (selectedStatus.value == "completed" ||
                        selectedStatus.value == "cancelled") {
                      final itemsList =
                          (order["items"] as List?)
                              ?.whereType<Map<String, dynamic>>()
                              .toList() ??
                          <Map<String, dynamic>>[];

                      final storageController = Get.find<StorageController>();
                      final homeController = Get.find<HomeController>();

                      for (final item in itemsList) {
                        final productId = (item['product_id'] ?? '').toString();
                        final source = homeController.products.firstWhereOrNull(
                          (p) => p.id == productId,
                        );

                        final product = ProductModel(
                          id: productId,
                          name:
                              source?.name ??
                              (item["product_name"] ?? '').toString(),
                          nameArabic:
                              source?.nameArabic ??
                              (item["product_name"] ?? '').toString(),
                          imageUrl: source?.imageUrl ?? '',
                          description: source?.description ?? '',
                          categoryId: source?.categoryId ?? '',
                          categoryName: source?.categoryName ?? '',
                          approvedByAdmin: source?.approvedByAdmin ?? false,
                          highestQuantity: source?.highestQuantity ?? 0,
                          lowestQuantity: source?.lowestQuantity ?? 0,
                          manufactureCompanyNameArabic:
                              source?.manufactureCompanyNameArabic ?? '',
                          manufactureCompanyNameEnglish:
                              source?.manufactureCompanyNameEnglish ?? '',
                          offer: source?.offer ?? 0.0,
                          primary: source?.primary ?? true,
                          primaryPrice:
                              source?.primaryPrice ??
                              double.tryParse(
                                (item["price"] ?? '').toString(),
                              ) ??
                              0.0,
                          primaryStockQuantity:
                              source?.primaryStockQuantity ?? 0,
                          primaryWarningQuantity:
                              source?.primaryWarningQuantity ?? 0,
                          secondary: source?.secondary ?? false,
                          secondaryPrice: source?.secondaryPrice ?? 0.0,
                          secondaryStockQuantity:
                              source?.secondaryStockQuantity ?? 0,
                          secondaryWarningQuantity:
                              source?.secondaryWarningQuantity ?? 0,
                          superCategoryId: source?.superCategoryId ?? '',
                          supCategoryName: source?.supCategoryName ?? '',
                          quantity: (item["qty"] ?? 1) as int,
                        );

                        storageController.addToCart(product);
                      }

                      Get.offAllNamed("/home", arguments: {"tab": 2});
                      return;
                    }

                    final createdAt = (order['created_at'] ?? '').toString();
                    final formattedHistory = {
                      'pending': createdAt,
                      if (status != 'pending') status: createdAt,
                    };

                    showDialog(
                      context: context,
                      builder: (_) => OrderTrackingDialog(
                        statusHistory: formattedHistory,
                        currentStatus: (order["status"] ?? "pending")
                            .toString()
                            .toLowerCase(),
                        deliveryPhone: "",
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        selectedStatus.value == "active" ||
                            selectedStatus.value == "completed"
                        ? Color(0xFF1A8442)
                        : Color(0xFFC0C0C0),
                    padding: EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: Text(
                    selectedStatus.value == "completed" ||
                            selectedStatus.value == "cancelled"
                        ? settingsController.isEnglish()
                              ? "Re-Order"
                              : "إعادة الطلب"
                        : settingsController.isEnglish()
                        ? "Track Order"
                        : "تتبع الطلب",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: () {
                  final rawItems =
                      (order["items"] as List?)
                          ?.whereType<Map<String, dynamic>>()
                          .toList() ??
                      <Map<String, dynamic>>[];
                  final itemsList = rawItems
                      .map(
                        (item) => {
                          'url': '',
                          'product_name': item['product_name'],
                          'product_name_arabic': item['product_name'],
                          'category_name': '',
                          'category_name_arabic': '',
                          'quantity': item['qty'],
                          'status': 'available',
                          'price': item['price'],
                        },
                      )
                      .toList();
                  Get.to(() => OrderItemsPage(items: itemsList));
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  padding: EdgeInsets.all(10),
                  child: Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    textDirection: settingsController.isEnglish()
                        ? TextDirection.ltr
                        : TextDirection.rtl,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoLabel(String text, {Color color = Colors.black87}) {
    return Text(text, style: TextStyle(color: color));
  }
}
