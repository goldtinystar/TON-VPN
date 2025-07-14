import 'dart:async';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ton/Screens/Account/pages/newendpoint.dart';
import 'package:ton/Service/MultiLanauge.dart';
import 'package:ton/Service/utils.dart';
import 'package:ton/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:ton/Screens/Home/ui/home.dart';
import 'package:ton/Screens/controller/homecontroller.dart';
import 'package:ton/Screens/onborading/pages/onborading.dart';

class Splash extends StatefulWidget {
  const Splash({super.key});

  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> {
  final HomeController homeController = Get.put(HomeController());

  @override
  void initState() {
    super.initState();

    _navigateAfterSplash();
  }

  Future<void> _navigateAfterSplash() async {
    await Future.delayed(Duration(seconds: 5));
    final isWorkingUrl = await homeController.isBaseUrlWorking();
    if (!isWorkingUrl) {
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (context) => Newendpoint()));
      return;
    }
    final token = await homeController.getApiToken();
    if (token.isNotEmpty) {
      var prefs = await SharedPreferences.getInstance();
      API_SECRET_TOKEN = await prefs.getString('apiToken') ?? '';
      await homeController.fetchAndSetServers();
      await homeController.fetchLanguages();
      await selectDefaultLanguage(); 
      await homeController.getNotifications();
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (context) => Home()));
    } else { 
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => Onboradingscr()),
      );
    }
  }

  Future<void> selectDefaultLanguage() async { 
    var prefs = await SharedPreferences.getInstance();
    String savedLanguage = await prefs.getString('language') ?? 'us'; 
    var selectedLanguage = false;
    for (var i = 0; i < MultiLanguage.languages.length; i++) {
      if (MultiLanguage.languages[i].slug == savedLanguage) {
        MultiLanguage.setCurrentLanguage(MultiLanguage.languages[i]);
        selectedLanguage = true;
        break;
      }
    }
    if (!selectedLanguage && MultiLanguage.languages.isNotEmpty) {
      MultiLanguage.setCurrentLanguage(MultiLanguage.languages[0]);
    }
  }

  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: true,
        top: false,
        left: false,
        right: false,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Center(
              child: FadeInDown(
                duration: Duration(milliseconds: 1500),
                child: Container(
                  width: 212,
                  height: 212,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage('assets/image 4.png'),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 34),
            FadeInUp(
              duration: Duration(milliseconds: 1500),
              child: Text(
                'Ton Ocean',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'InterBold',
                  color: AppColors.secondary,
                  fontSize: 35,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
