import 'package:get/get.dart';
import 'package:ton/theme/theme.dart';
import 'package:flutter/material.dart';
import '../../controller/homecontroller.dart';
import 'package:ton/Service/MultiLanaugeService.dart';

class Radeemcode extends StatefulWidget {
  const Radeemcode({super.key});

  @override
  State<Radeemcode> createState() => _RadeemcodeState();
}

class _RadeemcodeState extends State<Radeemcode> {
  var controller = Get.put(HomeController());
  var redeemCode = TextEditingController();
  @override
  void dispose() {
    controller.invalidCodeKey.value = '';
    super.dispose();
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
                    MultiLanguage.Translate(
                      "Redeem Code",
                      defaultText: "Redeem Code",
                    ),
                    style: TextStyle(
                      fontFamily: 'InterBold',
                      color: AppColors.secondary,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      print(redeemCode.text.toString());
                      // Add your action here
                      controller.redeemCode(redeemCode.text);
                      redeemCode.clear();
                    },
                    child: Container(
                      height: 48,
                      width: 80,
                      decoration: ShapeDecoration(
                        color: const Color(0xFF0098EA),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        shadows: [
                          BoxShadow(
                            color: Color(0x300098EA),
                            blurRadius: 12,
                            offset: Offset(0, 8),
                            spreadRadius: 0,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          MultiLanguage.Translate(
                            "Redeem",
                            defaultText: "Redeem",
                          ),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 26),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Row(
                children: [
                  Text(
                    MultiLanguage.Translate(
                      "enter_your_code",
                      defaultText: "Enter Your Code",
                    ),
                    style: TextStyle(
                      color: const Color(0xFF777777),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 13),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Container(
                width: double.infinity,
                height: 56,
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
                child: TextField(
                  controller: redeemCode,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    hintText: MultiLanguage.Translate(
                      "redeem_your_code",
                      defaultText: "Redeem your code",
                    ),
                    hintStyle: TextStyle(
                      color: const Color(0xFF8D8D8D),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: TextStyle(
                    color: AppColors.secondary1,
                    fontSize: 16,
                    fontWeight: FontWeight.bold, // Set text to bold
                  ),
                ),
              ),
            ),

            SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Obx(() {
                return Text(
                  controller.invalidCodeKey.value,
                  style: TextStyle(
                    color: Colors.red,
                  fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
