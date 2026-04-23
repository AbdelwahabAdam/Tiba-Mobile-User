import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/address_controller.dart';
import '../../controllers/settings_controller.dart';
import '../../controllers/storage_controller.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../widgets/location_picker.dart';
import 'package:latlong2/latlong.dart';
import 'dart:math';

import '../../data/models/product_model.dart';
import 'order_success_screen.dart';
import 'package:dotted_border/dotted_border.dart';

class CartScreen extends StatefulWidget {
  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final StorageController storageController = Get.put(StorageController());
  final SettingsController settingsController = Get.put(SettingsController());
  final AddressController addressController = Get.put(AddressController());

  // NEW: whether the user wants to use wallet for this order (checkbox)
  final RxBool useWallet = false.obs;

  void _showAddressSelectionDialog() {
    showDialog(
      context: Get.context!,
      builder: (context) {
        return AlertDialog(
          title: Text(
            settingsController.isEnglish() ? 'Select Address' : 'اختر عنوان',
          ),
          content: Obx(() {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (addressController.addresses.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      settingsController.isEnglish()
                          ? 'No addresses saved yet'
                          : 'لا توجد عناوين محفوظة',
                      textAlign: TextAlign.center,
                    ),
                  )
                else
                  ...addressController.addresses
                      .map(
                        (address) => ListTile(
                          title: Text(address["title"]),
                          trailing:
                              addressController
                                      .selectedAddress
                                      .value?["title"] ==
                                  address["title"]
                              ? Icon(Icons.check, color: Colors.green)
                              : null,
                          onTap: () {
                            addressController.selectAddress(address);
                            Navigator.pop(context);
                          },
                        ),
                      )
                      .toList(),
                Divider(),
                ListTile(
                  leading: Icon(Icons.add, color: Colors.green),
                  title: Text(
                    settingsController.isEnglish()
                        ? 'Add New Address'
                        : 'إضافة عنوان جديد',
                  ),
                  onTap: () async {
                    Navigator.pop(context);
                    final result = await Get.to(
                      () => Scaffold(
                        appBar: AppBar(
                          title: Text(
                            settingsController.isEnglish()
                                ? "Pick a Location"
                                : "اختر موقع",
                          ),
                        ),
                        body: LocationPickerWidget(
                          initPosition: LatLng(30.0444, 31.2357),
                          selectLocationButtonText:
                              settingsController.isEnglish()
                              ? "Select Location"
                              : "تحديد الموقع",
                          onPicked: (PickedLocationData location) {
                            Get.back(result: location);
                          },
                        ),
                      ),
                    );

                    if (result != null) {
                      await addressController.saveAddress(result);
                    }
                  },
                ),
              ],
            );
          }),
        );
      },
    );
  }

  double _parseWalletAmount() {
    try {
      final cleaned = settingsController.walletBalance.value
          .toString()
          .replaceAll(RegExp(r'[^0-9.]'), '');
      if (cleaned.isEmpty) return 0.0;
      return double.parse(cleaned);
    } catch (e) {
      return 0.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Color.fromARGB(255, 248, 248, 248),
      body: Stack(
        children: [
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
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 50),
              // Delivery Address Section
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 12.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      settingsController.isEnglish()
                          ? 'Delivery Address'
                          : 'عنوان التوصيل',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[600],
                      ),
                    ),
                    SizedBox(height: 4),
                    Obx(() {
                      // If no addresses exist, show default text
                      if (addressController.addresses.isEmpty) {
                        return SizedBox(
                          width:
                              MediaQuery.of(context).size.width /
                              2, // or a fixed value
                          child: InkWell(
                            onTap: _pickNewAddress,
                            child: DottedBorder(
                              color: Colors.green,
                              strokeWidth: 1.5,
                              borderType: BorderType.RRect,
                              radius: Radius.circular(12),
                              dashPattern: [6, 4],
                              child: Container(
                                width: double.infinity,
                                padding: EdgeInsets.symmetric(vertical: 16),
                                decoration: BoxDecoration(
                                  color: Color(0xFFF2F2F2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.add, color: Colors.green),
                                    SizedBox(width: 4),
                                    Text(
                                      settingsController.isEnglish()
                                          ? "Add New Shipping Address"
                                          : "أضف عنوان شحن جديد",
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF1A8442),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }

                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            addressController.selectedAddress.value?["title"] ??
                                "Glim Alexandria - Egypt",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.arrow_forward_ios, size: 16),
                            onPressed: () => _showAddressSelectionDialog(),
                          ),
                        ],
                      );
                    }),
                  ],
                ),
              ),
              Divider(thickness: 1),
              // Search Products or Empty Cart
              Obx(() {
                if (storageController.cart.isEmpty) {
                  return Expanded(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.shopping_cart_outlined,
                            size: 80,
                            color: Colors.grey[300],
                          ),
                          SizedBox(height: 16),
                          Text(
                            settingsController.isEnglish()
                                ? "Your cart is empty"
                                : "عربة التسوق فارغة",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[600],
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            settingsController.isEnglish()
                                ? "Add your favourite items to your cart"
                                : "أضف العناصر المفضلة لديك إلى عربة التسوق",
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                } else {
                  return Expanded(
                    child: ListView.builder(
                      padding: EdgeInsets.only(bottom: 16),
                      itemCount: storageController.cart.length,
                      itemBuilder: (context, index) {
                        final product = storageController.cart[index];
                        return _buildCartItem(product);
                      },
                    ),
                  );
                }
              }),

              // Promo Code and Summary Section (only when cart has items)
              Obx(() {
                if (storageController.cart.isNotEmpty) {
                  final total = storageController.totalPrice.value;
                  final walletAmount = _parseWalletAmount();
                  final potentialDeduction = min(walletAmount, total);
                  final remainingIfUseWallet = (total - potentialDeduction)
                      .clamp(0.0, double.infinity);

                  return Column(
                    children: [
                      Divider(thickness: 1),

                      // Checkbox to use wallet
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: Row(
                          children: [
                            Obx(() {
                              final hasWallet = walletAmount > 0;
                              return Checkbox(
                                value: useWallet.value,
                                onChanged: hasWallet
                                    ? (v) => useWallet.value = v ?? false
                                    : null,
                              );
                            }),
                            Expanded(
                              child: Text(
                                settingsController.isEnglish()
                                    ? "Use my wallet balance for this order"
                                    : "استخدم رصيد المحفظة لهذا الطلب",
                                style: TextStyle(fontSize: 14),
                              ),
                            ),
                            Obx(() {
                              return Text(
                                settingsController.isEnglish()
                                    ? "Wallet: ${walletAmount.toStringAsFixed(2)} EGP"
                                    : "المحفظة: ${walletAmount.toStringAsFixed(2)} جنية",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.orange,
                                ),
                              );
                            }),
                          ],
                        ),
                      ),

                      // Live preview: deduction and remaining
                      Obx(() {
                        if (!useWallet.value) return SizedBox();
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16.0,
                            vertical: 6.0,
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    settingsController.isEnglish()
                                        ? "Order total"
                                        : "إجمالي الطلب",
                                  ),
                                  Text(
                                    settingsController.isEnglish()
                                        ? "${total.toStringAsFixed(2)} EGP"
                                        : "${total.toStringAsFixed(2)} جنية",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 6),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    settingsController.isEnglish()
                                        ? "Wallet deduction"
                                        : "المستخدم من المحفظة",
                                  ),
                                  Text(
                                    settingsController.isEnglish()
                                        ? "${potentialDeduction.toStringAsFixed(2)} EGP"
                                        : "${potentialDeduction.toStringAsFixed(2)} جنية",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 6),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    settingsController.isEnglish()
                                        ? "Remaining to pay"
                                        : "المتبقي للدفع",
                                  ),
                                  Text(
                                    settingsController.isEnglish()
                                        ? "${remainingIfUseWallet.toStringAsFixed(2)} EGP"
                                        : "${remainingIfUseWallet.toStringAsFixed(2)} جنية",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 8),
                            ],
                          ),
                        );
                      }),

                      // Payment Method display (you had Cash on Delivery)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              settingsController.isEnglish()
                                  ? "Cash On Delivery"
                                  : "الدفع عند الاستلام",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Icon(Icons.check_circle, color: Colors.green),
                          ],
                        ),
                      ),
                      Divider(thickness: 1),

                      // Summary Section + Checkout button
                      _buildCartSummary(),
                    ],
                  );
                } else {
                  return SizedBox();
                }
              }),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCartItem(ProductModel product) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 3,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          // Product Image
          CachedNetworkImage(
            imageUrl: product.imageUrl.isNotEmpty
                ? product.imageUrl
                : 'https://via.placeholder.com/80',
            width: 80,
            height: 80,
            fit: BoxFit.cover,
            errorWidget: (context, error, stackTrace) =>
                Icon(Icons.broken_image, size: 80),
          ),
          SizedBox(width: 12),

          // Product Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  settingsController.isEnglish()
                      ? product.name
                      : product.nameArabic,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 4),
                Text(
                  settingsController.isEnglish()
                      ? "${product.primaryPrice.toStringAsFixed(2)} EGP"
                      : "${product.primaryPrice.toStringAsFixed(2)} جنية",
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
              ],
            ),
          ),

          // Quantity Controls
          Row(
            children: [
              IconButton(
                icon: Icon(Icons.remove, color: Colors.red),
                onPressed: () => storageController.removeFromCart(product.id),
              ),
              Obx(() {
                final cartItem = storageController.cart.firstWhere(
                  (item) => item.id == product.id,
                  orElse: () => product,
                );
                return Text(
                  "${cartItem.quantity}",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                );
              }),
              IconButton(
                icon: Icon(Icons.add, color: Colors.green),
                onPressed: () => storageController.addToCart(product),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCartSummary() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 5,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildSummaryRow(
            settingsController.isEnglish() ? "Total" : "المجموع",
            storageController.totalPrice.value,
            isBold: true,
          ),
          SizedBox(height: 16),
          ElevatedButton(
            onPressed: () async {
              if (addressController.addresses.isEmpty ||
                  addressController.selectedAddress.value == null) {
                Get.snackbar(
                  settingsController.isEnglish()
                      ? "Address Required"
                      : "العنوان مطلوب",
                  settingsController.isEnglish()
                      ? "Please add or select a delivery address before checkout."
                      : "يرجى إضافة أو تحديد عنوان التوصيل قبل المتابعة.",
                  backgroundColor: Colors.red.shade100,
                  colorText: Colors.red.shade900,
                  snackPosition: SnackPosition.BOTTOM,
                );
                return;
              }

              final double total = storageController.totalPrice.value;
              if (total <= 0) {
                await storageController.checkout();
                Get.off(() => OrderSuccessScreen());
                return;
              }

              double deducted = 0.0;
              // If user opted to use wallet, call controller to actually deduct during checkout
              if (useWallet.value) {
                try {
                  deducted = await settingsController.applyWalletForOrder(
                    total,
                  );
                } catch (e) {
                  deducted = 0.0;
                }
              }

              final double remaining = (total - deducted).clamp(
                0.0,
                double.infinity,
              );

              // Optionally pass paidByWallet / deducted amount to checkout
              // If you need that, update storageController.checkout({double walletDeducted}) signature.
              await storageController.checkout();
              Get.off(() => OrderSuccessScreen());
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              minimumSize: Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              settingsController.isEnglish() ? "Checkout" : "الدفع",
              style: TextStyle(
                fontSize: 18,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String title, double value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            settingsController.isEnglish()
                ? "${value.toStringAsFixed(2)} EGP"
                : "${value.toStringAsFixed(2)} جنية",
            style: TextStyle(
              fontSize: 16,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickNewAddress() async {
    final result = await Get.to(
      () => Scaffold(
        appBar: AppBar(
          title: Text(
            settingsController.isEnglish() ? "Pick a Location" : "اختر موقع",
          ),
        ),
        body: LocationPickerWidget(
          initPosition: LatLng(30.0444, 31.2357),
          selectLocationButtonText: settingsController.isEnglish()
              ? "Select Location"
              : "تحديد الموقع",
          onPicked: (PickedLocationData location) {
            final ctx = Get.context;
            if (ctx != null && Navigator.canPop(ctx)) {
              Navigator.of(
                ctx,
              ).pop(location); // safe: doesn't call Get's snackbar logic
            } else {
              // fallback to Get.back but guard with try/catch
              try {
                Get.back(result: location);
              } catch (e, st) {
                print('Get.back failed, falling back: $e\n$st');
              }
            }
          },
        ),
      ),
    );

    if (result != null) {
      await addressController.saveAddress(result);
    }
  }
}
