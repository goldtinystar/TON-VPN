// ignore_for_file: prefer_const_literals_to_create_immutables, prefer_const_constructors
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ton/Screens/controller/homecontroller.dart';
import 'package:ton/Screens/Home/ui/home.dart';
import 'package:ton/Screens/Account/pages/differentkey.dart';
import 'package:ton/Service/MultiLanaugeService.dart';
import 'package:ton/theme/theme.dart';

class Onboradingscr extends StatefulWidget {
  const Onboradingscr({super.key});

  @override
  State<Onboradingscr> createState() => _OnboradingscrState();
}

class _OnboradingscrState extends State<Onboradingscr> {
  int activeIndex = 0;
  bool active = false;
  bool active2 = false;
  final _carouselController = CarouselSliderController();
  var controller = Get.put(HomeController());

  @override
  Widget build(BuildContext context) {
    List onboardData = [
      {
        "image": "assets/amico.png",
        "title": MultiLanguage.Translate(
          "secure_browsing",
          defaultText: "Secure Browsing\nWith No Limits",
        ),
        "subtitle": MultiLanguage.Translate(
          "vpn_safety",
          defaultText:
              "With Our encrypted VPN tunnel, your data stay safe, even over public or untrusted Internet connections.",
        ),
      },
      {
        "image": "assets/rafiki.png",
        "title": MultiLanguage.Translate(
          "secure_browsing",
          defaultText: "Secure Browsing\nWith No Limits",
        ),
        "subtitle": MultiLanguage.Translate(
          "vpn_safety",
          defaultText:
              "With Our encrypted VPN tunnel, your data stay safe, even over public or untrusted Internet connections.",
        ),
      },
    ];
    return Scaffold(
      body: SafeArea(
        bottom: true,
        top: false,
        left: false,
        right: false,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            SizedBox(
              width: MediaQuery.sizeOf(context).width,
              child: CarouselSlider.builder(
                carouselController: _carouselController,
                itemCount: onboardData.length,
                itemBuilder: (context, index, realIndex) {
                  return SizedBox(
                    width: MediaQuery.sizeOf(context).width,
                    child: Column(
                      children: [
                        SizedBox(height: 55),
                        Container(
                          width: double.infinity,
                          margin: EdgeInsets.symmetric(horizontal: 10),
                          height: MediaQuery.sizeOf(context).height * 0.3,
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(),
                          child: Image.asset(onboardData[index]['image']),
                        ),
                        SizedBox(height: 20),
                        Center(
                          child: Text(
                            onboardData[index]['title'],
                            textAlign: TextAlign.start,
                            style: TextStyle(
                              fontFamily: 'InterBold',
                              color: Colors.black,
                              fontSize: 30,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        SizedBox(height: 20),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Text(
                            onboardData[index]['subtitle'],
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.secondary1,
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
                options: CarouselOptions(
                  height: MediaQuery.sizeOf(context).height * 0.65,
                  autoPlay: false,
                  viewportFraction: 1,
                  onPageChanged: (index, reason) {
                    setState(() => activeIndex = index);
                  },
                  disableCenter: true,
                  enlargeCenterPage: false,
                ),
              ),
            ),
            Column(
              children: [
                SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        AnimatedContainer(
                          duration: Duration(milliseconds: 500),
                          width: activeIndex == 0 ? 39 : 10,
                          height: 10,
                          decoration: ShapeDecoration(
                            color:
                                activeIndex == 0
                                    ? AppColors.primary
                                    : Color.fromARGB(107, 0, 152, 234),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                        SizedBox(width: 5),
                        AnimatedContainer(
                          duration: Duration(milliseconds: 500),
                          width: activeIndex == 1 ? 39 : 10,
                          height: 10,
                          decoration: ShapeDecoration(
                            color:
                                activeIndex == 1
                                    ? AppColors.primary
                                    : Color.fromARGB(107, 0, 152, 234),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: 36),
                GestureDetector(
                  onTap: () async {
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.setBool('onboard', true);
                    await controller.createAccountAndKey();
                    Get.to(
                      Home(),
                      transition: Transition.fadeIn,
                      duration: Duration(milliseconds: 500),
                    );
                  },
                  child: Button(
                    text: MultiLanguage.Translate(
                      "create_account",
                      defaultText: "Create An Accounts",
                    ),
                  ),
                ),
                SizedBox(height: 20),
                GestureDetector(
                  onTap: () {
                    Get.to(
                      () => Differentkey(),
                      transition: Transition.fadeIn,
                      duration: Duration(milliseconds: 500),
                    );
                  },
                  child: Text(
                    MultiLanguage.Translate(
                      "use_different_key",
                      defaultText: "Use Different Key",
                    ),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class Button extends StatelessWidget {
  const Button({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 23.0, right: 23),
      child: Container(
        width: double.infinity,
        height: 66,
        decoration: ShapeDecoration(
          color: AppColors.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
