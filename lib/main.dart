import 'dart:io';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';
import 'package:ton/Service/utils.dart';
import 'package:ton/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:bitsdojo_window/bitsdojo_window.dart';
import 'package:ton/Screens/onborading/pages/splash.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:ton/widgets/customtitlebar.dart';  


Future<void> setTrayIcon( ) async {  
  if (Platform.isWindows) { 
    await trayManager.setIcon('assets/gray_icon.ico');

    final menu = Menu(
      items: [
        MenuItem(
          key: 'connect',
          label: 'Connect',
          icon: 'assets/app_icon.ico',
          checked: true,
        ),
        MenuItem.separator(),
        MenuItem.submenu(
          key: 'countries',
          label: 'Countries',
          submenu: Menu(
            items: [
              MenuItem(key: 'country1', label: 'Country 1'),
              MenuItem(key: 'country2', label: 'Country 2'),
              MenuItem(key: 'country3', label: 'Country 3'),
            ],
          ),
        ),
        MenuItem.submenu(
          key: 'settings',
          label: 'Settings',
          submenu: Menu(
            items: [
              MenuItem(
                key: 'warp',
                label: 'Warp+',
                checked: true,
                icon: 'assets/checked.png',
              ),
              MenuItem(key: 'shadowsocks', label: 'Shadowsocks', checked: true),
              MenuItem.separator(),
              MenuItem.checkbox(
                key: 'adblock',
                label: 'Adblock',
                checked: true,
              ),
              // MenuItem.submenu(
              //   key: "lang",
              //   label: "Languages",
              //   submenu: Menu(
              //     items: [
              //       for (final lang in languages)
              //         MenuItem(key: lang.slug, label: lang.name),
              //     ],
              //   ),
              // ),
            ],
          ),
        ),
        MenuItem.separator(),
        MenuItem(key: 'exit', label: 'Exit', icon: 'assets/app_icon.ico'),
      ],
    );

    await trayManager.setContextMenu(menu);
    await trayManager.setToolTip('Ton Ocean');
  }
}

void main() async { 
  await WidgetsFlutterBinding.ensureInitialized();
  // Lock orientation to portrait only
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]); 
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with TrayListener {  
  @override
  void initState() {
    super.initState();
    trayManager.addListener(this);
    _initializeData();
  }

  Future<void> _initializeData() async { 
    await setTrayIcon();
  } 
  void onTrayMenuItemClick(MenuItem menuItem) {
    print('Clicked menu item key: ${menuItem.key}');

    switch (menuItem.key) {
      case 'exit':
        exit(0);
        break;
      case 'connect':
        // TODO: Implement VPN connection
        print('Connecting to VPN...');
        break;
      case 'country1':
      case 'country2':
      case 'country3':
        // Toggle country selection
        print('Selected country: ${menuItem.key}');
        break;
      case 'warp':
      case 'shadowsocks':
      case 'adblock':
        // Toggle settings
        print('Toggled setting: ${menuItem.key}');
        break;  
      default: 
        break;
    }
  } 
  @override
  void onTrayIconMouseDown() {
    appWindow.show();
    appWindow.restore();
  }

  @override
  void onTrayIconRightMouseDown() {
    print('Tray icon right clicked');
    trayManager.popUpContextMenu();
  } 
  @override
  Widget build(BuildContext context) { 
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Ton Ocean VPN',
      defaultTransition: Transition.rightToLeft,
      themeMode: ThemeMode.dark, 
      darkTheme: AppTheme.darkTheme,
      builder: (context, child) {
        if (Platform.isWindows) {
        return Column( 
            children: [
              CustomTitleBar(),
                Expanded(child: child!),
              ], 
          );
        }
        return child!;
      },
      home:  const Splash(), 
    );
  }
} 