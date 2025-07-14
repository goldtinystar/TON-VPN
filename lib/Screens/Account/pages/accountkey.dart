// ignore_for_file: deprecated_member_use
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ton/Screens/Account/pages/key_qr.dart';
import 'package:ton/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:ton/Screens/controller/homecontroller.dart' show HomeController;
import 'package:ton/Service/MultiLanauge.dart';

class Accountkey extends StatefulWidget {
  const Accountkey({super.key});

  @override
  State<Accountkey> createState() => _AccountkeyState();
}

class _AccountkeyState extends State<Accountkey> {
  final HomeController controller = Get.put(HomeController());
  String getShortKey(String key) {
    if (key.length < 8) return key;
    String start = key.substring(0, 8);
    String end = key.substring(key.length - 4);
    return "$start-...-$end";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: true,
        top: false,
        left: false,

        right: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 60),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: ShapeDecoration(
                        color: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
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
                      child: Center(
                        child: Image.asset(
                          "assets/nrk_back.png",
                          width: 24,
                          height: 24,
                        ),
                      ),
                    ),
                  ),
                  Text(
                    '${MultiLanguage.Translate('Account' , defaultText: 'Account')} ${MultiLanguage.Translate('Key' , defaultText: 'Key')}',
                    style: TextStyle(
                      color: AppColors.secondary,
                      fontFamily: 'InterBold',
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Container(width: 30, height: 10),
                ],
              ),
            ),
            SizedBox(height: 40),
            GestureDetector(
              onTap: () {
                // var key =
                //     controller.keyValue.value == ""
                //         ? SharedPreferences.getInstance().then((prefs) {
                //           return prefs.getString("apiToken") ?? "";
                //         })
                //         : controller.keyValue.value;
                // log(key.toString());
                // SharePlus.instance.share(
                //   ShareParams(text: key.toString(), subject: 'Account Key'),
                // );
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  barrierColor: Colors.black.withOpacity(0.2),
                  // Remove shape here as we're handling shape in the container
                  builder: (context) {
                    return ClipRRect(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(20),
                      ),
                      child: Container(
                        height: 600,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(20),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              spreadRadius: 0,
                              blurRadius: 10,
                              offset: Offset(0, -3),
                            ),
                          ],
                        ),
                        child: KeyQr(),
                      ),
                    );
                  },
                );
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Container(
                  width: double.infinity,
                  height: 70,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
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
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        MultiLanguage.Translate('Key' , defaultText: 'Key'),
                        style: TextStyle(
                          fontFamily: 'InterBold',
                          color: AppColors.secondary,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Obx(
                        () => Row(
                          children: [
                            controller.keyValue.value == ""
                                ? Text(
                                  getShortKey(
                                    SharedPreferences.getInstance().then((
                                      prefs,
                                    ) {
                                      return prefs.getString("apiToken") ?? "";
                                    }).toString(),
                                  ),
                                  style: TextStyle(
                                    color: Colors.grey[700],
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                  ),
                                )
                                : Obx(
                                  () => SizedBox(
                                    child: Text(
                                      getShortKey(
                                        controller.keyValue.value.toString(),
                                      ),
                                      style: TextStyle(
                                        color: Colors.grey[700],
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                    ),
                                  ),
                                ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30.0),
              child: Text(
                MultiLanguage.Translate('page_layout_description' , defaultText: 'It is a long established fact that a reader will be distracted by the readable content of a page when looking at its layout.'),

                style: TextStyle(
                  color: const Color(0xFF777777),
                  fontSize: 10,
                  fontWeight: FontWeight.w400,
                  height: 1.60,
                ),
              ),
            ),
            SizedBox(height: 25),
            GestureDetector(
              onTap: () {
                controller.generateNewKey();
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Container(
                  width: double.infinity,
                  height: 56,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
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
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        MultiLanguage.Translate('Generate New Key' , defaultText: 'Generate New Key'),
                        style: TextStyle(
                          fontFamily: 'InterBold',
                          color: AppColors.secondary,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
