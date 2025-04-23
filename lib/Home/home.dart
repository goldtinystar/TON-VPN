import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ukrain/controller/controller.dart';
import 'package:ukrain/screens/profiles/Url.dart';
import 'package:ukrain/screens/profiles/about.dart';
import 'package:ukrain/screens/profiles/editprofile.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final HomeController controller = Get.put(HomeController());

  final List<String> items = ['CDN', 'AdBlock', 'Warp+'];
  bool isSelected = false;
  void _showServerSelector() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return ClipRRect(
          borderRadius: BorderRadius.only(),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              width: double.infinity,
              // height: 500,
              decoration: ShapeDecoration(
                color: const Color(0xFF23272C),

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(height: 20),
                    Container(
                      height: 69,

                      decoration: ShapeDecoration(
                        gradient: LinearGradient(
                          begin: Alignment(0.50, -0.00),
                          end: Alignment(0.50, 1.00),
                          colors: [
                            const Color(0xFF825FFE),
                            const Color(0xFF532AE6),
                          ],
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),

                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Image.asset(
                                  "assets/select.png",
                                  width: 34,
                                  height: 37,
                                ),
                                SizedBox(width: 16),
                                Column(
                                  children: [
                                    Text(
                                      'Select Country',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,

                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),

                                    Text(
                                      'Russian Selected',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,

                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            Image.asset(
                              "assets/arrowdown.png",
                              width: 34,
                              height: 37,
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 17),
                    Container(
                      width: double.infinity,
                      height: 75.23,

                      decoration: ShapeDecoration(
                        color: const Color(0xFF23272C),
                        shape: RoundedRectangleBorder(
                          side: BorderSide(
                            width: 1,
                            color: const Color(0xFF3B424A),
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Image.asset(
                                  "assets/us.png",
                                  width: 35,
                                  height: 39,
                                ),
                                SizedBox(width: 14),
                                Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'United States',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),

                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              '11 Location',
                                              style: TextStyle(
                                                color: const Color(0xFF68727E),
                                                fontSize: 12,

                                                fontWeight: FontWeight.w400,
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(width: 10),
                                        Image.asset(
                                          'assets/signal.png',
                                          width: 20,
                                          height: 20,
                                        ),
                                        SizedBox(width: 5),
                                        Text(
                                          '168 ms',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            color: const Color(0xFFC0C6D7),
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            Container(
                              width: 68,
                              height: 34,
                              decoration: ShapeDecoration(
                                color: const Color(0xFF825FFE),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  'Connect',

                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,

                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 7),
                    Container(
                      width: double.infinity,
                      height: 75.23,

                      decoration: ShapeDecoration(
                        color: const Color(0xFF23272C),
                        shape: RoundedRectangleBorder(
                          side: BorderSide(
                            width: 1,
                            color: const Color(0xFF3B424A),
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Image.asset(
                                  "assets/uk.png",
                                  width: 35,
                                  height: 39,
                                ),
                                SizedBox(width: 14),
                                Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'United Kingdom',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),

                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              '11 Location',
                                              style: TextStyle(
                                                color: const Color(0xFF68727E),
                                                fontSize: 12,

                                                fontWeight: FontWeight.w400,
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(width: 10),
                                        Image.asset(
                                          'assets/signal.png',
                                          width: 20,
                                          height: 20,
                                        ),
                                        SizedBox(width: 5),
                                        Text(
                                          '168 ms',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            color: const Color(0xFFC0C6D7),
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            Container(
                              width: 68,
                              height: 34,
                              decoration: ShapeDecoration(
                                color: const Color(0xFF825FFE),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  'Connect',

                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,

                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 7),
                    Container(
                      width: double.infinity,
                      height: 75.23,

                      decoration: ShapeDecoration(
                        color: const Color(0xFF23272C),
                        shape: RoundedRectangleBorder(
                          side: BorderSide(
                            width: 1,
                            color: const Color(0xFF3B424A),
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Image.asset(
                                  "assets/us.png",
                                  width: 35,
                                  height: 39,
                                ),
                                SizedBox(width: 14),
                                Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'United States',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),

                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              '11 Location',
                                              style: TextStyle(
                                                color: const Color(0xFF68727E),
                                                fontSize: 12,

                                                fontWeight: FontWeight.w400,
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(width: 10),
                                        Image.asset(
                                          'assets/signal.png',
                                          width: 20,
                                          height: 20,
                                        ),
                                        SizedBox(width: 5),
                                        Text(
                                          '168 ms',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            color: const Color(0xFFC0C6D7),
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            Container(
                              width: 68,
                              height: 34,
                              decoration: ShapeDecoration(
                                color: const Color(0xFF825FFE),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  'Connect',

                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,

                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
    return Scaffold(
      key: _scaffoldKey,
      drawer: Drawer(
        backgroundColor: const Color(0xFF363A41),
        width: 253,
        child: Center(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Profile sections
              Padding(
                padding: const EdgeInsets.only(),
                child: Column(
                  children: [
                    SizedBox(height: 60),
                    ListTile(
                      onTap: () {
                        Get.to(Url());
                      },
                      leading: Image.asset(
                        "assets/import.png",
                        width: 24,
                        height: 24,
                      ),
                      title: Text(
                        "Import Profile",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                    SizedBox(height: 8),
                    ListTile(
                      leading: Image.asset(
                        "assets/switch.png",
                        width: 24,
                        height: 24,
                      ),
                      title: Text(
                        "Proxies",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                    SizedBox(height: 8),
                    ListTile(
                      leading: Image.asset(
                        "assets/cert.png",
                        width: 24,
                        height: 24,
                      ),
                      title: Text(
                        "Certificates",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                    SizedBox(height: 8),
                    ListTile(
                      onTap: () {
                        Get.to(Editprofile());
                      },
                      leading: Image.asset(
                        "assets/set.png",
                        width: 24,
                        height: 24,
                      ),
                      title: Text(
                        "Settings",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                    SizedBox(height: 8),
                    ListTile(
                      leading: Image.asset(
                        "assets/stat.png",
                        width: 24,
                        height: 24,
                      ),
                      title: Text(
                        "Statistics",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                    SizedBox(height: 8),
                    GestureDetector(
                      onTap: () {
                        Get.to(About());
                      },
                      child: ListTile(
                        leading: Image.asset(
                          "assets/help.png",
                          width: 24,
                          height: 24,
                        ),
                        title: Text(
                          "Help",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 17),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      backgroundColor: Color(0xFF3F444B),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () {
                    _scaffoldKey.currentState?.openDrawer();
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
                isSelected
                    ? Text(
                      'Connect VPN',
                      style: TextStyle(
                        color: const Color(0xFFE8E8E8),
                        fontSize: 24,

                        fontFamily: 'Gilroy-Bold',
                        fontWeight: FontWeight.w400,
                      ),
                    )
                    : Container(),
                isSelected
                    ? Container(width: 44, height: 44)
                    : Container(
                      width: 105,
                      height: 44,

                      decoration: ShapeDecoration(
                        gradient: LinearGradient(
                          begin: Alignment(0.50, -0.00),
                          end: Alignment(0.50, 1.00),
                          colors: [
                            const Color(0xFF825FFE),
                            const Color(0xFF532AE6),
                          ],
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Image.asset(
                            "assets/wallet.png",
                            width: 24,
                            height: 24,
                          ),
                          Text(
                            '\$123,99',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontFamily: 'Gilroy-Bold',
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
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
            child: Stack(
              children: [
                Positioned(
                  top: 250,
                  left: -60,
                  child: Image.asset(
                    "assets/leftback.png",
                    width: MediaQuery.of(context).size.width * 0.5,
                    height: MediaQuery.of(context).size.height * 0.25,
                  ),
                ),
                Positioned(
                  top: 250,
                  right: -60,
                  child: Image.asset(
                    "assets/rightback.png",
                    width: MediaQuery.of(context).size.width * 0.5,
                    height: MediaQuery.of(context).size.height * 0.25,
                  ),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Image.asset(
                    "assets/rightbottom.png",
                    width: MediaQuery.of(context).size.width,

                    height: MediaQuery.of(context).size.height * 0.4,
                    fit: BoxFit.cover,
                  ),
                ),

                Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      children: [
                        SizedBox(height: 10),
                        isSelected
                            ? Column(
                              children: [
                                Text(
                                  '\$123,99',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.lexend(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 40,
                                  ),
                                ),
                                Text(
                                  'UQDI...ToQe',
                                  textAlign: TextAlign.justify,
                                  style: TextStyle(
                                    color: const Color(0xFF90969E),
                                    fontSize: 14,
                                    fontFamily: 'Gilroy-Medium',
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                                SizedBox(height: 9),
                                Image.asset("assets/line.png"),
                                SizedBox(height: 14),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      width: 150,
                                      height: 76,
                                      decoration: BoxDecoration(
                                        color: const Color(0x3F424951),

                                        borderRadius: BorderRadius.only(
                                          topLeft: Radius.circular(20),
                                          bottomLeft: Radius.circular(20),
                                        ),
                                      ),
                                      child: Center(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceEvenly,
                                          children: [
                                            Text(
                                              "0.005\$",
                                              style: GoogleFonts.lexend(
                                                color: Colors.white,
                                                fontSize: 20,

                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            Text(
                                              'GB B. Maaliyet',
                                              style: GoogleFonts.lexend(
                                                color: const Color(0xFF7D8793),
                                                fontSize: 12,

                                                fontWeight: FontWeight.w400,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 2),
                                    Container(
                                      width: 130,
                                      height: 76,
                                      decoration: BoxDecoration(
                                        color: const Color(0x3F424951),

                                        borderRadius: BorderRadius.only(
                                          topRight: Radius.circular(20),
                                          bottomRight: Radius.circular(20),
                                        ),
                                      ),
                                      child: Center(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceEvenly,
                                          children: [
                                            Text(
                                              "123GB",
                                              style: GoogleFonts.lexend(
                                                color: Colors.white,
                                                fontSize: 20,

                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            Text(
                                              'Tahmini gb',
                                              style: GoogleFonts.lexend(
                                                color: const Color(0xFF7D8793),
                                                fontSize: 12,

                                                fontWeight: FontWeight.w400,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 30),
                              ],
                            )
                            : Column(
                              children: [
                                SizedBox(height: 20),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      width: 150,
                                      height: 76,
                                      decoration: BoxDecoration(
                                        color: const Color(0x3F424951),

                                        borderRadius: BorderRadius.only(
                                          topLeft: Radius.circular(20),
                                          bottomLeft: Radius.circular(20),
                                        ),
                                      ),
                                      child: Center(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceEvenly,
                                          children: [
                                            Text(
                                              'GB B. Maaliyet',
                                              style: GoogleFonts.lexend(
                                                color: const Color(0xFF7D8793),
                                                fontSize: 12,

                                                fontWeight: FontWeight.w400,
                                              ),
                                            ),
                                            Text(
                                              "0.005\$",
                                              style: GoogleFonts.lexend(
                                                color: Colors.white,
                                                fontSize: 20,

                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 2),
                                    Container(
                                      width: 130,
                                      height: 76,
                                      decoration: BoxDecoration(
                                        color: const Color(0x3F424951),

                                        borderRadius: BorderRadius.only(
                                          topRight: Radius.circular(20),
                                          bottomRight: Radius.circular(20),
                                        ),
                                      ),
                                      child: Center(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceEvenly,
                                          children: [
                                            Text(
                                              'Tahmini gb',
                                              style: GoogleFonts.lexend(
                                                color: const Color(0xFF7D8793),
                                                fontSize: 12,

                                                fontWeight: FontWeight.w400,
                                              ),
                                            ),
                                            Text.rich(
                                              TextSpan(
                                                children: [
                                                  TextSpan(
                                                    text: '5.27 ',
                                                    style: GoogleFonts.lexend(
                                                      color: Colors.white,
                                                      fontSize: 20,

                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                  TextSpan(
                                                    text: 'mb/s',
                                                    style: GoogleFonts.lexend(
                                                      color: const Color(
                                                        0xFF7D8792,
                                                      ),
                                                      fontSize: 15,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 8),
                                Text(
                                  '07359bcc-ed6e-416f-a242-13a9079c3901)',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: const Color(0xFF7D8892),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                        isSelected
                            ? SizedBox(height: 0)
                            : SizedBox(
                              height: MediaQuery.sizeOf(context).height * 0.08,
                            ),
                        Center(
                          child:
                              isSelected
                                  ? GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        isSelected = !isSelected;
                                      });
                                    },
                                    child: Image.asset(
                                      "assets/connectbutton.png",
                                      width: 234,
                                      height: 234,
                                      fit: BoxFit.cover,
                                    ),
                                  )
                                  : GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        isSelected = !isSelected;
                                      });
                                    },
                                    child: Container(
                                      width: 234,
                                      height: 234,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Color(0xFF424952),
                                      ),
                                      child: Center(
                                        child: Container(
                                          width: 200,
                                          height: 200,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: Color.fromARGB(
                                              255,
                                              100,
                                              108,
                                              119,
                                            ),
                                          ),
                                          child: Center(
                                            child: Container(
                                              width: 169,
                                              height: 169,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: Colors.white,
                                              ),
                                              child: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Icon(
                                                    CupertinoIcons.power,
                                                    color: Color(0xFF825FFE),
                                                    size: 70,
                                                  ),
                                                  Text(
                                                    'Disconnect',
                                                    style: TextStyle(
                                                      color: Colors.black,
                                                      fontSize: 20,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                        ),
                      ],
                    ),

                    Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Obx(
                            () => Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: List.generate(items.length, (index) {
                                return GestureDetector(
                                  onTap:
                                      () => controller.rowcounter.value = index,
                                  child: Container(
                                    width: 110,
                                    height: 37,
                                    decoration: ShapeDecoration(
                                      shape: RoundedRectangleBorder(
                                        side: BorderSide(
                                          width: 1,
                                          color:
                                              controller.rowcounter.value ==
                                                      index
                                                  ? const Color(0xFF825FFE)
                                                  : const Color(0xFF4A4A61),
                                        ),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(
                                        items[index],
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontFamily: 'Gilroy-Bold',
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ),
                        ),
                        SizedBox(height: 13),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: GestureDetector(
                            onTap: () {
                              _showServerSelector();
                            },
                            child: Container(
                              height: 69,

                              decoration: ShapeDecoration(
                                color: const Color(0xFF23272C),
                                shape: RoundedRectangleBorder(
                                  side: BorderSide(
                                    width: 1,
                                    color: const Color(0xFF3B424A),
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Image.asset(
                                          "assets/select.png",
                                          width: 34,
                                          height: 37,
                                        ),
                                        SizedBox(width: 16),
                                        Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              'Select Country',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 16,

                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    Image.asset(
                                      "assets/arrowdown.png",
                                      width: 34,
                                      height: 37,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 30),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
