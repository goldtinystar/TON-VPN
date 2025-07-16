import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ton/Screens/controller/homecontroller.dart';
import 'package:ton/Service/MultiLanaugeService.dart';
import 'package:ton/theme/theme.dart';

class About extends StatefulWidget {
  const About({super.key});

  @override
  State<About> createState() => _AboutState();
}

class _AboutState extends State<About> {
  var controller = Get.put(HomeController());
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
                      "About Us",
                      defaultText: "About Us",
                    ),
                    style: TextStyle(
                      color: AppColors.secondary,
                      fontFamily: 'InterBold',
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Container(width: 30, height: 10),
                ],
              ),
            ),
            

            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    SizedBox(height: 65),
                    Container(
                      width: 136,
                      height: 136,
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          image: AssetImage('assets/image 4.png'),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    SizedBox(height: 26),
                    Text(
                      'Ton Ocean',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'InterBold',
                        color: Colors.black,
                        fontSize: 30,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Text(
                        MultiLanguage.Translate(
                          "description",
                          defaultText:
                              "1.1.1.1'in bir VPN Yapılandırması eklemesine izin verdiğinizde ne olur?\n\n1.1.1.1 uygulaması etkinleştirdiğiniz hizmetlere bağlı olarak şimdi DNS sorgularınıza müdahale edip bunları güvenli kılmamızı ve cihazınızdaki verileri Cloudflare ağı üzerinden\naktarmamızı sağlayan bir VPN profili yükleyecek. Cihazınızda uygulamayı etkinleştirdiğinizde yalnızca ağımıza gönderilen kısıtlı DNS sorgu ve trafik verilerini (yük hariç) toplarız. Tüm bilgiler, Gizlilik Politikamıza uygun olarak işlenir.",
                        ),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: const Color(0xFF777777),
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          height: 1.85,
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
