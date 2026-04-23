import 'package:tibatradeapp/config/app_routes.dart';
import 'package:tibatradeapp/config/app_bindings.dart';
import 'package:tibatradeapp/core/services/notification_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'firebase_options.dart';
import 'controllers/settings_controller.dart';
import 'core/utils/translations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await NotificationService().init(); // Initialize notifications

  // 🔹 Initialize GetX Controllers
  Get.put(SettingsController());

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SettingsController>(
      init: Get.find<SettingsController>(), // Ensure controller is initialized
      builder: (settingsController) {
        return GetMaterialApp(
          debugShowCheckedModeBanner: false,
          translations: AppTranslations(),
          locale: settingsController.selectedLanguage.value == 'ar'
              ? Locale('ar', 'SA') // Arabic
              : Locale('en', 'US'), // English
          fallbackLocale: Locale('en'),
          themeMode: ThemeMode.light,
          initialRoute: Routes.gate,
          getPages: AppRoutes.pages,
          initialBinding: AppBindings(),

          /// 🔹 Force LTR Direction
          builder: (context, child) {
            return Directionality(
              textDirection: TextDirection.ltr, // 🔥 Always force LTR
              child: child!,
            );
          },
        );
      },
    );
  }
}
