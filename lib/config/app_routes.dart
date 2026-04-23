import 'package:get/get.dart';
import 'package:tibatradeapp/controllers/auth_gate_controller.dart';
import 'package:tibatradeapp/views/auth/auth_gate_page.dart';
import '../views/auth/change_password_screen.dart';
import '../views/auth/forget_password_screen.dart';
import '../views/auth/reset_password_screen.dart';
import '../views/auth/login_screen.dart';
import '../views/auth/register_screen.dart';
import '../views/auth/splash_screen.dart';
import '../views/auth/welcome_screen.dart';
import '../views/home/cart_screen.dart';
import '../views/home/home_screen.dart';
import '../views/more/orders_page.dart';
import 'app_bindings.dart';

class Routes {
  static const gate = '/gate';
  static const welcome = '/';
  static const login = '/login';
  static const register = '/register';
  static const home = '/home';
  static const splash = '/splash';
  static const forgetPassword = '/forgetPassword';
  static const resetPassword = '/resetPassword';
  static const changePassword = '/changePassword';
  static const orders = '/orders';
  static const cart = '/cart';
}

class AppRoutes {
  static final pages = [
    GetPage(
      name: Routes.gate,
      page: () => const AuthGatePage(),
      binding: BindingsBuilder(() {
        Get.put(AuthGateController(), permanent: true);
      }),
    ),
    GetPage(name: Routes.welcome, page: () => WelcomeScreen()),
    GetPage(name: Routes.login, page: () => LoginScreen()),
    GetPage(name: Routes.register, page: () => RegisterScreen()),
    GetPage(
      name: Routes.home,
      page: () => HomeScreen(),
      binding: AppBindings(),
    ),
    GetPage(name: Routes.splash, page: () => SplashScreen()),
    GetPage(name: Routes.forgetPassword, page: () => ForgetPasswordScreen()),
    // The reset password screen now requires an email parameter. Navigation must provide it.
    GetPage(
      name: Routes.resetPassword,
      page: () {
        final email = Get.arguments != null && Get.arguments is String
            ? Get.arguments as String
            : '';
        return ResetPasswordScreen(email: email);
      },
    ),
    GetPage(
      name: Routes.orders,
      page: () => OrdersPage(),
      binding: AppBindings(),
    ),
    GetPage(name: Routes.changePassword, page: () => ChangePasswordScreen()),
    GetPage(
      name: Routes.cart,
      page: () => CartScreen(),
      binding: AppBindings(),
    ),
  ];
}
