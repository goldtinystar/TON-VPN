import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/utils.dart';

class About extends StatefulWidget {
  const About({super.key});

  @override
  State<About> createState() => _AboutState();
}

class _AboutState extends State<About> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF3F444B),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () {
                    Get.back();
                  },
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: ShapeDecoration(
                      color: const Color(0xFF23272C),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Image.asset("assets/arrowleft.png"),
                    ),
                  ),
                ),
                Text(
                  'About Us',
                  style: TextStyle(
                    color: const Color(0xFFE8E8E8),
                    fontSize: 24,
                    fontFamily: "Gilroy-Bold",

                    fontWeight: FontWeight.w400,
                  ),
                ),
                Container(width: 44, height: 44),
              ],
            ),
          ),
          SizedBox(height: 21),
          Container(
            width: double.infinity,
            height: MediaQuery.of(context).size.height * 0.85,
            decoration: ShapeDecoration(
              color: const Color(0xFF23272C),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(25),
                  topRight: Radius.circular(25),
                ),
              ),
            ),
            child: Column(
              children: [
                SizedBox(height: 21),
                Container(
                  width: 122,
                  height: 112,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage('assets/image 6.png'),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                SizedBox(height: 14),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'Proton VPN\n',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 25,

                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      TextSpan(
                        text: 'Version 1.14.1 (12325123)',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,

                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Text(
                    "Using Finder, select your device, go to OPENVPN under the Apps tab, and drop your .ovnp related.Of type and scrambled it to make a type specimen book. \n\nLorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry's standard dummy text ever since the 1500s, when an unknown printer took a galley of type and scrambled it to make a type specimen book",
                    textAlign: TextAlign.justify,
                    style: TextStyle(
                      color: const Color(0xFFFAFAFA),
                      fontSize: 14,

                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
