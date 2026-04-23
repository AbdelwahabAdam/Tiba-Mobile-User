import 'package:get/get.dart';

class AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
    'en': {
      'welcome': 'Welcome',
      'login': 'Login',
      'register': 'Register',
      'search': 'Search',
      'categories': 'Categories',
      'cart': 'Cart',
      'settings': 'Settings',
    },
    'ar': {
      'welcome': 'مرحبا',
      'login': 'تسجيل الدخول',
      'register': 'إنشاء حساب',
      'search': 'بحث',
      'categories': 'التصنيفات',
      'cart': 'السلة',
      'settings': 'الإعدادات',
    },
  };
}
