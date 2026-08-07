import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'app/bindings/initial_binding.dart';
import 'app/core/animation/app_transitions.dart';
import 'app/core/demo/demo_mode.dart';
import 'app/core/notifications/notification_router.dart';
import 'app/core/theme/app_theme.dart';
import 'app/data/services/notification_service.dart';
import 'app/data/services/storage_service.dart';
import 'app/routes/app_pages.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);

  // Initialise async services before the first frame, then register
  // them as ready singletons for InitialBinding to depend on.
  Get.put<StorageService>(await StorageService().init(), permanent: true);
  Get.put<NotificationService>(
    await NotificationService().init(),
    permanent: true,
  );

  // Route notification taps/actions through the app layer.
  NotificationService.onAction = onNotificationAction;

  // Screenshot/demo mode: seed a fictional parked spot + history so the UI
  // renders with a safe, made-up location (never the real device GPS).
  if (kDemoMode) {
    await seedDemoData(Get.find<StorageService>());
  }

  runApp(const ParkMateApp());
}

class ParkMateApp extends StatelessWidget {
  const ParkMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'ParkMate',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      initialBinding: InitialBinding(),
      initialRoute: AppPages.initial,
      getPages: AppPages.routes,
      defaultTransition: Transition.fadeIn,
      customTransition: AppTransitions.route,
      transitionDuration: AppTransitions.duration,
    );
  }
}
