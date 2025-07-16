import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ton/Screens/controller/homecontroller.dart';
import 'package:ton/Service/MultiLanaugeService.dart';
import 'package:ton/theme/theme.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Balance extends StatefulWidget {
  const Balance({super.key});

  @override
  State<Balance> createState() => _BalanceState();
}

class _BalanceState extends State<Balance> {
  var controller = Get.put(HomeController());
  String supportKey = "";

  Future<void> _refreshData() async {
    await controller.getBalance();
    await controller.balanceHistory();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: true,
        top: false,
        left: false,

        right: false,
        child: RefreshIndicator(
          color: Colors.white,
          onRefresh: _refreshData,
          child: Column(
            children: [
              SizedBox(height: 60),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Back button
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
                        "Balance",
                        defaultText: "Balance",
                      ),
                      style: TextStyle(
                        fontFamily: 'InterBold',
                        color: AppColors.secondary,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Container(width: 30, height: 10),
                  ],
                ),
              ),
              SizedBox(height: 28),

              // Balance Container
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Container(
                          width: double.infinity,
                          height: 150,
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
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20.0,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              spacing: 10,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      spacing: 10,
                                      children: [
                                        Container(
                                          width: 30,
                                          height: 30,
                                          clipBehavior: Clip.antiAlias,
                                          decoration: BoxDecoration(),
                                          child: Image.asset(
                                            'assets/bxs_badge-dollar.png',
                                          ),
                                        ),
                                        Text(
                                          "\$ ${double.parse(controller.balance.value!.balance.toString()).toStringAsFixed(2)}",
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontFamily: 'InterBold',
                                            color: Colors.black,
                                            fontSize: 22,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ],
                                    ),
                                    FutureBuilder<SharedPreferences>(
                                      future: SharedPreferences.getInstance(),
                                      builder: (context, snapshot) {
                                        String supportKey = "";
                                        if (snapshot.connectionState ==
                                                ConnectionState.done &&
                                            snapshot.hasData) {
                                          supportKey =
                                              snapshot.data!.getString(
                                                "supportKey",
                                              ) ??
                                              "";
                                        }
                                        return GestureDetector(
                                          onTap:
                                              () => launchUrl(
                                                Uri.parse(
                                                  'https://pay.tonocean.com/${supportKey}',
                                                ),
                                              ),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 7,
                                            ),
                                            decoration: ShapeDecoration(
                                              color: const Color(0xFF0098EA),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                            ),
                                            child: Row(
                                              spacing: 7,
                                              children: [
                                                Container(
                                                  width: 18,
                                                  height: 18,
                                                  clipBehavior: Clip.antiAlias,
                                                  decoration: BoxDecoration(),
                                                  child: Image.asset(
                                                    'assets/ph_hand-deposit-fill.png',
                                                  ),
                                                ),
                                                Text(
                                                  MultiLanguage.Translate(
                                                    "Deposit",
                                                    defaultText: "Deposit",
                                                  ),
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                    fontFamily: 'InterBold',
                                                    color: Colors.white,
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                                Container(
                                  width: double.infinity,
                                  height: 1,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE7E7E7),
                                  ),
                                ),
                                Text(
                                  MultiLanguage.Translate(
                                    "page_layout_description",
                                    defaultText:
                                        "It is a long established fact that a reader will be distracted by the readable content of a page when looking at its layout.",
                                  ),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: const Color(0xFF777777),
                                    fontSize: 10.50,
                                    fontWeight: FontWeight.w400,
                                    height: 1.52,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 10),
                      // Transaction List Items
                      Obx(() {
                        if (controller.noTransactions.value) {
                          print("No transactions found");
                          return Center(
                            child: Text(
                              MultiLanguage.Translate(
                                "no_transactions_found",
                                defaultText: "No transactions found!",
                              ),
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.black,
                              ),
                            ),
                          );
                        } else {
                          return ListView.builder(
                            shrinkWrap: true,
                            padding: EdgeInsets.zero,
                            physics: ClampingScrollPhysics(),
                            itemCount: controller.balanceHistoryList.length,
                            itemBuilder: (context, index) {
                              final transaction =
                                  controller.balanceHistoryList[index];
                              return _buildTransactionItem(
                                icon: "assets/bxs_badge-dollar.png",
                                date:
                                    transaction["date"] != null
                                        ? (() {
                                          log(transaction["date"].toString());
                                          DateTime? parsedDate =
                                              DateTime.fromMillisecondsSinceEpoch(
                                                int.parse(
                                                      transaction["date"]
                                                          .toString(),
                                                    ) *
                                                    1000,
                                              );
                                          return "${parsedDate.day.toString().padLeft(2, '0')}/${parsedDate.month.toString().padLeft(2, '0')}/${parsedDate.year}";
                                          return transaction["date"].toString();
                                        })()
                                        : "Unknown Date",
                                amount: transaction["amount"].toString(),
                                type: transaction["type"],
                              );
                            },
                          );
                        }
                      }),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        height: MediaQuery.of(context).size.height * 0.13,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Container(
                width: double.infinity,
                height: 1,
                decoration: BoxDecoration(color: const Color(0xFFE0E0E0)),
              ),
            ),
            SizedBox(height: 13),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Text(
                MultiLanguage.Translate(
                  "cryptomus_description",
                  defaultText:
                      "At Cryptomus, we're committed to making trading more profitable and newcomer friendly. That's why we offer 0% maker and 0% taker fees on spot trading.",
                ),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: const Color(0xFF777777),
                  fontSize: 10,
                  fontFamily: 'Sora',
                  fontWeight: FontWeight.w400,
                  height: 1.80,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionItem({
    required String icon,
    required String date,
    required String amount,
    required int type,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
      child: Container(
        width: double.infinity,
        height: 80,
        decoration: ShapeDecoration(
          color: const Color(0xFFEEEEEE),
          shape: RoundedRectangleBorder(
            side: BorderSide(width: 1, color: const Color(0xFFDBDBDB)),
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: ShapeDecoration(
                          color: Colors.white,
                          shape: OvalBorder(),
                        ),
                        child: Center(
                          child: Image.asset(
                            type == 4
                                ? "assets/deposit (1).png"
                                : type == 2
                                ? "assets/usage.png"
                                : "assets/usage.png",
                            height: 26,
                            width: 26,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(width: 10),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        type == 1
                            ? MultiLanguage.Translate(
                              "Account Created",
                              defaultText: "Account Created",
                            )
                            : type == 3
                            ? MultiLanguage.Translate(
                              "key_changed",
                              defaultText: "key_changed",
                            )
                            : type == 4
                            ? MultiLanguage.Translate(
                              "Deposit",
                              defaultText: "Deposit",
                            )
                            : type == 2
                            ? MultiLanguage.Translate(
                              "Promo Code",
                              defaultText: "Promo Code",
                            )
                            : type == 5
                            ? MultiLanguage.Translate(
                              "usage_fee",
                              defaultText: "Usage Fee",
                            )
                            : MultiLanguage.Translate(
                              "unknown",
                              defaultText: "Unknown",
                            ),
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          fontFamily: 'InterBold',
                          color:
                              type == 4
                                  ? const Color(0xFF20D52C)
                                  : type == 2
                                  ? const Color(0xFF20D52C)
                                  : AppColors.secondary,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        date,
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          color: const Color(0xFF939393),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "\$ ${double.parse(amount).toStringAsFixed(2)}",
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color:
                          type == 4
                              ? const Color(0xFF20D52C)
                              : type == 2
                              ? const Color(0xFF20D52C)
                              : AppColors.secondary,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    "",
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color: const Color(0xFF939393),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
