import 'dart:io';
import 'package:get/get.dart';
import 'package:ton/Service/vpn_android_service.dart';
import 'package:ton/Service/vpn_windows_service.dart';
import 'package:ton/Service/utils.dart';

class VpnService extends GetxController {
  late final dynamic _platformService;
  final isRunning = false.obs;
  final currentConfig = Rx<Map<String, dynamic>?>(null);
  final connectionStatus = VPNConnectionStatus.disconnected.obs;
  final configList = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    _initializePlatformService();
  }

  void _initializePlatformService() {
    if (Platform.isAndroid) {
      _platformService = Get.put(V2RayService()); 
    } else if (Platform.isWindows) {
      _platformService = Get.put(MihomoService()); 
    } else {
      throw UnsupportedError('Platform not supported');
    }
  }

  // Platform-agnostic connection methods
  Future<void> connect({
    required String server,
    required int port,
    required String password,
    required String method,
    bool enableAdBlock = false,
    List<String> dns = const ['1.1.1.1', '8.8.8.8'],
    bool isWebSocket = false,
    bool isMultiHop = false,
    List? outBounds,
    String? serverName,
    String? prefix,
    String remark = 'default',
  }) async {
    connectionStatus.value = VPNConnectionStatus.connecting;
    
    try {
      if (Platform.isAndroid) {
        await _platformService.connectV2Ray(
          endpoint: server,
          port: port,
          secret: password,
          cipher: method,
          dns: dns,
          isWebSocket: isWebSocket,
          isMultiHop: isMultiHop,
          outBounds: outBounds,
          serverName: serverName,
          prefix: prefix,
          remark: remark,
        );
      } else if (Platform.isWindows) {
        await _platformService.connectMihomo(
          server: server,
          port: port,
          password: password,
          method: method,
          enableAdBlock: enableAdBlock,
          dns: dns,
        );
      }
      
      // Update status based on platform service
      // _updateStatusFromPlatform();
      connectionStatus.value = VPNConnectionStatus.connected;
      isRunning.value = true;

    } catch (e) {
      connectionStatus.value = VPNConnectionStatus.error;
      isRunning.value = false;
      rethrow;
    }
  }

  Future<void> disconnect() async {
    try {
      if (Platform.isAndroid) {
        await _platformService.disconnectV2Ray();
      } else if (Platform.isWindows) {
        await _platformService.disconnectMihomo();
      }
      
      isRunning.value = false;
      connectionStatus.value = VPNConnectionStatus.disconnected;
      currentConfig.value = null;
    } catch (e) {
      connectionStatus.value = VPNConnectionStatus.error;
      rethrow;
    }
  }

  // void _updateStatusFromPlatform() {
  //   if (Platform.isAndroid) {
  //     final v2rayStatus = _platformService.connectionStatus.value;
  //     switch (v2rayStatus) {
  //       case V2RayConnectionStatus.connected:
  //         connectionStatus.value = VpnConnectionStatus.connected;
  //         isRunning.value = true;
  //         break;
  //       case V2RayConnectionStatus.connecting:
  //         connectionStatus.value = VpnConnectionStatus.connecting;
  //         break;
  //       case V2RayConnectionStatus.disconnected:
  //         connectionStatus.value = VpnConnectionStatus.disconnected;
  //         isRunning.value = false;
  //         break;
  //       case V2RayConnectionStatus.error:
  //         connectionStatus.value = VpnConnectionStatus.error;
  //         isRunning.value = false;
  //         break;
  //     }
  //   } else if (Platform.isWindows) {
  //     final mihomoStatus = _platformService.connectionStatus.value;
  //     switch (mihomoStatus) {
  //       case MihomoConnectionStatus.connected:
  //         connectionStatus.value = VpnConnectionStatus.connected;
  //         isRunning.value = true;
  //         break;
  //       case MihomoConnectionStatus.connecting:
  //         connectionStatus.value = VpnConnectionStatus.connecting;
  //         break;
  //       case MihomoConnectionStatus.disconnected:
  //         connectionStatus.value = VpnConnectionStatus.disconnected;
  //         isRunning.value = false;
  //         break;
  //       case MihomoConnectionStatus.error:
  //         connectionStatus.value = VpnConnectionStatus.error;
  //         isRunning.value = false;
  //         break;
  //     }
  //   }
  // }

  // Get platform-specific service for advanced operations
  dynamic get platformService => _platformService;

  // Check if platform is supported
  bool get isPlatformSupported => Platform.isAndroid || Platform.isWindows;

  // Get platform name
  String get platformName {
    if (Platform.isAndroid) return 'Android';
    if (Platform.isWindows) return 'Windows';
    return 'Unknown';
  }

  @override
  void onClose() {
    disconnect();
    super.onClose();
  }
}
