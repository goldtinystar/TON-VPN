import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ton/Screens/Account/pages/accountkey.dart';
import 'package:ton/Screens/controller/homecontroller.dart';
import 'package:ton/Service/MultiLanaugeService.dart';

class Keyagreement extends StatefulWidget {
  const Keyagreement({super.key});

  @override
  State<Keyagreement> createState() => _KeyagreementState();
}

class _KeyagreementState extends State<Keyagreement> {
  var controller = Get.put(HomeController());
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: true,
      top: false,
      left: false,

      right: false,
      child: Scaffold(
        body: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: 10),
              Container(
                width: double.infinity,
                margin: EdgeInsets.symmetric(horizontal: 10),
                height: MediaQuery.sizeOf(context).height * 0.35,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(),
                child: Image.asset('assets/pana.png'),
              ),
              SizedBox(height: 11),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Text(
                  MultiLanguage.Translate(
                    "Privacy Policy",
                    defaultText: "Privacy Policy",
                  ),
                  style: TextStyle(
                    color: Colors.black,
                    fontFamily: 'InterBold',
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Text(
                  MultiLanguage.Translate(
                    "privacy_policy",
                    defaultText:
                        "What happens when you allow 1.1.1.1 to add a VPN Configuration?\n\nDepending on the services you have enabled, the 1.1.1.1 app will now install a VPN profile that allows us to intercept and secure your DNS queries and transfer data from your device over the Cloudflare network. When you enable the app on your device, we only collect limited DNS query and traffic data (excluding payload) sent to our network. All information is processed in accordance with our Privacy Policy.",
                  ),
                  style: TextStyle(
                    color: const Color(0xFF777777),
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    height: 1.85,
                  ),
                ),
              ),
              SizedBox(height: 24),
            ],
          ),
        ),
        bottomNavigationBar: Container(
          width: double.infinity,
          decoration: BoxDecoration(color: const Color(0xFFEBEBEB)),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 16.0,
            ), // Add vertical padding as well
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisSize:
                  MainAxisSize
                      .min, // Automatically adjust height based on content
              children: [
                MultiLanguage.TranslateWithWidgets(
                  "accept_terms",
                  defaultText:
                      "By accepting, you __accept_button__ to our __privacy_policy__ and Terms of Service.",
                  widgetReplace: {
                    "__accept_button__": Text(
                      MultiLanguage.Translate("Accept", defaultText: "Accept"),
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF636363),
                        height: 1.5,
                        fontSize: 12,
                      ),
                    ),
                    "__privacy_policy__": Text(
                      MultiLanguage.Translate(
                        "Privacy Policy",
                        defaultText: "Privacy Policy",
                      ),
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF636363),
                      ),
                    ),
                  },
                  style: TextStyle(
                    color: const Color(0xFF636363),
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    height: 1.50,
                  ),
                ),
                SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: ShapeDecoration(
                          color: const Color(0xFF7A7A7A),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          MultiLanguage.Translate(
                            "reject",
                            defaultText: "Reject",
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
                    SizedBox(width: 16),
                    GestureDetector(
                      onTap: () => Get.off(() => Accountkey()),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: ShapeDecoration(
                          color: const Color(0xFF0098EA),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          shadows: [
                            BoxShadow(
                              color: Color(0x33F06A2F),
                              blurRadius: 12,
                              offset: Offset(0, 8),
                              spreadRadius: 0,
                            ),
                          ],
                        ),
                        child: Text(
                          MultiLanguage.Translate(
                            "Accept",
                            defaultText: "Accept",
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
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
