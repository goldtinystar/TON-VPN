import 'package:get/get.dart';
import 'package:ton/Screens/Account/pages/newendpoint.dart';
import 'package:ton/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'Screens/controller/homecontroller.dart';
import 'package:ton/Screens/onborading/pages/splash.dart';
import 'package:ton/Screens/controller/barcodeScannerController.dart';

void main() async {
  await WidgetsFlutterBinding.ensureInitialized();
  // Lock orientation to portrait only
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(const MyApp());
  Get.put(HomeController());
  Get.put(BarcodeScannerController());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Ton Ocean VPN',
      defaultTransition: Transition.rightToLeft,
      themeMode: ThemeMode.dark,
      darkTheme: AppTheme.darkTheme,
      home: Splash(),
    );
  }
}
