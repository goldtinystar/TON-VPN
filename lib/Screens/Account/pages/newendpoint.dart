import 'package:get/get.dart';
import 'package:ton/Service/utils.dart';
import 'package:ton/Screens/onborading/pages/splash.dart';
import 'package:ton/Service/MultiLanaugeService.dart';
import 'package:ton/theme/theme.dart';
import 'package:flutter/material.dart';
import '../../controller/homecontroller.dart';
import 'package:url_launcher/url_launcher.dart';

class Newendpoint extends StatefulWidget {
  const Newendpoint({super.key});

  @override
  State<Newendpoint> createState() => _NewendpointState();
}

class _NewendpointState extends State<Newendpoint> {
  var controller = Get.put(HomeController());
  var newEndpointController = TextEditingController();
  bool isLoading = false;

  void updateEndpoint() {
    if (newEndpointController.text.isEmpty) {
      Get.snackbar(
        "Endpoint Error",
        MultiLanguage.Translate(
          "enter_valid_endpoint",
          defaultText: "Please enter a valid endpoint",
        ),
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: Duration(seconds: 2),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    // Format the endpoint correctly
    String formattedEndpoint = newEndpointController.text.trim();

    // Handle different input formats
    if (!formattedEndpoint.startsWith('http://') &&
        !formattedEndpoint.startsWith('https://')) {
      formattedEndpoint = 'https://$formattedEndpoint';
    }

    // Remove trailing slash if present
    if (formattedEndpoint.endsWith('/')) {
      formattedEndpoint = formattedEndpoint.substring(
        0,
        formattedEndpoint.length - 1,
      );
    }

    // Update the global variables
    BASE_URL.value = "$formattedEndpoint";

    // Navigate to splash screen
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => Splash()),
      (route) => false, // This removes all previous routes
    );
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
                      "new_endpoint",
                      defaultText: "New Endpoint",
                    ),
                    style: TextStyle(
                      fontFamily: 'InterBold',
                      color: AppColors.secondary,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  GestureDetector(
                    onTap: isLoading ? null : updateEndpoint,
                    child: Container(
                      height: 48,
                      width: 60,
                      decoration: ShapeDecoration(
                        color:
                            isLoading ? Colors.grey : const Color(0xFF0098EA),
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
                        child:
                            isLoading
                                ? SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                                : Text(
                                  MultiLanguage.Translate(
                                    "Add",
                                    defaultText: "Add",
                                  ),
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontFamily: 'InterBold',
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
                      "enter_endpoint",
                      defaultText: "Please enter new endpoint address",
                    ),
                    style: TextStyle(
                      color: const Color(0xFF777777),
                      fontSize: 12,
                      fontFamily: 'InterBold',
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
                  controller: newEndpointController,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    hintText: MultiLanguage.Translate(
                      "tonocean.com",
                      defaultText: "tonocean.com",
                    ),
                    hintStyle: TextStyle(
                      color: const Color(0xFF8D8D8D),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onSubmitted: (_) => updateEndpoint(),
                ),
              ),
            ),
            SizedBox(height: 10),
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 26.0),
                child: MultiLanguage.TranslateWithWidgets(
                  "endpoint_info",
                  defaultText:
                      "You can get new endpoint address from __website_link__ website.",
                  widgetReplace: {
                    "__website_link__": GestureDetector(
                      onTap: () {
                        launchUrl(Uri.parse("https://tonocean.com"));
                      },
                      child: Text(
                        "Ton Ocean",
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF777777),
                          decoration: TextDecoration.underline,
                          decorationColor: const Color(0xFF777777),
                          fontSize: 11,
                        ),
                      ),
                    ),
                  },
                  style: TextStyle(
                    color: const Color(0xFF777777),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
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
