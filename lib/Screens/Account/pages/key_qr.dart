import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../controller/homecontroller.dart';

class KeyQr extends StatefulWidget {
  const KeyQr({super.key});

  @override
  State<KeyQr> createState() => _KeyQrState();
}

class _KeyQrState extends State<KeyQr> {
  final HomeController controller = Get.put(HomeController());
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: true,
        top: false,
        left: false,

        right: false,
        child: Column(
          children: [
            SizedBox(height: 10),
            Container(
              height: 4,
              width: 50,
              decoration: BoxDecoration(
                color: const Color.fromARGB(255, 198, 198, 198),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            SizedBox(height: 20),
            Center(
              child: Text(
                controller.currentLanguage['licence_key'] ?? 'Licence Key',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 25,
                  fontFamily: 'InterBold',
                  fontWeight: FontWeight.w700,
                  // height: 1.60,
                ),
              ),
            ),
            SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                controller.currentLanguage['ton_warning'] ??
                    'Send only Toncoin TON and tokens in\nTON network to this address, or you\nmight lose your funds. ',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: const Color(0xFF777777),
                  fontSize: 14,
                  // fontFamily: 'Sora',
                  fontWeight: FontWeight.w400,
                  // height: 1.43,
                ),
              ),
            ),
            SizedBox(height: 24),
            Container(
              width: 314,
              height: 310,
              decoration: ShapeDecoration(
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                shadows: [
                  BoxShadow(
                    color: Color(0x0C000000),
                    blurRadius: 12,
                    offset: Offset(0, 8),
                    spreadRadius: 0,
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Center(
                    child: Image.network(
                      'https://quickchart.io/qr?text=52c24ef2-f911-43b4-b115-f259b90986ee&size=200&centerImageUrl=https%3A%2F%2Fnaeconot.com%2Fbrand-assets%2Fton-symbol.png',
                      width: 200,
                      height: 200,
                      fit: BoxFit.cover,
                    ),
                  ),
                  SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: Text(
                      controller.keyValue.value,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 15,
                        // fontFamily: 'Sora'
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                ],
              ),
            ),
            SizedBox(height: 26),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () {
                    Clipboard.setData(
                      ClipboardData(text: controller.keyValue.value),
                    ).then((_) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            controller
                                    .currentLanguage['Key copied to clipboard'] ??
                                'Key copied to clipboard',
                          ),
                        ),
                      );
                    });
                  },
                  child: Container(
                    height: 42,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: ShapeDecoration(
                      color: const Color(0xFF0098EA),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      shadows: [
                        BoxShadow(
                          color: Color(0x330098EA),
                          blurRadius: 12,
                          offset: Offset(0, 8),
                          spreadRadius: 0,
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                            image: DecorationImage(
                              image: AssetImage(
                                "assets/tabler_clipboard-text.png",
                              ),
                              fit: BoxFit.cover,
                            ),
                          ),
                          child: Stack(),
                        ),
                        SizedBox(width: 12),
                        Text(
                          controller.currentLanguage['copy'] ?? 'Copy',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,

                            fontWeight: FontWeight.w700,
                            height: 1.29,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: 20),
                GestureDetector(
                  onTap: () {
                    // Add your action here
                    var key =
                        controller.keyValue.value == ""
                            ? SharedPreferences.getInstance().then((prefs) {
                              return prefs.getString("apiToken") ?? "";
                            })
                            : controller.keyValue.value;
                    log(key.toString());
                    SharePlus.instance.share(
                      ShareParams(text: key.toString(), subject: 'Account Key'),
                    );
                  },
                  child: Container(
                    width: 42,
                    height: 42,

                    decoration: ShapeDecoration(
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                      shadows: [
                        BoxShadow(
                          color: Color(0x0C000000),
                          blurRadius: 12,
                          offset: Offset(0, 8),
                          spreadRadius: 0,
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      spacing: 10,
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                            image: DecorationImage(
                              image: AssetImage("assets/humbleicons_share.png"),
                              fit: BoxFit.cover,
                            ),
                          ),
                          child: Stack(),
                        ),
                      ],
                    ),
                  ),
                ),
                // assets/humbleicons_share.png
              ],
            ),
          ],
        ),
      ),
    );
  }
}
