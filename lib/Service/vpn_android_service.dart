import 'dart:convert';
import 'dart:developer';
import 'package:get/get.dart';
import 'package:flutter_v2ray/flutter_v2ray.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ton/Service/utils.dart';
 
class V2RayService extends GetxController {
  late FlutterV2ray _flutterV2ray;
  final isRunning = false.obs;
  final currentConfig = Rx<Map<String, dynamic>?>(null);
  final connectionStatus = VPNConnectionStatus.disconnected.obs;
  final configList = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    _flutterV2ray = FlutterV2ray(
      onStatusChanged: handleV2RayStatus, 
    ); // Initialize the instance here
    _flutterV2ray.initializeV2Ray();
    loadConfigs();
  }

  void handleV2RayStatus(V2RayStatus status) {  
    if (status.state == "CONNECTED") {
      connectionStatus.value = VPNConnectionStatus.connected;
      isRunning.value = true;
    } else if (status.state == "DISCONNECTED") {
      connectionStatus.value = VPNConnectionStatus.disconnected;
      isRunning.value = false;
    } else if (status.state == "CONNECTING") {
      connectionStatus.value = VPNConnectionStatus.connecting;
    } else {
      connectionStatus.value = VPNConnectionStatus.error;
    }
  }

  Future<void> loadConfigs() async {
    final prefs = await SharedPreferences.getInstance();
    final configsString = prefs.getString('v2rayConfigs');
    if (configsString != null) {
      final List<dynamic> configs = jsonDecode(configsString);
      configList.assignAll(configs.cast<Map<String, dynamic>>());
    }
  }

  Future<void> saveConfigs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('v2rayConfigs', jsonEncode(configList));
  }

  Future<void> addConfig(Map<String, dynamic> config) async {
    configList.add(config);
    await saveConfigs();
  }

  Future<void> setCurrentConfig(Map<String, dynamic> config) async {
    currentConfig.value = config;
    await addConfig(config);
  }

  parseConfig(url) {
    var parser = FlutterV2ray.parseFromURL(url);
    log('Parsed Config: ${parser.getFullConfiguration()}');
  }

  Future<void> connectV2Ray({
    required String endpoint,
    required String cipher,
    required String secret,
    required int port,
    required List<dynamic> dns,
    required bool isWebSocket,
    required bool isMultiHop,
    List? outBounds,
    String? serverName,
    String? prefix,
    String remark = 'default',
  }) async {
    connectionStatus.value = VPNConnectionStatus.connecting;
    try {
      await _flutterV2ray.requestPermission();
      await _flutterV2ray.initializeV2Ray(notificationIconResourceName: "ic_vpn_notification", notificationIconResourceType: "mipmap");

      log('IsWebSocket: $isWebSocket');
      var json =
          isWebSocket
              ? isMultiHop
                  ? getWebSocketMultihopConfig(
                    endpoint,
                    cipher,
                    secret,
                    serverName.toString(),
                    port,
                    outBounds!,
                    dns,
                  )
                  : getWebSocketConfig(
                    endpoint,
                    cipher,
                    secret,
                    port,
                    dns,
                    serverName.toString(),
                  )
              : isMultiHop
              ? getV2rayMultihopConfig(
                endpoint,
                cipher,
                secret,
                port,
                outBounds!,
                dns,
              )
              : getV2RayConfig(endpoint, cipher, secret, port, dns);
      print('V2Ray Config: ${json.toString()}');
      await _flutterV2ray.startV2Ray(config: json, remark: endpoint);
      isRunning.value = true;
      // connectionStatus will be set by onStatusChanged
    } catch (e) {
      connectionStatus.value = VPNConnectionStatus.error;
      isRunning.value = false;
      rethrow;
    }
  }

  Future<void> disconnectV2Ray() async {
    try {
      await _flutterV2ray.stopV2Ray();
      isRunning.value = false;
      connectionStatus.value = VPNConnectionStatus.disconnected;
      currentConfig.value = null;
    } catch (e) {
      connectionStatus.value = VPNConnectionStatus.error;
      rethrow;
    }
  }

  getV2rayMultihopConfig(
    String endpoint,
    String cipher,
    String secret,
    int port,
    List<dynamic> outBounds,
    List<dynamic> dns,
  ) {
    return jsonEncode({
      "dns": {"servers": dns},
      "inbounds": [
        {
          "tag": "socks",
          "protocol": "socks",
          "listen": "127.0.0.1",
          "port": 10808,
          "settings": {"auth": "noauth", "udp": true, "userLevel": 8},
          "sniffing": {
            "enabled": true,
            "destOverride": ["http", "tls"],
          },
        },
      ],
      "log": {"loglevel": "debug"},
      "outbounds": outBounds,
      "routing": {
        "domainStrategy": "IPIfNonMatch",
        "rules": [
          {
            "type": "field",
            "port": "53",
            "network": "udp",
            "ip": [
              "8.8.8.8",
              "8.4.4.4",
              "1.1.1.1",
              "1.0.0.1",
              "94.140.14.14",
              "94.140.15.15",
            ],
            "outboundTag": "direct",
          },
          {"type": "field", "network": "tcp,udp", "outboundTag": "exit"},
        ],
      },
      "policy": {
        "levels": {
          "8": {
            "connIdle": 300,
            "downlinkOnly": 1,
            "handshake": 4,
            "uplinkOnly": 1,
          },
        },
        "system": {"statsOutboundUplink": true, "statsOutboundDownlink": true},
      },
    });
  }

  String getV2RayConfig(
    String endpoint,
    String cipher,
    String secret,
    int port,
    List<dynamic> dns,
  ) {
    return jsonEncode({
      "log": {"access": "", "error": "", "loglevel": "error", "dnsLog": false},
      "inbounds": [
        {
          "tag": "in_proxy",
          "port": 1080,
          "protocol": "socks",
          "listen": "127.0.0.1",
          "settings": {"auth": "noauth", "udp": true, "userLevel": 8},
          "sniffing": {"enabled": false},
        },
      ],
      "outbounds": [
        {
          "tag": "proxy",
          "protocol": "shadowsocks",
          "settings": {
            "servers": [
              {
                "address": endpoint,
                "method": cipher,
                "ota": false,
                "password": secret,
                "port": port,
                "level": 8,
              },
            ],
          },
          "streamSettings": {"network": "tcp", "security": ""},
          "mux": {"enabled": false, "concurrency": 8},
        },
        {
          "tag": "direct",
          "protocol": "freedom",
          "settings": {"domainStrategy": "UseIp"},
        },
        {"tag": "blackhole", "protocol": "blackhole"},
      ],
      "dns": {"servers": dns},
      "routing": {"domainStrategy": "UseIp"},
    });
  }

  getWebSocketMultihopConfig(
    String endpoint,
    String cipher,
    String secret,
    String serverName,
    int port,
    List<dynamic> outBounds,
    List<dynamic> dns,
  ) {
    return jsonEncode({
      "dns": {"servers": dns},
      "inbounds": [
        {
          "tag": "socks",
          "protocol": "socks",
          "listen": "127.0.0.1",
          "port": port,
          "settings": {"auth": "noauth", "udp": true, "userLevel": 8},
          "sniffing": {
            "enabled": true,
            "destOverride": ["http", "tls"],
          },
        },
      ],
      "log": {"loglevel": "warning"},
      "outbounds": outBounds,
      "routing": {
        "domainStrategy": "IPIfNonMatch",
        "rules": [
          {
            "type": "field",
            "port": "53",
            "network": "udp",
            "ip": dns,
            "outboundTag": "direct",
          },
          {"type": "field", "network": "tcp,udp", "outboundTag": "exit"},
        ],
      },
      "policy": {
        "levels": {
          "8": {
            "connIdle": 300,
            "downlinkOnly": 1,
            "handshake": 4,
            "uplinkOnly": 1,
          },
        },
        "system": {"statsOutboundUplink": true, "statsOutboundDownlink": true},
      },
      "remarks": "Customized DNS Configuration",
    });
  }

  getWebSocketConfig(
    String endpoint,
    String cipher,
    String secret,
    int port,
    List<dynamic> dns,
    String serverName,
  ) {
    return jsonEncode({
      "dns": {"servers": dns},
      "inbounds": [
        {
          "tag": "socks",
          "protocol": "socks",
          "listen": "127.0.0.1",
          "port": port,
          "settings": {"auth": "noauth", "udp": true, "userLevel": 8},
          "sniffing": {
            "enabled": true,
            "destOverride": ["http", "tls"],
          },
        },
      ],
      "log": {"loglevel": "warning"},
      "outbounds": [
        {
          "tag": "proxy",
          "protocol": "shadowsocks",
          "settings": {
            "servers": [
              {
                "address": endpoint,
                "port": port,
                "method": cipher,
                "password": secret,
                "level": 8,
                "ota": false,
              },
            ],
          },
          "streamSettings": {
            "network": "ws",
            "security": "tls",
            "tlsSettings": {"allowInsecure": false, "serverName": serverName},
            "wsSettings": {
              "path": "",
              "headers": {"Host": serverName},
            },
          },
        },
        {
          "tag": "direct",
          "protocol": "freedom",
          "settings": {"domainStrategy": "UseIP"},
        },
        {
          "tag": "block",
          "protocol": "blackhole",
          "settings": {
            "response": {"type": "http"},
          },
        },
      ],
      "routing": {
        "domainStrategy": "IPIfNonMatch",
        "rules": [
          {
            "type": "field",
            "port": "53",
            "network": "udp",
            "ip": dns,
            "outboundTag": "direct",
          },
        ],
      },
      "policy": {
        "levels": {
          "8": {
            "connIdle": 300,
            "downlinkOnly": 1,
            "handshake": 4,
            "uplinkOnly": 1,
          },
        },
        "system": {"statsOutboundUplink": true, "statsOutboundDownlink": true},
      },
      "remarks": "Customized DNS Configuration",
    });
  }
}

