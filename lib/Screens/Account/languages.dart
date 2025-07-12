// ignore_for_file: unused_import

import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ton/Screens/Models/Languages/languages_model.dart';
import 'package:ton/Screens/Urls/urls.dart';
import 'package:ton/Screens/controller/homecontroller.dart';
import 'package:ton/theme/theme.dart';

class Languages extends StatefulWidget {
  const Languages({super.key});

  @override
  State<Languages> createState() => _LanguagesState();
}

class _LanguagesState extends State<Languages> {
  var homeController = Get.put(HomeController());
  bool isLoading = true;
  String loadingLan = '';

  @override
  void initState() {
    super.initState();
    homeController.getExistingLanguages();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: true,
        top: true,
        left: false,
        right: false,
        child: Column(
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
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  Text(
                    homeController.currentLanguage["language"] ?? "Language",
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
            SizedBox(height: 30),
            Expanded(
              child: Obx(() {
                return ListView.builder(
                  padding: EdgeInsets.all(0),
                  shrinkWrap: true,
                  physics: ClampingScrollPhysics(),
                  itemCount: homeController.languageModel.value.language.length,
                  itemBuilder: (context, index) {
                    final language =
                        homeController.languageModel.value.language[index];
                    final languageSlug = language.filePath.split('/').last.split('.').first;
                    final isSelected =
                        homeController.language.value == languageSlug;

                    return GestureDetector(
                      onTap: () async {
                        log("Selected Language: ${language.name}");
                        log(
                          "Selected Language File Path: ${language.filePath}",
                        );
                        setState(() {
                          loadingLan =
                              language.filePath
                                  .split('/')
                                  .last
                                  .split('.')
                                  .first;
                        });
                        await homeController.setCurrentLanguage(
                          languageSlug,
                          language.filePath,
                        );
                        setState(() {
                          loadingLan = '';
                          homeController.selectedIndex.value = index;
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color:
                              isSelected
                                  ? const Color(0xFF0098EA)
                                  : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x0C000000),
                              blurRadius: 12,
                              offset: Offset(0, 8),
                              spreadRadius: 0,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 32,
                                  height: 32,
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(50),
                                    child: SvgPicture.network(
                                      'https://naeconot.com/flags/${language.slug}',
                                      fit: BoxFit.cover,
                                      placeholderBuilder:
                                          (context) => Container(
                                            color: Colors.grey[200],
                                            child: Icon(Icons.flag, size: 16),
                                          ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      language.name,
                                      style: TextStyle(
                                        fontFamily: 'InterBold',
                                        color:
                                            isSelected
                                                ? Colors.white
                                                : Colors.black,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            Obx(() {
                              return homeController.downloadedLanguages
                                      .contains(
                                        language.filePath
                                            .split('/')
                                            .last
                                            .split('.')
                                            .first,
                                      )
                                  ? Container()
                                  : loadingLan ==
                                      language.filePath
                                          .split('/')
                                          .last
                                          .split('.')
                                          .first
                                  ? Container(
                                    height: 25,
                                    width: 25,
                                    child: CircularProgressIndicator(),
                                  )
                                  : Container(
                                    width: 32,
                                    height: 32,
                                    alignment: Alignment.center,
                                    child: Image.asset(
                                      "assets/downlaod.png",
                                      width: 16,
                                      height: 16,
                                    ),
                                  );
                            }),
                          ],
                        ),
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
