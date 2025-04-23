import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';
import 'package:get/get_navigation/src/routes/transitions_type.dart';
import 'package:ukrain/Home/home.dart';
import 'package:ukrain/screens/profiles/Url.dart';
import 'package:ukrain/screens/profiles/about.dart';
import 'package:ukrain/screens/profiles/editprofile.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'OutLine VPN',
      debugShowCheckedModeBanner: false,
      defaultTransition: Transition.rightToLeft,
      scrollBehavior: const CupertinoScrollBehavior(),
      theme: ThemeData(useMaterial3: true, fontFamily: "Gilroy-Medium"),
      home: Home(),
    );
  }
}
