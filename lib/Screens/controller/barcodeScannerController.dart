import 'package:barcode_scan2/barcode_scan2.dart';
import 'package:get/get.dart';

import 'package:flutter/material.dart';

class BarcodeScannerController extends GetxController {
  var keyValue = ''.obs;
  TextEditingController accessKeyController = TextEditingController();

  @override
  void onInit() {
    super.onInit();

    // Sync the manual input with keyValue
    accessKeyController.addListener(() {
      keyValue.value = accessKeyController.text;
    });
  }

  Future<void> scanBarcode() async {
    try {
      var result = await BarcodeScanner.scan();
      keyValue.value = result.rawContent;
      accessKeyController.text = result.rawContent;
    } catch (e) {
      keyValue.value = 'Failed to get barcode: $e';
    }
  }
}
