import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:ton/Screens/Home/ui/home.dart';
import 'package:ton/Screens/controller/barcodeScannerController.dart';
import 'package:ton/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:ton/Screens/controller/homecontroller.dart';
import 'package:ton/Service/MultiLanaugeService.dart';
import 'package:ton/Service/VPNService.dart';

class Differentkey extends StatefulWidget {
  const Differentkey({super.key});

  @override
  State<Differentkey> createState() => _DifferentkeyState();
}

class _DifferentkeyState extends State<Differentkey> {
  var controller = Get.put(HomeController());
  var barcodeController = Get.put(BarcodeScannerController());

  @override
  void dispose() {
    barcodeController.accessKeyController.clear();
    controller.invalidToeken.value = "";
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() => Scaffold(
      body: Column(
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
                  MultiLanguage.Translate("Different Key" , defaultText: "Different Key"),
                  style: TextStyle(
                    fontFamily: 'InterBold',
                    color: AppColors.secondary,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                GestureDetector(
                  onTap: () async {
                    if (VPNConnectionService.status.value != VPNStatus.disconnected) {
                      // Show Snackbar to show user to disconnect vpn first
                      Get.snackbar(
                        MultiLanguage.Translate("Error" , defaultText: "Error"),
                        "${MultiLanguage.Translate("First disconnect VPN to add new key" , defaultText: "First disconnect VPN to add new key")}",
                        backgroundColor: Colors.red,
                        colorText: Colors.white,
                        duration: Duration(seconds: 2),
                      );
                      return;
                    }
                    String enteredKey =
                        barcodeController.accessKeyController.text.trim();

                    if (enteredKey.isEmpty) {
                      Get.snackbar(
                        MultiLanguage.Translate("Error" , defaultText: "Error"),
                        MultiLanguage.Translate("Please enter a key" , defaultText: "Please enter a key"),
                        backgroundColor: Colors.red,
                        colorText: Colors.white,
                      );
                      return;
                    }

                    bool? isSuccess = await controller.differentAccessKey(
                      enteredKey,
                    );
                    barcodeController.accessKeyController.clear();
                    if (isSuccess) { 
                      Get.to(() => Home(), transition: Transition.fadeIn);
                    }
                  },
                  child: Container(
                    height: 48,
                    width: 60,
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
                        MultiLanguage.Translate("Add" , defaultText: "Add"),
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
                  MultiLanguage.Translate("Enter Your Key" , defaultText: "Enter Your Key"),
                  style: TextStyle(
                    color: const Color(0xFF777777),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 12),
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
                controller: barcodeController.accessKeyController,
                // textAlignVertical: TextAlignVertical.center,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9A-Fa-f-]')),
                  LengthLimitingTextInputFormatter(36),
                  _AccessKeyFormatter(),
                ],
                decoration: InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 15,
                  ),

                  hintText: "3fe09203-...-5123fef",
                  hintStyle: TextStyle(
                    color: const Color(0xFF8D8D8D),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  suffixIcon: GestureDetector(
                    onTap: () {
                      barcodeController.scanBarcode();
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Image.asset(
                        "assets/barcodesanner.png",
                        width: 18,
                        height: 18,
                      ),
                    ),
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
          Obx(
            () => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Row(
                children: [
                  Text(
                    MultiLanguage.Translate(controller.invalidCodeKey.value , defaultText: controller.invalidToeken.value),
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ));
  }
}

class _AccessKeyFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Remove all non-alphanumeric characters except hyphens
    String text = newValue.text.replaceAll(RegExp(r'[^0-9A-Fa-f-]'), '');
    
    // Remove existing hyphens to avoid conflicts
    text = text.replaceAll('-', '');
    
    // Apply the mask pattern: HHHHHHHH-HHHH-HHHH-HHHH-HHHHHHHHHHHH
    if (text.length > 0) {
      String masked = '';
      for (int i = 0; i < text.length && i < 32; i++) {
        if (i == 8 || i == 12 || i == 16 || i == 20) {
          masked += '-';
        }
        masked += text[i];
      }
      text = masked;
    }
    
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
