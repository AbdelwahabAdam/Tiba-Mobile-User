import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tibatradeapp/controllers/settings_controller.dart';
import '../../controllers/auth_controller.dart';
import '../more/about_page.dart';
import '../more/addresses_page.dart';
import '../more/favorites_page.dart';
import '../more/orders_page.dart';
import '../more/profile_page.dart';

class SettingsScreen extends StatefulWidget {
  final GlobalKey<NavigatorState> navigatorKey;
  const SettingsScreen({super.key, required this.navigatorKey});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final SettingsController settingsController = Get.find<SettingsController>();
  final AuthController authController = Get.find<AuthController>();

  final RxBool _processingLoyal = false.obs;

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            top: -50,
            right: -80,
            child: ClipOval(
              child: Image.asset(
                'assets/images/side_image_2.png',
                width: 550,
                height: 500,
                fit: BoxFit.cover,
              ),
            ),
          ),
          Positioned(
            top: 20,
            right: 0,
            child: ClipOval(
              child: Image.asset(
                'assets/images/side_image_3.png',
                width: 100,
                height: 100,
                fit: BoxFit.cover,
              ),
            ),
          ),
          Positioned(
            top: screenHeight / 2,
            right: screenWidth - 100,
            child: ClipOval(
              child: Image.asset(
                'assets/images/side_image_1.png',
                width: 200,
                height: 200,
                fit: BoxFit.cover,
              ),
            ),
          ),

          // MAIN SCREEN CONTENT
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Obx(() {
                    if (settingsController.isLoading.value) {
                      return Row(
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          SizedBox(width: 10),
                          Text(
                            settingsController.isEnglish()
                                ? "Loading..."
                                : "جاري التحميل...",
                            style: TextStyle(fontSize: 18),
                          ),
                        ],
                      );
                    }

                    return Row(
                      children: [
                        Text(
                          settingsController.userFirstName.value,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(width: 6),
                        settingsController.verified.value
                            ? Icon(Icons.verified, color: Colors.blue, size: 20)
                            : Tooltip(
                                message: settingsController.isEnglish()
                                    ? "You Are Not Verified Yet!"
                                    : "لم يتم التحقق منك بعد!",
                                child: Icon(
                                  Icons.error_outline,
                                  color: Colors.blue,
                                  size: 20,
                                ),
                              ),
                      ],
                    );
                  }),

                  SizedBox(height: 20),

                  _buildSettingsItem(
                    Icons.person,
                    settingsController.isEnglish() ? "Profile" : "الملف الشخصي",
                    onTap: () => Get.to(() => ProfilePage()),
                  ),

                  _buildSettingsItem(
                    Icons.location_on,
                    settingsController.isEnglish() ? "Addresses" : "العناوين",
                    onTap: () => Get.to(() => AddressesPage()),
                  ),

                  _buildSettingsItem(
                    Icons.shopping_bag,
                    settingsController.isEnglish() ? "Orders" : "الطلبات",
                    trailing: Obx(() {
                      final count = settingsController.pendingOrderCount.value;
                      return count > 0
                          ? Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                "+$count",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            )
                          : SizedBox();
                    }),
                    onTap: () => widget.navigatorKey.currentState?.push(
                      MaterialPageRoute(builder: (_) => OrdersPage()),
                    ),
                  ),

                  // ************ LOYAL POINT (disabled when already requested) ************
                  Obx(() {
                    final bool isPending =
                        settingsController.convertLoyalPoint.value == true;

                    return GestureDetector(
                      onTap: isPending ? null : () => _onLoyalTap(context),
                      child: Opacity(
                        opacity: isPending ? 0.6 : 1.0,
                        child: _buildSettingsItem(
                          Icons.card_giftcard,
                          settingsController.isEnglish()
                              ? "Loyal Point"
                              : "نقاط الولاء",
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                settingsController.loyalPoints.value.isNotEmpty
                                    ? settingsController.loyalPoints.value
                                    : "0",
                                style: TextStyle(
                                  color: Colors.orange,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(width: 8),
                              if (isPending)
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.orange.shade100,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    settingsController.isEnglish()
                                        ? "Pending"
                                        : "قيد المعالجة",
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              Obx(
                                () => _processingLoyal.value
                                    ? Container(
                                        margin: EdgeInsets.only(left: 8),
                                        padding: EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          color: Colors.green,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          Icons.check,
                                          size: 12,
                                          color: Colors.white,
                                        ),
                                      )
                                    : SizedBox.shrink(),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),

                  // WALLET
                  _buildSettingsItem(
                    Icons.account_balance_wallet,
                    settingsController.isEnglish() ? "Wallet" : "المحفظة",
                    trailing: Obx(() {
                      return Text(
                        settingsController.walletBalance.value.isNotEmpty
                            ? settingsController.walletBalance.value
                            : "0",
                        style: TextStyle(
                          color: Colors.orange,
                          fontWeight: FontWeight.bold,
                        ),
                      );
                    }),
                  ),

                  // LANGUAGE
                  GestureDetector(
                    onTap: () => _showLanguageDropdown(context),
                    child: _buildSettingsItem(
                      Icons.language,
                      settingsController.isEnglish() ? "Language" : "اللغة",
                      trailing: Obx(() {
                        return Text(
                          settingsController.isEnglish()
                              ? "English"
                              : "العربية",
                          style: TextStyle(
                            color: Colors.orange,
                            fontWeight: FontWeight.bold,
                          ),
                        );
                      }),
                    ),
                  ),

                  _buildSettingsItem(
                    Icons.favorite,
                    settingsController.isEnglish() ? "Favorites" : "المفضلة",
                    onTap: () => widget.navigatorKey.currentState?.push(
                      MaterialPageRoute(builder: (_) => FavoritesPage()),
                    ),
                  ),

                  _buildSettingsItem(
                    Icons.info,
                    settingsController.isEnglish() ? "About us" : "معلومات عنا",
                    onTap: () => widget.navigatorKey.currentState?.push(
                      MaterialPageRoute(builder: (_) => AboutPage()),
                    ),
                  ),

                  Spacer(),

                  GestureDetector(
                    onTap: () => authController.logout(),
                    child: Row(
                      children: [
                        Icon(Icons.logout, color: Colors.red),
                        SizedBox(width: 8),
                        Text(
                          settingsController.isEnglish()
                              ? "Logout"
                              : "تسجيل الخروج",
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ************************************
  // LOYAL POINT POPUP LOGIC
  // ************************************
  void _onLoyalTap(BuildContext context) {
    // Block if user already requested conversion
    if (settingsController.convertLoyalPoint.value == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            settingsController.isEnglish()
                ? "Your request is already submitted."
                : "تم إرسال طلبك بالفعل.",
          ),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    int points = 0;
    try {
      final val = settingsController.loyalPoints.value;
      if (val.isNotEmpty) points = int.parse(val);
    } catch (_) {}

    if (points < 500) {
      Get.dialog(
        AlertDialog(
          title: Text(
            settingsController.isEnglish()
                ? "Not enough points"
                : "نقاط غير كافية",
          ),
          content: Text(
            settingsController.isEnglish()
                ? "You need at least 500 Loyal Points to convert."
                : "تحتاج 500 نقطة ولاء على الأقل للتحويل.",
          ),
          actions: [
            TextButton(
              onPressed: () {
                // Use rootNavigator to ensure dialog is closed safely
                Navigator.of(context, rootNavigator: true).pop();
              },
              child: Text(settingsController.isEnglish() ? "OK" : "حسناً"),
            ),
          ],
        ),
      );
      return;
    }

    Get.dialog(
      AlertDialog(
        title: Text(
          settingsController.isEnglish() ? "Convert Points" : "تحويل النقاط",
        ),
        content: Text(
          settingsController.isEnglish()
              ? "Convert Loyal Points to wallet?"
              : "هل تريد تحويل نقاط الولاء إلى المحفظة؟",
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context, rootNavigator: true).pop();
            },
            child: Text(settingsController.isEnglish() ? "Cancel" : "إلغاء"),
          ),
          ElevatedButton(
            onPressed: () async {
              // close dialog safely
              Navigator.of(context, rootNavigator: true).pop();
              final messenger = ScaffoldMessenger.of(context);

              // mark UI as processing
              _processingLoyal.value = true;

              try {
                final bool success = await settingsController
                    .requestLoyalConversion();
                if (!mounted) return;

                if (success) {
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text(
                        settingsController.isEnglish()
                            ? "We will process your request shortly."
                            : "سنقوم بمعالجة طلبك قريباً.",
                      ),
                      duration: Duration(seconds: 3),
                    ),
                  );
                  // requestLoyalConversion already updates convertLoyalPoint locally
                } else {
                  // rollback processing flag and show failure
                  _processingLoyal.value = false;
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text(
                        settingsController.isEnglish()
                            ? "Failed to send request. Please try again."
                            : "فشل إرسال الطلب. حاول مرة أخرى.",
                      ),
                      duration: Duration(seconds: 3),
                    ),
                  );
                }
              } catch (e) {
                if (!mounted) return;
                _processingLoyal.value = false;
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(
                      settingsController.isEnglish()
                          ? "An error occurred. Please try again."
                          : "حدث خطأ. حاول مرة أخرى.",
                    ),
                    duration: Duration(seconds: 3),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: Text(settingsController.isEnglish() ? "Confirm" : "تأكيد"),
          ),
        ],
      ),
    );
  }

  // ************************************
  // LANGUAGE DROPDOWN
  // ************************************
  void _showLanguageDropdown(BuildContext context) {
    String tempLang = settingsController.selectedLanguage.value;

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          contentPadding: EdgeInsets.zero,
          content: StatefulBuilder(
            builder: (context, setState) {
              return Container(
                padding: EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          settingsController.isEnglish()
                              ? "Choose language"
                              : "اختر اللغة",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: tempLang,
                            decoration: InputDecoration(
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                            ),
                            items: [
                              DropdownMenuItem(
                                value: "en",
                                child: Text("English"),
                              ),
                              DropdownMenuItem(
                                value: "ar",
                                child: Text("Arabic"),
                              ),
                            ],
                            onChanged: (value) {
                              if (value == null) return;
                              setState(() => tempLang = value);
                            },
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          settingsController.changeLanguage(tempLang);
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                        ),
                        child: Text(
                          settingsController.isEnglish()
                              ? "Update Language"
                              : "تحديث اللغة",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  // ************************************
  // UI HELPER WIDGET
  // ************************************
  Widget _buildSettingsItem(
    IconData icon,
    String title, {
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        margin: EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade200,
              blurRadius: 5,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.black54),
                SizedBox(width: 12),
                Text(
                  title,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ],
            ),
            trailing ??
                Icon(Icons.arrow_forward_ios, size: 16, color: Colors.black54),
          ],
        ),
      ),
    );
  }
}
