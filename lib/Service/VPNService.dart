import 'dart:convert';
import 'dart:io';
import 'package:dart_ping/dart_ping.dart';
import 'package:path_provider/path_provider.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ton/Service/MultiLanaugeService.dart';
import 'package:ton/Service/utils.dart';
import 'package:ton/Service/vpn_android_service.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:flutter/material.dart';
import 'package:tray_manager/tray_manager.dart';

enum VPNStatus { connected, disconnected, connecting, disconnecting, error }

enum VPNType { shadowsocks, warp, websocket }

abstract class VPNService {
  Future<void> connect(dynamic config);
  Future<void> disconnect();
  Future<VPNStatus> getStatus();
  Future<void> onChangeVPNStatus(Function(VPNStatus) callback);
}

class CountryModel {
  String countryName;
  String countrySlug;
  String countryFlag;

  CountryModel({
    required this.countryName,
    required this.countrySlug,
    required this.countryFlag,
  });
}

class VPNConnectionService {
  static Rx<VPNStatus> status = VPNStatus.disconnected.obs;
  static Rx<VPNType> type = VPNType.shadowsocks.obs;
  static Rx<bool> adblock = false.obs;
  static Rxn<CountryModel> currentCountry = Rxn<CountryModel>();
  static RxList<CountryModel> countryList = <CountryModel>[].obs;

  static Rx<String> price = "".obs;
  static Rx<String> estimated_remaining_traffic = "".obs;

  static Rx<String> ping_connectivity = "".obs;
  static Rx<int> session_id = 0.obs;

  static RxList<Map<String, dynamic>> dnsList = <Map<String, dynamic>>[].obs;

  static Rxn<VPNService> vpnService = Rxn<VPNService>();

  static Rx<String> ip_address = "".obs;

  static const int TEST_PING_TIME = 5;
  static const int TEST_PING_DELAY = 3;
  static const int DELAY_TIME = 3;

