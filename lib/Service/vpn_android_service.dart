import 'dart:convert';
import 'package:get/get.dart';
import 'package:flutter_v2ray/flutter_v2ray.dart'; 
import 'package:ton/Service/VPNService.dart';
import 'package:ton/Service/utils.dart';
 

class AndroidV2RayService extends GetxController implements VPNService {
  late FlutterV2ray _flutterV2ray;
  Rx<VPNStatus> status = VPNStatus.disconnected.obs;
  Rx<Function(VPNStatus)> statusCallback = (VPNStatus status) {}.obs;
  static const DELAY_TIME = 3;

  @override
  void onInit() {
    super.onInit();
    _flutterV2ray = FlutterV2ray(
      onStatusChanged: onStatusChanged,
    ); // Initialize the instance here
    _flutterV2ray.initializeV2Ray(
      notificationIconResourceName: "ic_vpn_notification",
      notificationIconResourceType: "mipmap",
      // Alternative: try without resource name or use a different approach
    ); 
  }

  void onStatusChanged(V2RayStatus status) {
    print("onStatusChanged ${status.state}");
    if (status.state == "CONNECTED") {
      this.status.value = VPNStatus.connected;
    } else if (status.state == "DISCONNECTED") {
      this.status.value = VPNStatus.disconnected;
    } else if (status.state == "CONNECTING") {
      this.status.value = VPNStatus.connecting;
    } else {
      this.status.value = VPNStatus.error;
    }
    statusCallback.value(this.status.value);
  }

  @override
  Future<void> connect(dynamic config) async {
    await _flutterV2ray.requestPermission();
    await _flutterV2ray.startV2Ray(
      config: jsonEncode(config),
      remark: config["remark"],
    );
  }

  @override
  Future<void> disconnect() async {
    await _flutterV2ray.stopV2Ray();
  }

  @override
  Future<VPNStatus> getStatus() async { 
    return this.status.value;
  }

  @override
  Future<void> onChangeVPNStatus(Function(VPNStatus) callback) async { 
    statusCallback.value = callback;
  }
}
