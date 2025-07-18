import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:fluttertoast/fluttertoast.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ton/Service/MultiLanaugeService.dart';
import 'package:ton/Service/utils.dart';

enum VPNStatus { connected, disconnected, connecting, error }

enum VPNType { shadowsocks, warp, websocket }

class VPNConnectionService {
  static Rx<VPNStatus> status = VPNStatus.disconnected.obs;
  static Rx<VPNType> type = VPNType.shadowsocks.obs;
  static Rx<bool> adblock = false.obs;
  static Rx<String> country_slug = "".obs;

  static Rx<String> price = "".obs;
  static Rx<String> estimated_remaining_traffic = "".obs;

  static Rx<String> session_id = "".obs;

  static Rx<String> ping_connectivity = "".obs;

  // Initialize SharedPreferences and load saved values
  static Future<void> initialize() async {
    await loadFromSharedPreferences();

    // Listen to changes and save automatically
    type.listen((value) async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('vpn_type', type.value.name);
      session_id.value = ""; 
    });
    adblock.listen((value) async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('vpn_adblock', adblock.value);
      session_id.value = ""; 
    });
    country_slug.listen((value) async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('vpn_country_slug', country_slug.value);
      session_id.value = ""; 
    });
    price.listen((value) async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('vpn_price', price.value); 
    });
    estimated_remaining_traffic.listen((value) async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('vpn_estimated_remaining_traffic', estimated_remaining_traffic.value); 
    });
    session_id.listen((value) async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('vpn_session_id', session_id.value);
    });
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
      country_slug.value = prefs.getString('vpn_country_slug') ?? "";

      // Load price
      price.value = prefs.getString('vpn_price') ?? "";

      // Load estimated remaining traffic
      estimated_remaining_traffic.value =
          prefs.getString('vpn_estimated_remaining_traffic') ?? "";

      // Load ping connectivity
      ping_connectivity.value = prefs.getString('vpn_ping_connectivity') ?? "";

      // Load session id
      session_id.value = prefs.getString('vpn_session_id') ?? "";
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
      await prefs.remove('vpn_session_id');
    } catch (e) {
      print('Error clearing VPN status from SharedPreferences: $e');
    }
  }

  static getConnectionConfig(String country_slug, {int session_id = 0}) async {
    dynamic data = {"inbounds": ""};
    if (type.value == VPNType.shadowsocks) {
      try {
        dynamic shadowsocksConfig = await getShadowSocksConfig(
          country_slug,
          session_id: session_id,
        );
        data['outbounds'] = shadowsocksConfig['outbounds'];
      } catch (e) {
        return {"error": "Failed to get shadowsocks config"};
      }
    } else if (type.value == VPNType.warp) {
      try {
        dynamic warpConfig = await getWrapConfig(
          country_slug,
          session_id: session_id,
        );
        data['outbounds'] = warpConfig['outbounds'];
      } catch (e) {
        return {"error": "Failed to get warp config"};
      }
    } else if (type.value == VPNType.websocket) {
      try {
        dynamic websocketConfig = await getWebSocketConfig(
          country_slug,
          session_id: session_id,
        );
        data['outbounds'] = websocketConfig['outbounds'];
      } catch (e) {
        return {"error": "Failed to get websocket config"};
      }
    }
    try {
      dynamic dns = await getDns();
      data['dns'] = dns;
    } catch (e) {
      return {"error": "Failed to get dns"};
    }

    return data;
  }

  static getShadowSocksConfig(String country_slug, {int session_id = 0}) async {
    try {
      var headers = <String, String>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'X-API-SECRET-TOKEN': API_SECRET_TOKEN.value,
        'Language': MultiLanguage.getCurrentLanguageSlug(),
      };
      final response = await http.post(
        Uri.parse(BASE_URL + "/api/shadowsocks"),
        headers: headers,
        body:
            session_id != 0
                ? jsonEncode({
                  "country_slug": country_slug,
                  "session_id": session_id,
                })
                : jsonEncode({"country_slug": country_slug}),
      );
      var data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        if (data['status'] == false) {
          Fluttertoast.showToast(
            msg:
                data['message'] != null && data['message'].toString().isNotEmpty
                    ? data['message']
                    : MultiLanguage.Translate(
                      "Failed to get config from server",
                      defaultText: "Failed to get config from server",
                    ),
            backgroundColor: Colors.red,
            textColor: Colors.white,
            toastLength: Toast.LENGTH_LONG,
            gravity: ToastGravity.BOTTOM,
          );
          return null;
        }
        if (data['shadowsocks'] != null &&
            data['shadowsocks']['price'] != null) {
          price.value = data['shadowsocks']['price']['gb_price'];
          estimated_remaining_traffic.value =
              data['shadowsocks']['price']['gb_estimated_remaining_traffic'];
          ping_connectivity.value =
              data['shadowsocks']['ping_config']['connectivity'];
          return data['shadowsocks'];
        } else {
          Fluttertoast.showToast(
            msg:
                data['message'] != null && data['message'].toString().isNotEmpty
                    ? data['message']
                    : MultiLanguage.Translate(
                      "Failed to get config from server",
                      defaultText: "Failed to get config from server",
                    ),
            backgroundColor: Colors.red,
            textColor: Colors.white,
            toastLength: Toast.LENGTH_LONG,
            gravity: ToastGravity.BOTTOM,
          );
          return null;
        }
      } else {
        Fluttertoast.showToast(
          msg:
              data['message'] != null && data['message'].toString().isNotEmpty
                  ? data['message']
                  : MultiLanguage.Translate(
                    "Server is not responding or is down try again later",
                    defaultText:
                        "Server is not responding or is down try again later",
                  ),
          backgroundColor: Colors.red,
          textColor: Colors.white,
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.BOTTOM,
        );
        return null;
      }
    } catch (error) {
      Fluttertoast.showToast(
        msg: MultiLanguage.Translate(
          "Server is not responding or is down try again later",
          defaultText: "Server is not responding or is down try again later",
        ),
        backgroundColor: Colors.red,
        textColor: Colors.white,
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
      );
      return null;
    }
  }

  static getWebSocketConfig(String country_slug, {int session_id = 0}) async {
    try {
      var headers = <String, String>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'X-API-SECRET-TOKEN': API_SECRET_TOKEN.value,
        'Language': MultiLanguage.getCurrentLanguageSlug(),
      };
      final response = await http.post(
        Uri.parse(BASE_URL + '/api/websocket'),
        headers: headers,
        body:
            session_id != 0
                ? jsonEncode({
                  "country_slug": country_slug,
                  "session_id": session_id,
                })
                : jsonEncode({"country_slug": country_slug}), // Example payload
      );
      var data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        if (data['websocket'] != null && data['websocket']['price'] != null) {
          price.value = data['websocket']['price']['gb_price'];
          estimated_remaining_traffic.value =
              data['websocket']['price']['gb_estimated_remaining_traffic'];
          ping_connectivity.value =
              data['websocket']['ping_config']['connectivity'];
        }
        return data['websocket'];
      } else {
        Fluttertoast.showToast(
          msg:
              data['message'] != null && data['message'].toString().isNotEmpty
                  ? data['message']
                  : MultiLanguage.Translate(
                    "Server is not responding or is down try again later",
                    defaultText:
                        "Server is not responding or is down try again later",
                  ),
          backgroundColor: Colors.red,
          textColor: Colors.white,
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.BOTTOM,
        );
        return null;
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: MultiLanguage.Translate(
          "Server is not responding or is down try again later",
          defaultText: "Server is not responding or is down try again later",
        ),
        backgroundColor: Colors.red,
        textColor: Colors.white,
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
      );
      return null;
    }
  }

  static getWrapConfig(String country_slug, {int session_id = 0}) async {
    try {
      var headers = <String, String>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'X-API-SECRET-TOKEN': API_SECRET_TOKEN.value,
        'Language': MultiLanguage.getCurrentLanguageSlug(),
      };
      final response = await http.post(
        Uri.parse(BASE_URL + '/api/warp'),
        headers: headers,
        body:
            session_id != 0
                ? jsonEncode({
                  "country_slug": country_slug,
                  "session_id": session_id,
                })
                : jsonEncode({"country_slug": country_slug}), // Example payload
      );
      var data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        if (data['warp'] != null && data['warp']['price'] != null) {
          price.value = data['warp']['price']['gb_price'];
          estimated_remaining_traffic.value =
              data['warp']['price']['gb_estimated_remaining_traffic'];
          ping_connectivity.value = data['warp']['ping_config']['connectivity'];
        }
        return data['warp'];
      } else {
        Fluttertoast.showToast(
          msg:
              data['message'] != null && data['message'].toString().isNotEmpty
                  ? data['message']
                  : MultiLanguage.Translate(
                    "Server is not responding or is down try again later",
                    defaultText:
                        "Server is not responding or is down try again later",
                  ),
          backgroundColor: Colors.red,
          textColor: Colors.white,
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.BOTTOM,
        );
        return null;
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: MultiLanguage.Translate(
          "Server is not responding or is down try again later",
          defaultText: "Server is not responding or is down try again later",
        ),
        backgroundColor: Colors.red,
        textColor: Colors.white,
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
      );
      return null;
    }
  }

  static getDns() async {}
}