  // Initialize SharedPreferences and load saved values
  static Future<void> initialize() async {
    await loadFromSharedPreferences();

    // Listen to changes and save automatically

    status.listen((value) async {
      if (Platform.isWindows) {
        if (value == VPNStatus.connected) {
          trayManager.setIcon('assets/tray_icon.ico');
        } else {
          trayManager.setIcon('assets/gray_icon.ico');
        }
      }
    });
    type.listen((value) async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('vpn_type', type.value.name);
    });
    adblock.listen((value) async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('vpn_adblock', adblock.value);
    });
    currentCountry.listen((value) async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'vpn_country_slug',
        currentCountry.value?.countrySlug ?? "",
      );
      await prefs.setString(
        'vpn_country_flag',
        currentCountry.value?.countryFlag ?? "",
      );
      await prefs.setString(
        'vpn_country_name',
        currentCountry.value?.countryName ?? "",
      );
    });
    price.listen((value) async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('vpn_price', price.value);
    });
    estimated_remaining_traffic.listen((value) async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'vpn_estimated_remaining_traffic',
        estimated_remaining_traffic.value,
      );
    });
    ping_connectivity.listen((value) async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('vpn_ping_connectivity', ping_connectivity.value);
    });

    // Initialize VPNService clearly
    if (Platform.isWindows) {
      vpnService.value = Get.put<VPNService>(AndroidV2RayService());
      vpnService.value?.onChangeVPNStatus((vpn_status) {
        if (status.value == VPNStatus.connected &&
            vpn_status == VPNStatus.disconnected) {
          disconnectVPN();
        }
      });
      await Future.delayed(Duration(seconds: DELAY_TIME));
      VPNStatus vpn_status =
          await vpnService.value?.getStatus() ?? VPNStatus.disconnected;
      if (vpn_status == VPNStatus.connected) {
        if (await testConnection()) {
          status.value = VPNStatus.connected;
        } else {
          disconnectVPN();
        }
      }
    } else if (Platform.isAndroid) {
      vpnService.value = Get.put<VPNService>(AndroidV2RayService());
      vpnService.value?.onChangeVPNStatus((vpn_status) {
        if (status.value == VPNStatus.connected &&
            vpn_status == VPNStatus.disconnected) {
          disconnectVPN();
        }
      });
      await Future.delayed(Duration(seconds: DELAY_TIME));
      VPNStatus vpn_status =
          await vpnService.value?.getStatus() ?? VPNStatus.disconnected;
      if (vpn_status == VPNStatus.connected) {
        if (await testConnection()) {
          status.value = VPNStatus.connected;
        } else {
          disconnectVPN();
        }
      }
    } else {
      throw Exception("Platform not supported");
    }
  }

  // Load values from SharedPreferences
  static Future<void> loadFromSharedPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      // Load VPN type
      final typeString = prefs.getString('vpn_type');
      if (typeString != null) {
        type.value = VPNType.values.firstWhere(
          (e) => e.name == typeString,
          orElse: () => VPNType.shadowsocks,
        );
      }

      // Load adblock setting
      adblock.value = prefs.getBool('vpn_adblock') ?? false;

      // Load country slug
      currentCountry.value = CountryModel(
        countryName: prefs.getString('vpn_country_name') ?? "",
        countrySlug: prefs.getString('vpn_country_slug') ?? "",
        countryFlag: prefs.getString('vpn_country_flag') ?? "",
      );

      // Load price
      price.value = prefs.getString('vpn_price') ?? "";

      // Load estimated remaining traffic
      estimated_remaining_traffic.value =
          prefs.getString('vpn_estimated_remaining_traffic') ?? "";

      // Load ping connectivity
      ping_connectivity.value = prefs.getString('vpn_ping_connectivity') ?? "";
    } catch (e) {
      print('Error loading VPN status from SharedPreferences: $e');
    }
  }

  // Clear all saved values
  static Future<void> clearSharedPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('vpn_type');
      await prefs.remove('vpn_adblock');
      await prefs.remove('vpn_country_slug');
      await prefs.remove('vpn_price');
      await prefs.remove('vpn_estimated_remaining_traffic');
      await prefs.remove('vpn_ping_connectivity');
      await prefs.remove('vpn_country_name');
      await prefs.remove('vpn_country_slug');
      await prefs.remove('vpn_country_flag');
    } catch (e) {
      print('Error clearing VPN status from SharedPreferences: $e');
    }
  }

  static getV2rayConfig() async {
    // Check the ping times
    await checkPingTimes();
    // Get the dns
    dynamic dns = await getDns();
    // Get the bypass subnets
    dynamic domainBypasses = await getBypassSubnets();
    // Get the inbounds
    dynamic inbounds = await getInbounds();
    // Get the outbounds
    dynamic outbounds = await getOutbounds();
    // Get the routing
    dynamic routing = await getRouting(dns["servers"], domainBypasses);
    // Get the policy
    dynamic policy = await getPolicy();

    dynamic remark = MultiLanguage.Translate(
      currentCountry.value?.countrySlug ?? "",
    );
    return {
      "dns": dns,
      "inbounds": inbounds,
      "outbounds": outbounds,
      "routing": routing,
      "policy": policy,
      "remark": remark,
    };
  }

  static getBypassSubnets() async {
    List<String> domainBypasses = [];
    if (BASE_URL.value.isNotEmpty) {
      domainBypasses.add(BASE_URL.value.split("://")[1]);
    }
    return domainBypasses;
  }

  static getOutbounds() async {
    dynamic outbounds = [];
    dynamic config = await fetchConfig();
    dynamic exit = config['exit'];
    dynamic entries = config['entries'];

    // Convert price to string with 2 decimal places
    if (config["price"] is double) {
      price.value = (config["price"] as double).toStringAsFixed(2);
    } else {
      price.value = config["price"].toString();
    }

    // Convert estimated_remaining_traffic to string with 2 decimal places
    if (config["estimated_remaining_traffic"] is double) {
      estimated_remaining_traffic.value =
          (config["estimated_remaining_traffic"] as double).toStringAsFixed(2);
    } else {
      estimated_remaining_traffic.value =
          config["estimated_remaining_traffic"].toString();
    }
    session_id.value = config["session_id"];
    ping_connectivity.value = config["ping_connectivity"];

    if (exit == null) {
      throw Exception("No exit found");
    }
    outbounds.add(
      await buildOutbounds(
        exit["address"],
        exit["port"],
        exit["cipher"],
        exit["secret"],
        serverName: exit["url"] ?? "",
        nextHop: exit["next_hop"] ?? "",
        tag: "proxy",
      ),
    );
    if (entries != null && entries.isNotEmpty) {
      for (var entry in entries) {
        outbounds.add(
          await buildOutbounds(
            entry["address"],
            entry["port"],
            entry["cipher"],
            entry["secret"],
            serverName: entry["url"] ?? "",
            nextHop: entry["next_hop"] ?? "",
            tag: entry["tag"] ?? "",
          ),
        );
      }
    }
    // print("outbounds ----- ${outbounds}");
    // throw Exception("No exit found");
    // Add the direct
    outbounds.add({
      "tag": "direct",
      "protocol": "freedom",
      "settings": {"domainStrategy": "UseIP"},
    });
    // Add the block
    outbounds.add({
      "tag": "block",
      "protocol": "blackhole",
      "settings": {
        "response": {"type": "http"},
      },
    });
    return outbounds;
  }

  static parseUrl(String address) {
    dynamic addressData = {};
    if (address.contains("://")) {
      addressData["protocol"] = address.split("://")[0];
      address = address.split("://")[1];
    }
    if (address.contains(":")) {
      addressData["address"] = address.split(":")[0];
      addressData["port"] = int.parse(address.split(":")[1]);
    } else {
      addressData["address"] = address;
    }
    return addressData;
  }

  static buildOutbounds(
    String server,
    int port,
    String method,
    String password, {
    String tag = "",
    String serverName = "",
    String nextHop = "",
  }) async {
    dynamic streamSettings = {};
    if (VPNConnectionService.type.value == VPNType.websocket) {
      streamSettings = {
        "network": "ws",
        "security": "tls",
        "tlsSettings": {
          "serverName": serverName,
          "allowInsecure": false,
          "show": false,
        },
        "wsSettings": {
          "path": "/",
          "headers": {"Host": serverName},
        },
      };
    }
    if (nextHop != "") {
      streamSettings['sockopt'] = {"dialerProxy": nextHop};
    }
    dynamic proxy = {
      "tag": tag,
      "protocol": "shadowsocks",
      "settings": {
        "servers": [
          {
            "address": server,
            "port": port,
            "method": method,
            "password": password,
            "level": 8,
            "ota": false,
          },
        ],
      },
    };
    print("streamSettings ${streamSettings.isNotEmpty}");
    if (streamSettings.keys.isNotEmpty) {
      proxy['streamSettings'] = streamSettings;
    }
    return proxy;
  }

  static fetchConfig() async {
    dynamic header = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'X-API-SECRET-TOKEN': API_SECRET_TOKEN.value,
      'Language': MultiLanguage.getCurrentLanguageSlug(),
    };
    if (currentCountry.value?.countrySlug == null)
      throw Exception("Country slug is empty");
    print(
      "currentCountry.value?.countrySlug ${currentCountry.value?.countrySlug}",
    );
    dynamic body = {"country_slug": currentCountry.value?.countrySlug};
    if (session_id.value != 0) {
      body["session_id"] = session_id.value.toString();
    }
    final response = await http.post(
      Uri.parse('${BASE_URL.value}/api/${type.value.name}'),
      headers: header,
      body: jsonEncode(body),
    );
    print("response ${response.body}");
    var data = jsonDecode(response.body);
    if (response.statusCode != 200 || data["status"] == false) {
      throw Exception(data["message"]);
    }
    return getConfigFromData(data);
  }

  static getConfigFromData(dynamic data) {
    // Get the key based on the type
    String key = type.value.name;
    print("data ${data}");
    dynamic config = {};
    if (data[key] == null) return null;
    // Check if the price is null
    if (data[key]['price'] == null) return null;
    // Get price configuration
    config['price'] = data[key]['price']['gb_price'];
    config['estimated_remaining_traffic'] =
        data[key]['price']['gb_estimated_remaining_traffic'];

    // Check if the ping config is null
    if (data[key]['ping_config'] == null) return null;
    // Get ping connectivity configuration
    config['ping_connectivity'] = data[key]['ping_config']['connectivity'];

    // Get session id configuration
    config['session_id'] =
        int.tryParse(data[key]['session']['id'].toString()) ?? 0;

    // Get exit configuration
    if (data[key]['exit'] == null) return null;
    dynamic exitData = parseUrl(data[key]['exit']['endpoint']);
    config['exit'] = {
      "address": exitData["address"],
      "port": exitData["port"],
      "cipher": data[key]['exit']['cipher'],
      "secret": data[key]['exit']['secret'],
    };
    if (type.value == VPNType.websocket) {
      dynamic urlData = parseUrl(data[key]['exit']['url']);
      config['exit']['url'] = urlData["address"];
    }

    // config['exit'] = data[key]['exit'];   
    // Get entries configuration
    List<dynamic> entries = [];
    data[key].forEach((entryKey, value) {
      if (entryKey.startsWith("entry")) {
        dynamic addressData = parseUrl(value["endpoint"]);
        dynamic entry = {
          "tag": entryKey,
          "address": addressData["address"],
          "port": addressData["port"],
          "cipher": value["cipher"],
          "secret": value["secret"],
        };

        if (type.value == VPNType.websocket && value["url"] != null) {
          dynamic urlData = parseUrl(value["url"]);
          entry['url'] = urlData["address"];
        }

        entries.add(entry);
      }
    });
    entries.sort((a, b) {
      int getNumber(String tag) {
        final match = RegExp(r'entry(?:_(\d+))?').firstMatch(tag);
        return match?.group(1) != null ? int.parse(match!.group(1)!) : 0;
      }

      return getNumber(a['tag']).compareTo(getNumber(b['tag']));
    });

    if (entries.isNotEmpty) {
      // The first entry becomes 'exit'
      config['exit']['next_hop'] = entries.first['tag'];

      // Chain the entries using 'next_hop'
      for (var i = 0; i < entries.length - 1; i++) {
        entries[i]['next_hop'] = entries[i + 1]['tag'];
      }
    } else {
      // Handle case when there are no entries
      config['exit'] ??= {};
    }

    // add next_hop to the entries and exit
    if (entries.isNotEmpty) {
      for (var i = 0; i < entries.length - 1; i++) {
        entries[i]['next_hop'] = entries[i + 1]['tag'];
      }
      config['entries'] = entries;
    }
    return config;
  }

  // If need to change the dns, send parameters then return the dns
  static getDns() async {
    var headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'X-API-SECRET-TOKEN': API_SECRET_TOKEN.value,
      'Language': MultiLanguage.getCurrentLanguageSlug(),
    };
    final response = await http.post(
      Uri.parse('${BASE_URL.value}/api/get-dns'),
      headers: headers,
    );
    var data = jsonDecode(response.body);
    dynamic dns_config = [];
    if (response.statusCode != 200 ||
        data["status"] != true ||
        data["dns_list"] == null) {
      throw Exception(
        data['message'] != null && data['message'].toString().isNotEmpty
            ? data['message']
            : MultiLanguage.Translate(
              "Failed to get dns from server",
              defaultText: "Failed to get dns from server",
            ),
      );
    }
    dnsList.assignAll(List<Map<String, dynamic>>.from(data["dns_list"]));

    for (var dns in dnsList) {
      if (dns['is_adblock'] == true) {
        dns_config.add(dns['dns']['first_dns']);
        dns_config.add(dns['dns']['second_dns']);
      } else {
        dns_config.add(dns['dns']['first_dns']);
        dns_config.add(dns['dns']['second_dns']);
      }
    }
    return {"servers": dns_config};
  }

  // If need to change the inbounds, send parameters then return the inbounds
  static getInbounds() async {
    dynamic data = [
      {
        "tag": "socks",
        "protocol": "socks",
        "listen": "127.0.0.1",
        "port": 1080,
        "settings": {"auth": "noauth", "udp": true, "userLevel": 8},
        "sniffing": {
          "enabled": true,
          "destOverride": ["http", "tls"],
        },
      },
    ];
    return data;
  }

  static getRouting(dynamic ipBypasses, dynamic domainBypasses) async {
    dynamic rules = [];
    if (ipBypasses.isNotEmpty) {
      rules.add({"type": "field", "ip": ipBypasses, "outboundTag": "direct"});
    }
    if (domainBypasses.isNotEmpty) {
      rules.add({
        "type": "field",
        "domain": domainBypasses,
        "outboundTag": "direct",
      });
    }
    if (VPNConnectionService.adblock.value) {
      rules.add({
        "type": "field",
        "domain": ["geosite:category-ads-all"],
        "outboundTag": "block",
      });
    }
    return {"domainStrategy": "IPIfNonMatch", "rules": rules};
  }

  static getPolicy() async {
    dynamic data = {
      "levels": {
        "8": {
          "connIdle": 300,
          "downlinkOnly": 1,
          "handshake": 4,
          "uplinkOnly": 1,
        },
      },
      "system": {"statsOutboundUplink": true, "statsOutboundDownlink": true},
    };
    return data;
  }

  static checkPingTimes() async {
    dynamic headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'X-API-SECRET-TOKEN': API_SECRET_TOKEN.value,
      'Language': MultiLanguage.getCurrentLanguageSlug(),
    };
    final response = await http.post(
      Uri.parse('${BASE_URL.value}/api/verify-ping-times'),
      headers: headers,
    );
    var data = jsonDecode(response.body);
    if (response.statusCode != 200) {
      throw Exception(
        data["message"] != null && data["message"].toString().isNotEmpty
            ? data["message"]
            : MultiLanguage.Translate(
              "Failed to verify ping connectivity",
              defaultText: "Failed to verify ping connectivity",
            ),
      );
    }
    bool is_status = data["status"];
    dynamic pingResults = {};
    if (is_status) {
      return true;
    } else {
      dynamic ips = await getIPAddresses();
      if (ips.length > 0) {
        for (final ip in ips) {
          final result = await checkPingTimeOfIp(ip['ip']);
          pingResults[ip['uniq_id']] = result;
        }
        final response = await http.post(
          Uri.parse('${BASE_URL.value}/api/ping-times'),
          headers: headers,
          body: jsonEncode(pingResults),
        );
        var res = jsonDecode(response.body);
        if (response.statusCode != 200 || res["status"] != true) {
          throw Exception(
            res["message"] != null && res["message"].toString().isNotEmpty
                ? res["message"]
                : MultiLanguage.Translate(
                  "Failed to verify ping times",
                  defaultText: "Failed to verify ping times",
                ),
          );
        }
        return true;
      } else {
        throw Exception(
          MultiLanguage.Translate(
            "No ip address found",
            defaultText: "No ip address found",
          ),
        );
      }
    }
  }

  static getIPAddresses() async {
    dynamic headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'X-API-SECRET-TOKEN': API_SECRET_TOKEN.value,
      'Language': MultiLanguage.getCurrentLanguageSlug(),
    };
    final response = await http.post(
      Uri.parse('${BASE_URL.value}/api/get-ips'),
      headers: headers,
    );
    var data = jsonDecode(response.body);
    if (response.statusCode != 200 ||
        data["status"] != true ||
        data["ips"] == null) {
      throw Exception(
        data["message"] != null && data["message"].toString().isNotEmpty
            ? data["message"]
            : MultiLanguage.Translate(
              "failed_get_ip",
              defaultText: "Failed to get ip address",
            ),
      );
    }
    return data["ips"];
  }

  static checkPingTimeOfIp(String ip) async {
    try {
      final ping = Ping(ip, count: 1, timeout: 2);
      final response = await ping.stream.first;
      if (response.response != null && response.response!.time != null) {
        return response.response!.time!.inMilliseconds;
      }
      return 999;
    } catch (e) {
      return 999;
    }
  }

  static testConnection({int index_ping = 1, String url = ""}) async {
    try {
      final response = await http
          .get(Uri.parse(url.isEmpty ? ping_connectivity.value : url))
          .timeout(Duration(seconds: TEST_PING_DELAY));
      if (response.statusCode == 204 || response.statusCode == 200) {
        return true;
      } else {
        throw Exception("Failed to test connection");
      }
    } catch (e) {
      print("testConnection error ${e}");
      if (index_ping < TEST_PING_TIME) {
        return await testConnection(index_ping: index_ping + 1);
      }
      return false;
    }
  }

  static connectVPN() async {
    try {
      status.value = VPNStatus.connecting;

      // Fetch the config
      var config = await getV2rayConfig();
      if (status.value == VPNStatus.disconnecting) {
        status.value = VPNStatus.disconnected;
        return;
      }

      // Connect safely
      await vpnService.value!.connect(config);
      await Future.delayed(Duration(seconds: DELAY_TIME));
      if (status.value == VPNStatus.disconnecting) {
        await vpnService.value?.disconnect();
        status.value = VPNStatus.disconnected;
        return;
      }

      bool is_connected = await testConnection();
      if (status.value == VPNStatus.disconnecting) {
        await vpnService.value?.disconnect();
        status.value = VPNStatus.disconnected;
        return;
      }

      if (is_connected) {
        status.value = VPNStatus.connected;
        session_id.value = 0;
        return;
      } else {
        await vpnService.value?.disconnect();
        await Future.delayed(Duration(seconds: DELAY_TIME));

        // Only retry if not disconnecting
        if (status.value != VPNStatus.disconnecting) {
          await connectVPN();
        }
      }
    } catch (e) {
      // Only show error if not disconnecting
      if (status.value != VPNStatus.disconnecting) {
        Fluttertoast.showToast(
          msg: MultiLanguage.Translate(e.toString(), defaultText: e.toString()),
          backgroundColor: Colors.red,
          textColor: Colors.white,
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.BOTTOM,
        );
      }
      status.value = VPNStatus.disconnected;
    } finally {
      session_id.value = 0;
    }
  }

  static disconnectVPN() async {
    // Set disconnecting status first to cancel any ongoing operations
    if (status.value == VPNStatus.connecting) {
      status.value = VPNStatus.disconnecting;
      return;
    }
    status.value = VPNStatus.disconnecting;
    await vpnService.value?.disconnect();
    // Disconnect the VPN service

    // Set final disconnected status
    status.value = VPNStatus.disconnected;
  }
}
