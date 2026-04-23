import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/home_controller.dart';
import '../../controllers/product_controller.dart';
import '../../controllers/settings_controller.dart';
import 'DashboardScreen.dart';
import 'category_screen.dart';
import 'cart_screen.dart';
import 'settings_screen.dart';
import 'package:google_nav_bar/google_nav_bar.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final HomeController homeController = Get.put(HomeController());
  final AuthController authController = Get.put(AuthController());
  final SettingsController settingsController = Get.put(SettingsController());
  final ProductController productController = Get.put(ProductController());

  final GlobalKey<NavigatorState> categoryNavigatorKey =
      GlobalKey<NavigatorState>();
  final GlobalKey<NavigatorState> settingsNavigatorKey =
      GlobalKey<NavigatorState>();

  bool _isLoading = true;

  int _selectedIndex = 0;
  bool isAdmin = false;

  List<Widget> get _widgetOptions => <Widget>[
    Navigator(
      onGenerateRoute: (settings) =>
          MaterialPageRoute(builder: (_) => DashboardScreen()),
    ),
    Navigator(
      key: categoryNavigatorKey,
      onGenerateRoute: (settings) =>
          MaterialPageRoute(builder: (_) => CategoryScreen()),
    ),
    Navigator(
      onGenerateRoute: (settings) =>
          MaterialPageRoute(builder: (_) => CartScreen()),
    ),
    Navigator(
      key: settingsNavigatorKey,
      onGenerateRoute: (settings) => MaterialPageRoute(
        builder: (_) => SettingsScreen(navigatorKey: settingsNavigatorKey),
      ),
    ),
  ];

  @override
  void initState() {
    super.initState();

    // 👇 Get tab index from arguments (default to 0)
    final argTab = Get.arguments != null ? Get.arguments["tab"] ?? 0 : 0;
    _selectedIndex = argTab;

    // Simulate a 3-second delay before setting _isLoading to false
    Future.delayed(Duration(seconds: 3), () {
      setState(() {
        _isLoading = false; // Stop loading after 3 seconds
      });
    });
  }

  void _onItemTapped(int index) {
    if (_selectedIndex == index) {
      if (index == 1) {
        categoryNavigatorKey.currentState?.popUntil((route) => route.isFirst);
      } else if (index == 3) {
        settingsNavigatorKey.currentState?.popUntil((route) => route.isFirst);
      }
    } else {
      setState(() {
        _selectedIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // 🧠 Check if current tab has a nested page we can pop back to
        if (_selectedIndex == 1 &&
            categoryNavigatorKey.currentState!.canPop()) {
          categoryNavigatorKey.currentState!.maybePop();
          return false;
        } else if (_selectedIndex == 3 &&
            settingsNavigatorKey.currentState!.canPop()) {
          settingsNavigatorKey.currentState!.maybePop();
          return false;
        }

        // 🔁 If no nested page and not on Home, go back to Home tab
        if (_selectedIndex != 0) {
          setState(() {
            _selectedIndex = 0;
          });
          return false;
        }

        // ✅ Already at home, allow default system back (exit app)
        return true;
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: _isLoading
            ? Center(child: CircularProgressIndicator())
            : IndexedStack(index: _selectedIndex, children: _widgetOptions),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(
              horizontal: 15.0,
              vertical: 10.0,
            ),
            child: GNav(
              gap: 4,
              color: Colors.black,
              activeColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 14),
              tabBackgroundColor: Colors.grey.shade300,
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              tabs: [
                GButton(
                  icon: Icons.home_outlined,
                  text: settingsController.isEnglish() ? 'Home' : 'الرئيسية',
                  backgroundColor: Color(
                    0xFF0F7C9E,
                  ).withAlpha((0.67 * 255).round()),
                ),
                GButton(
                  icon: Icons.shopping_bag_outlined,
                  text: settingsController.isEnglish()
                      ? 'Categories'
                      : 'الفئات',
                  backgroundColor: Color(
                    0xFF02723C,
                  ).withAlpha((0.67 * 255).round()),
                ),
                GButton(
                  icon: Icons.shopping_cart_outlined,
                  text: settingsController.isEnglish() ? 'Cart' : 'عربة التسوق',
                  backgroundColor: Color(
                    0xFFDD5227,
                  ).withAlpha((0.67 * 255).round()),
                ),
                GButton(
                  icon: Icons.more_horiz,
                  text: settingsController.isEnglish() ? 'More' : 'المزيد',
                  backgroundColor: Color(
                    0xFF755DBA,
                  ).withAlpha((0.67 * 255).round()),
                ),
              ],
              selectedIndex: _selectedIndex,
              onTabChange: _onItemTapped,
            ),
          ),
        ),
      ),
    );
  }
}
