import 'dart:ui';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/utils/themes.dart';
import 'dart:math';
import '../data/repositories/order_repository.dart';
import '../data/repositories/user_repository.dart';
import '../core/services/local_storage.dart';
import '../core/services/token_storage.dart';

class SettingsController extends GetxController {
  var isDarkMode = false.obs; // Observable for theme
  var selectedLanguage = 'en'.obs; // Observable for language
  var userEmail = ''.obs; // Observable for user email
  var userFirstName = ''.obs; // Observable for user first name
  var userLastName = ''.obs; // Observable for user last name
  var userlastActive = Rx<DateTime?>(null); // Observable for last active
  var walletBalance = '0 EGP'.obs; // Observable for wallet balance
  var loyalPoints =
      '0'.obs; // Observable for loyal points (store as plain number string)
  var verified = false.obs; // Observable for verification state
  var userPhoneNumber = ''.obs; // Observable for phone number
  var pendingOrderCount = 0.obs;
  var isLoading = true.obs;
  final RxnInt currentUserId = RxnInt();
  var receiveEmails = true.obs; // Email notification preference

  // NEW: local observable to track whether user already requested conversion
  var convertLoyalPoint = false.obs;

  final UserRepository _userRepository = UserRepository();
  final OrderRepository _orderRepository = OrderRepository();

  /// 🔹 **Load Settings & Fetch User Data on Init**
  @override
  void onInit() {
    loadSettings();

    _bootstrapUserData();

    super.onInit();
  }

  Future<void> _bootstrapUserData() async {
    final isLoggedIn = await LocalStorage.getUserLoggedIn();
    final accessToken = await TokenStorage.read('access_token');
    final refreshToken = await TokenStorage.read('refresh_token');

    if (!isLoggedIn || (accessToken == null && refreshToken == null)) {
      isLoading.value = false;
      return;
    }

    await fetchUserData();
  }

  Future<void> fetchPendingOrderCount() async {
    final userId = currentUserId.value;
    if (userId == null) {
      pendingOrderCount.value = 0;
      return;
    }

    try {
      final orders = await _orderRepository.fetchOrdersByUser(
        userId: userId,
        limit: 200,
      );

      final count = orders.where((order) {
        final status = (order['status'] ?? '').toString().toLowerCase();
        return status == 'pending' ||
            status == 'processing' ||
            status == 'shipped';
      }).length;

      pendingOrderCount.value = count;
    } catch (_) {
      pendingOrderCount.value = 0;
    }
  }

  /// 🔹 **Fetch User Data from backend**
  Future<void> fetchUserData() async {
    isLoading.value = true;

    final accessToken = await TokenStorage.read('access_token');
    if (accessToken == null) {
      isLoading.value = false;
      return;
    }

    try {
      final me = await _userRepository.getCurrentUser().timeout(
        Duration(seconds: 10),
        onTimeout: () {
          isLoading.value = false;
          throw Exception("⏰ Timeout fetching user data");
        },
      );

      final userId = int.tryParse((me['id'] ?? '').toString());
      if (userId == null) {
        isLoading.value = false;
        return;
      }

      currentUserId.value = userId;

      final data = await _userRepository.getUserById(userId);
      userEmail.value = (data['email'] ?? me['email'] ?? 'user@tibatrade.com')
          .toString();
      userFirstName.value = (data['first_name'] ?? me['first_name'] ?? 'User')
          .toString();
      userLastName.value = (data['last_name'] ?? me['last_name'] ?? 'User')
          .toString();

      final wallet = data['wallet_balance'];
      walletBalance.value = (wallet == null || wallet.toString() == 'null')
          ? '0 EGP'
          : '$wallet EGP';

      loyalPoints.value = (data['loyalty_points'] ?? 0).toString();
      verified.value = (data['is_verified'] ?? false) == true;
      userPhoneNumber.value = (data['phone_number'] ?? 'Not Assign Yet')
          .toString();
      convertLoyalPoint.value = (data['convert_loyal_point'] ?? false) == true;
      receiveEmails.value = (data['receive_emails'] ?? true) == true;

      await fetchPendingOrderCount();
    } catch (e) {
      // You may want to log the error in real app
    } finally {
      isLoading.value = false;
    }
  }

  /// 🔹 **Toggle Dark/Light Theme**
  Future<void> toggleTheme() async {
    isDarkMode.value = !isDarkMode.value;
    Get.changeTheme(isDarkMode.value ? Themes.darkTheme : Themes.lightTheme);

    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', isDarkMode.value);
  }

  /// 🔹 **Change App Language**
  Future<void> changeLanguage(String langCode) async {
    selectedLanguage.value = langCode;
    Get.updateLocale(Locale(langCode));

    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('selectedLanguage', langCode);
  }

  bool isEnglish() {
    return selectedLanguage.value == 'en';
  }

  /// 🔹 **Get Layout Direction (Always LTR)**
  TextDirection get textDirection {
    return TextDirection.ltr;
  }

  /// 🔹 **Load Saved Theme & Language**
  Future<void> loadSettings() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    // Load theme
    isDarkMode.value = prefs.getBool('isDarkMode') ?? false;
    Get.changeTheme(isDarkMode.value ? Themes.darkTheme : Themes.lightTheme);

    // Load language
    selectedLanguage.value = prefs.getString('selectedLanguage') ?? 'en';
    Get.updateLocale(Locale(selectedLanguage.value));
  }

  /// 🔹 Request converting loyal points to wallet
  /// - Prevents duplicate requests if convertLoyalPoint is already true.
  /// - Updates Firestore and local observable on success.
  /// Returns true if successful, false otherwise.
  Future<bool> requestLoyalConversion() async {
    try {
      final userId = currentUserId.value;
      if (userId == null) return false;

      // Prevent duplicated requests (local check)
      if (convertLoyalPoint.value == true) {
        return false;
      }

      await _userRepository.updateUser(userId, {'convert_loyal_point': true});

      // Update local state so UI disables further requests until admin resets field
      convertLoyalPoint.value = true;
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> toggleReceiveEmails(bool value) async {
    try {
      final userId = currentUserId.value;
      if (userId == null) return false;
      await _userRepository.updateMe({'receive_emails': value});
      receiveEmails.value = value;
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Apply user's wallet to an order.
  /// - `orderAmount`: the total order cost (EGP)
  /// Returns the amount deducted from wallet (0.0 if nothing deducted or on error).
  Future<double> applyWalletForOrder(double orderAmount) async {
    try {
      final userId = currentUserId.value;
      if (userId == null) return 0.0;

      // parse current wallet numeric value from walletBalance string like "500 EGP"
      double currentWallet = 0.0;
      try {
        final cleaned = walletBalance.value.toString().replaceAll(
          RegExp(r'[^0-9.]'),
          '',
        );
        if (cleaned.isNotEmpty) currentWallet = double.parse(cleaned);
      } catch (_) {
        currentWallet = 0.0;
      }

      if (currentWallet <= 0) return 0.0;

      final deduction = min(currentWallet, orderAmount);
      final newWallet = (currentWallet - deduction);

      await _userRepository.updateUser(userId, {'wallet_balance': newWallet});

      // Update local observable
      walletBalance.value = "${newWallet.toStringAsFixed(2)} EGP";

      return deduction;
    } catch (e) {
      // Optionally log e
      return 0.0;
    }
  }
}
