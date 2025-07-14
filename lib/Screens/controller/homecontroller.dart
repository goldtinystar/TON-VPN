// ignore_for_file: unused_local_variable, dead_code

import 'dart:io';
import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:dart_ping/dart_ping.dart';
import 'package:ton/Screens/Models/Languages/languages_model.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:ton/Screens/onborading/pages/onborading.dart';
import 'package:ton/Service/vpn_service.dart';
import 'package:ton/Screens/Models/servers_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ton/Screens/Models/Balance/balance_model.dart';
import 'package:ton/Service/utils.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:path_provider/path_provider.dart';
import 'package:ton/Service/MultiLanauge.dart';
import 'package:ton/Service/utils.dart';

class HomeController extends GetxController {
  final RxList<ServerModel> servers =
      <ServerModel>[].obs; // Observable list of servers
  final Rx<BalanceModel?> balance = Rx<BalanceModel?>(
    null,
  ); // Observable for balance
  RxString keyValue = "".obs;
  RxString supportKey = "".obs;
  RxString search = "".obs;
  final RxString currentServer = "".obs;
  RxInt selectedServerIndex = 0.obs;
  RxBool isAdBlock = false.obs;

  final RxString selectedServer = "".obs;
  final RxString selectedCountry = "".obs;
  final RxList<dynamic> notifications = <dynamic>[].obs;
  final RxList<dynamic> balanceHistoryList = <dynamic>[].obs;
  final RxBool noTransactions = false.obs;
  final RxList pingResults = <dynamic>[].obs;
  var currentLanguage = {}.obs; // Default language
  RxInt selectedIndex = 0.obs; // Selected index for languages
  RxList downloadedLanguages = [].obs;
  final RxString language = "en".obs;

  final RxList dnsL = <dynamic>["1.1.1.1", "8.8.8.8"].obs;
  final RxList dnsL2 = <dynamic>["1.1.1.1", "8.8.8.8"].obs;
  final Rx<VPNType> selectedVpnType = VPNType.shadowsocks.obs;
  // final Rx<Langaugesmodel> languageModel =
  //     Langaugesmodel(status: false, language: []).obs;
  final RxString serverprice = "".obs;
  final RxString gb_estimated_remaining_traffic = "".obs;
  final RxList<Map<String, dynamic>> dnsList = <Map<String, dynamic>>[].obs;

  // Add these properties at the top of your HomeController
  final vpnService = Get.put(VpnService());

  RxString invalidToeken = "".obs;
  RxString invalidCodeKey = "".obs;

  final RxString vpnStatus = "Disconnected".obs;
  final RxBool isVpnRunning = false.obs;
  final RxBool isConnecting = false.obs;
  final RxString currentVpnServer = ''.obs;
  final RxList<String> unreadNotifications = <String>[].obs;
  final RxList<String> readNotifications = <String>[].obs;

  // Helper to get API token from SharedPreferences or fallback
  Future<String> getApiToken() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString('apiToken') == null) {
      print("API Token is null");
      return ""; // Fallback to default token
    } else {
      return prefs.getString('apiToken')!;
    }
  }

  // Helper to set API token in SharedPreferences
  Future<void> setApiToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('apiToken', token);
  }

  @override
  void onInit() {
    super.onInit();
    getApiSecretToken();
    getDNS();
    getVPNType();
    getBalance();
    balanceHistory();
    getNotifications();
    fetchAndSetServers();
    getConnectionStage();
    loadFromLocalStorage();
    retrieveServerIPAddresses();
  }

  Future<void> getApiSecretToken() async {
    final prefs = await SharedPreferences.getInstance();
    API_SECRET_TOKEN = prefs.getString('apiToken') ?? '';
    print("API Secret Token: $API_SECRET_TOKEN");
  }

  // Fetch Languages from the API with token
  Future<void> fetchLanguages() async {
    try {
      final apiToken = await getApiToken();
      final response = await http.post(
        Uri.parse(BASE_URL + '/api/languages'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'X-API-SECRET-TOKEN':
              apiToken.isNotEmpty ? apiToken : API_SECRET_TOKEN,
          'Language': language.value,
        },
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print("Data: $data");
        if (data['status'] == true) {
          var responseData;
          if (data['data'] != null) {
            responseData = data['data'];
          } else {
            responseData = data;
          }
          if (responseData['language'] != null) {
            MultiLanguage.languages.clear();
            for (
              var index = 0;
              index < responseData['language'].length;
              index++
            ) {
              var language = responseData['language'][index];
              MultiLanguage.languages.add(
                new Language(
                  name: language['name'],
                  filePath: language['file_path'],
                  slug: language['slug'],
                  flag: language['flag'],
                ),
              );
            }
            return;
          }
          print("Error fetching languages: ${data['message']}");
        } else {
          print("Error fetching languages: ${data['message']}");
        }
      } else {
        print("Failed to fetch languages: ${response.statusCode}");
      }
    } catch (error) {
      print("Error fetching languages: $error");
    }
  }

  // Add this function to your HomeController class
  Future<bool> isBaseUrlWorking() async {
    try {
      // Try to make a simple request to check if the server is reachable
      log("Checking server connection to: $BASE_URL");
      final response = await http
          .get(Uri.parse('$BASE_URL/api/status'))
          .timeout(const Duration(seconds: 5));

      // Check if the response is successful (status code 200-299)
      if (response.statusCode < 200 ||
          response.statusCode >= 300 ||
          response.body != 'ok') {
        log(
          "Server connection failed with status code: ${response.statusCode}",
        );
        return false;
      } else {
        return true;
      }
    } on SocketException catch (e) {
      // No internet connection or server not reachable
      log("Server connection failed: $e");
      return false;
    } on TimeoutException catch (e) {
      // Request timed out
      log("Server connection timeout: $e");
      return false;
    } catch (e) {
      // Any other error
      log("Server connection error: $e");
      return false;
    }
  }

  // Download Specific Language Data and store json in SharedPreferences with jsonEncode
  // Future<void> downloadLanguage(String filePath) async {
  //   try {
  //     final apiToken = await getApiToken();
  //     final response = await http.get(Uri.parse(BASE_URL + filePath));
  //     if (response.statusCode == 200) {
  //       final data = jsonDecode(response.body);
  //       await saveLanguage(filePath, jsonEncode(data));
  //     } else {
  //       print("Failed to download language: ${response.statusCode}");
  //     }
  //   } catch (error) {
  //     print("Error downloading language: $error");
  //   }
  // }

  // getExistingLanguages() async {
  //   for (var language in languageModel.value.language) {
  //     if (await isExistLanguage(
  //       language.filePath,
  //     )) {
  //       downloadedLanguages.add(
  //         language.filePath,
  //       );
  //     }
  //   }
  //   // now get current language
  //   SharedPreferences prefs = await SharedPreferences.getInstance();
  //   String? currentLanguage = prefs.getString('language');
  //   if (currentLanguage != null) {
  //     selectedIndex.value = languageModel.value.language.indexWhere(
  //       (lang) =>
  //           lang.filePath.split('/').last.split('.').first == currentLanguage,
  //     );
  //   } else {
  //     selectedIndex.value = 0; // Default to the first language if none is set
  //   }
  // }

  // Check if a specific language file exists in SharedPreferences and set current language
  // Future<bool> isExistLanguage(String filePath) async {
  //   final prefs = await getApplicationDocumentsDirectory();
  //   return File('${prefs.path}$filePath').exists();
  // }

  // Get the language data from SharedPreferences
  // Future<String> getLanguageData(String filePath) async {
  //   final prefs = await getApplicationDocumentsDirectory();
  //   return File('${prefs.path}$filePath').readAsString();
  // }

  // Future<void> saveLanguage(String filePath, String data) async {
  //   final prefs = await getApplicationDocumentsDirectory();
  //   File('${prefs.path}$filePath').create(recursive: true);
  //   File('${prefs.path}$filePath').writeAsString(data);
  // }

  // Set the current language by key
  // Future<bool> setCurrentLanguage(String key) async {
  //   var langaugeData;
  //   for (var language in languageModel.value.language) {
  //     if (language.slug == key) {
  //       langaugeData = language;
  //       break;
  //     }
  //   }
  //   if (langaugeData == null) {
  //     return false;
  //   }
  //   final prefs = await SharedPreferences.getInstance();
  //   if (await isExistLanguage(langaugeData.filePath)) {
  //     final languageDataString = await getLanguageData(langaugeData.filePath);
  //       print("Language data is empty for key: ${languageDataString.isNotEmpty}");
  //     if (languageDataString.isNotEmpty) {
  //       print("Language data is empty for key: $key");
  //       final languageData = jsonDecode(languageDataString);
  //       final newLanguage = {};
  //       languageData.forEach((key, value) {
  //         if (value is String) {
  //           newLanguage[key] = utf8.decode(value.codeUnits);
  //         } else {
  //           newLanguage[key] = value;
  //         }
  //       });
  //       currentLanguage.value = newLanguage;
  //       language.value = key;
  //       await prefs.setString('language', key);
  //       getExistingLanguages();
  //       getNotifications();
  //     } else {
  //       await downloadLanguage(langaugeData.filePath);
  //       setCurrentLanguage(
  //         key
  //       ); // Retry setting the language after downloading
  //       print("Language data is empty for key: $key");
  //     }
  //   } else {
  //     var langaugeData;
  //     for (var language in languageModel.value.language) {
  //       if (language.slug == key) {
  //         langaugeData = language;
  //         break;
  //       }
  //     }
  //     await downloadLanguage(langaugeData.filePath);
  //     setCurrentLanguage(
  //       key
  //     ); // Retry setting the language after downloading
  //     print("Language file does not exist for key: $key");
  //   }
  //   return true;
  // }

  // Get the current language from SharedPreferences and set it
  // Future<void> getCurrentLanguage() async {
  //   final prefs = await SharedPreferences.getInstance();
  //   String? currentLanguageKey = prefs.getString('language');
  //   if (currentLanguageKey != null) {
  //     if (await isExistLanguage(currentLanguageKey)) {
  //       final languageDataString = await getLanguageData(currentLanguageKey);
  //       if (languageDataString.isNotEmpty) {
  //         final languageData = jsonDecode(languageDataString);
  //         final newLanguage = {};
  //         languageData.forEach((key, value) {
  //           if (value is String) {
  //             newLanguage[key] = utf8.decode(value.codeUnits);
  //           } else {
  //             newLanguage[key] = value;
  //           }
  //         });
  //         currentLanguage.value = newLanguage;
  //         language.value = currentLanguageKey;
  //         getNotifications();
  //         getExistingLanguages();

  //         print("Current Language Loaded: $currentLanguageKey");
  //       } else {
  //         print("Language data is empty for key: $currentLanguageKey");
  //       }
  //     } else {
  //       print("Language file does not exist for key: $currentLanguageKey");
  //     }
  //   } else {
  //     print("No current language set in SharedPreferences");
  //   }
  // }

  Future<void> saveToLocalStorage(String price, String remainingTraffic) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('server_price', price);
    await prefs.setString('remaining_traffic', remainingTraffic);
  }

  Future<void> removeFromLocalStorage() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('server_price');
    await prefs.remove('remaining_traffic');
  }

  Future<void> loadFromLocalStorage() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    serverprice.value = prefs.getString('server_price') ?? '';
    gb_estimated_remaining_traffic.value =
        prefs.getString('remaining_traffic') ?? '';
  }

  selectCurrentIndex(int index) async {
    selectedServerIndex.value = index;
    SharedPreferences pref = await SharedPreferences.getInstance();
    pref.setInt('selectedServerIndex', index);
    print("Selected Index: $index");
  }

  getCurrentIndex() async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    int? index = pref.getInt('selectedServerIndex');
    if (index != null) {
      selectedServerIndex.value = index;
    } else {
      selectedServerIndex.value = 0; // Default value
    }
  }

  switchVPNType(VPNType type) async {
    selectedVpnType.value = type;
    print("Selected VPN Type: ${selectedVpnType.value}");
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('selectedVpnType', selectedVpnType.value.index);
  }

  getVPNType() async {
    final prefs = await SharedPreferences.getInstance();
    int? index = prefs.getInt('selectedVpnType');
    if (index != null) {
      selectedVpnType.value = VPNType.values[index];
    } else {
      selectedVpnType.value = VPNType.shadowsocks; // Default value
    }
  }

  String getConnectionStatus() {
    try {
      // Get current status from vpnService
      var status = vpnService.platformService?.connectionStatus.value;
      switch (status) {
        case VPNConnectionStatus.connected:
          vpnStatus.value = "Disconnect";
          isVpnRunning.value = true;
          return "Connected";
        case VPNConnectionStatus.connecting:
          vpnStatus.value = "Connecting";
          return "Connecting";
        case VPNConnectionStatus.disconnecting:
          vpnStatus.value = "Connect";
          isVpnRunning.value = false;
          return "Disconnecting";
        case VPNConnectionStatus.error:
          vpnStatus.value = "Error";
          isVpnRunning.value = false;
          return "Error";
        case VPNConnectionStatus.disconnected:
          vpnStatus.value = "Connect";
          isVpnRunning.value = false;
          return "Disconnected";
        default:
          vpnStatus.value = "Disconnected";
          isVpnRunning.value = false;
          return "Disconnected";
      }
    } catch (e) {
      log("Error getting connection status: $e");
      vpnStatus.value = "Disconnected";
      isVpnRunning.value = false;
      return "Connect";
    }
  }

  getConnectionStage() {
    Timer.periodic(Duration(milliseconds: 500), (timer) {
      if (isConnecting == false) {
        getConnectionStatus();
        if (isVpnRunning.value == true) {
          trayManager.setIcon('assets/tray_icon.ico');
        } else {
          trayManager.setIcon('assets/gray_icon.ico');
        }
      }
    });
  }

  Future<void> createAccountAndKey() async {
    try {
      Get.dialog(
        Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );
      print(BASE_URL + '/api/create-access-key');
      final headers = <String, String>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Language': language.value,
      };

      final response = await http.post(
        Uri.parse(BASE_URL + '/api/create-access-key'),
        headers: headers,
      );
      print("Response: ${response}");
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == true) {
          print("Account and Key Created: ${data['message']}");
          await setApiToken(data['secret_token']);
          supportKey.value = data['support_pin'];
          keyValue.value = data['secret_token']; // Update the observable

          // Persist both keys in SharedPreferences

          final prefs = await SharedPreferences.getInstance();
          await prefs.remove('apiToken'); // Clear previous token
          await prefs.setString('supportKey', data['support_pin']);
          await prefs.setString('apiToken', data['secret_token']);
          Get.snackbar(
            MultiLanguage.Translate('Success', defaultText: "Success"),
            "${MultiLanguage.Translate('Account and Key Created:', defaultText: "Account and Key Created:")} ${data['message'] != null && data['message'].toString().isNotEmpty ? data['message'] : MultiLanguage.Translate("Account and Key Created", defaultText: "Account and Key Created")}",
            backgroundColor: Colors.green,
            colorText: Colors.white,
            duration: Duration(seconds: 2),
          );
          update(); // Notify listeners to update the UI
        } else {
          print("Error: ${data['message']}");
        }
      } else {
        print("Failed to create account and key: ${response.statusCode}");
      }
    } catch (error) {
      print("Error creating account and key: $error");
    } finally {
      Get.back(); // Close the loading dialog
    }
  }

  Future<void> fetchAndSetServers() async {
    final url = Uri.parse(BASE_URL + '/api/get-countries');
    final apiToken = await getApiToken();
    try {
      var headers = <String, String>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'X-API-SECRET-TOKEN': apiToken.isNotEmpty ? apiToken : API_SECRET_TOKEN,
        'Language': language.value,
      };

      final response = await http.post(url, headers: headers);

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

        // Check if the response contains the 'countries' key and it's a list
        if (responseData is Map<String, dynamic> &&
            responseData['countries'] is List) {
          final countries = responseData['countries'] as List;

          // Parse the data through the model
          final fetchedServers = [
            ServerModel(
              status: responseData['status'],
              countries:
                  countries.map((json) => Country.fromJson(json)).toList(),
            ),
          ];

          // Update the observable list
          servers.assignAll(fetchedServers);
          getCurrentIndex();
        } else {
          print(
            "Invalid response format: 'countries' key missing or not a list",
          );
          Get.to(Onboradingscr());
          throw Exception(
            "Invalid response format: 'countries' key missing or not a list",
          );
        }
      } else {
        print("Failed to fetch servers: ${response.statusCode}");
        Get.to(Onboradingscr());
        throw Exception("Failed to fetch servers: ${response.statusCode}");
      }
    } catch (e) {
      log("Error fetching servers: $e");
      throw Exception("An error occurred while fetching servers.");
    }
  }

  Future<void> getBalance() async {
    final url = Uri.parse(
      BASE_URL + '/api/get-balance',
    ); 
    try {
      final apiToken = await getApiToken();
      var headers = <String, String>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'X-API-SECRET-TOKEN': apiToken.isNotEmpty ? apiToken : API_SECRET_TOKEN,
        'Language': language.value,
      };

      log("API Token: $apiToken");

      final response = await http.post(url, headers: headers);

      print(
        "Raw response: ${response.body}",
      ); // Print raw response for debugging

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        print("Response Data: $responseData");
        // Parse the response into BalanceModel
        if (responseData is Map<String, dynamic>) {
          final fetchedBalance = BalanceModel.fromJson(responseData);
          print("Fetched Balance: ${fetchedBalance.balance}");
          balance.value = fetchedBalance; // Update the observable
          update();
        } else {
          throw Exception("Invalid response format: Expected a JSON object");
        }
      } else {
        throw Exception("Failed to fetch balance: ${response.statusCode}");
      }
    } catch (e) {
      log("Error fetching balance: $e");
      throw Exception("An error occurred while fetching balance.");
    }
  }

  Future<bool> differentAccessKey(String apiToken) async {
    print("API Token: $apiToken");
    final response = await http.post(
      Uri.parse(BASE_URL + '/api/verify-access-key'),
      headers: <String, String>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'X-API-SECRET-TOKEN': apiToken,
        'Language': language.value,
      },
    );
    print("Response: ${response.body}");
    final data = json.decode(response.body);
    print("Data: $data");
    if (data['status'] == true) {
      // Store the API token in SharedPreferences
      await setApiToken(apiToken);
      keyValue.value = apiToken; // Update the observable
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.remove('supportKey');
      await prefs.setString('supportKey', data['support_pin']);
      supportKey.value = data['support_pin'];
      invalidToeken.value = "";
      await getBalance();
      await balanceHistory();
      update(); // Notify listeners to update the UI
      // Show success message
      Get.snackbar(
        MultiLanguage.Translate('Success', defaultText: "Success"),
        MultiLanguage.Translate(
          'Access Key is valid and added successfully',
          defaultText: "Access Key is valid and added successfully",
        ),
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: Duration(seconds: 2),
      );
      return true;
    } else {
      log("Response: ${data}");
      invalidToeken.value =
          data['message'] != null && data['message'].toString().isNotEmpty
              ? data['message']
              : MultiLanguage.Translate(
                'Invalid License Key',
                defaultText: "Invalid License Key",
              );
    }
    return false;
  }

  // Retrieve server IP addresses for the ping operation.
  Future<void> retrieveServerIPAddresses() async {
    try {
      final apiToken = await getApiToken();
      final response = await http.get(
        Uri.parse(
          BASE_URL + '/api/get-ips',
        ), // Replace with your actual API URL
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'X-API-SECRET-TOKEN':
              apiToken.isNotEmpty ? apiToken : API_SECRET_TOKEN,
          'Language': language.value,
        },
      );
      final data = jsonDecode(response.body);
      if (data['status'] == true) {
        final List ipAddresses = data['ips'];
        // Verify ping test
        bool pingTestSuccess = await verifyPingTest();
        if (!pingTestSuccess) {
          await pingIPAddresses(ipAddresses);
          await pingTest();
        } else {
          print("Ping test already verified, skipping ping operation.");
        }
      } else {
        log("Error retrieving server IP addresses: ${data['message']}");
      }
    } catch (error) {
      log("Error: $error");
    }
  }

  Future<bool> verifyPingTest() async {
    try {
      final apiToken = await getApiToken();
      final response = await http.post(
        Uri.parse(
          BASE_URL + '/api/verify-ping-times',
        ), // Replace with your actual API URL
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'X-API-SECRET-TOKEN':
              apiToken.isNotEmpty ? apiToken : API_SECRET_TOKEN,
          'Language': language.value,
        },
      );
      final data = jsonDecode(response.body);
      log("Response Ping Test: $data");
      if (data['status'] == true) {
        print("Ping Verify Success");
        return true;
      } else {
        print("Error sending ping test: ${data['message']}");
        return false;
      }
    } catch (error) {
      log("Error: $error");
      return false;
    }
  }

  pingTest() async {
    try {
      Map<String, int> formattedResults = {};
      for (var result in pingResults) {
        formattedResults[result['ip']] = result['latency'];
      }
      log("Formatted Ping Results: $formattedResults");
      final apiToken = await getApiToken();
      final response = await http.post(
        Uri.parse(
          BASE_URL + '/api/ping-times',
        ), // Replace with your actual API URL
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'X-API-SECRET-TOKEN':
              apiToken.isNotEmpty ? apiToken : API_SECRET_TOKEN,
          'Language': language.value,
        },
        body: jsonEncode(formattedResults),
      );
      final data = jsonDecode(response.body);
      print("Response Ping Test: $data");
      if (data['status'] == true) {
        print("Ping Test Success");
      } else {
        print("Error sending ping test: ${data['message']}");
      }
    } catch (error) {
      log("Error: $error");
    }
  }

  // Ping a list of IP addresses and print the result.
  Future<void> pingIPAddresses(List ipAddresses) async {
    for (final ip in ipAddresses) {
      final result = await pingIPAddress(ip['ip']);
      print("Ping $ip: $result ms");
      pingResults.add({'ip': ip['uniq_id'], 'latency': result});
    }
  }

  // Ping a single IP address and return the latency in milliseconds, or -1 if failed.
  Future<int> pingIPAddress(String ip) async {
    try {
      // Use the dart_ping package for ICMP ping
      // Import 'package:dart_ping/dart_ping.dart'; at the top of your file
      final ping = Ping(ip, count: 1, timeout: 2);
      final response = await ping.stream.first;
      if (response.response != null && response.response!.time != null) {
        return response.response!.time!.inMilliseconds;
      }
      return -1;
    } catch (e) {
      log("Ping error for $ip: $e");
      return -1;
    }
  }

  Future<void> generateNewKey() async {
    print(BASE_URL + '/api/change-access-key');
    final apiToken = await getApiToken();
    print(apiToken);
    try {
      final response = await http.post(
        Uri.parse(BASE_URL + '/api/change-access-key'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'X-API-SECRET-TOKEN':
              apiToken.isNotEmpty ? apiToken : API_SECRET_TOKEN,
          'Language': language.value,
        },
      );
      final data = jsonDecode(response.body);
      print("Response: $data");
      if (data['status'] == true) {
        print("New Access Key: ${data['message']}");
        await setApiToken(data['secret_token']);
        Get.snackbar(
          MultiLanguage.Translate('Success', defaultText: "Success"),
          "${MultiLanguage.Translate('New Access Key', defaultText: "New Access Key")}: ${data['message'] != null && data['message'].toString().isNotEmpty ? data['message'] : MultiLanguage.Translate('New Access Key', defaultText: "New Access Key")}",
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: Duration(seconds: 2),
        );
        keyValue.value = data['secret_token']; // Update the observable
        update(); // Notify listeners to update the UI
      } else {
        Get.snackbar(
          MultiLanguage.Translate('Error', defaultText: "Error"),
          "${MultiLanguage.Translate('Failed to generate new key', defaultText: 'Failed to generate new key')}: ${data['message'] != null && data['message'].toString().isNotEmpty ? data['message'] : MultiLanguage.Translate('Failed to generate new key', defaultText: 'Failed to generate new key')}",
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: Duration(seconds: 2),
        );
      }
    } catch (error) {
      print("Error: $error");
    }
  }

  // Observable list to hold notifications

  Future<void> getNotifications() async {
    // try {
    final apiToken = await getApiToken();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    unreadNotifications.clear();
    readNotifications.clear();
    print("Notifications $apiToken");
    var headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'X-API-SECRET-TOKEN': apiToken.isNotEmpty ? apiToken : API_SECRET_TOKEN,
      'Language': language.value,
    };
    print(BASE_URL + '/api/notifications');
    final response = await http.post(
      Uri.parse(BASE_URL + '/api/notifications'),
      headers: headers,
      body: jsonEncode({"language": language.value}),
    );
    print("Response: ${response.body}");
    var data = jsonDecode(response.body);
    print("Notifications: $data");
    if (data["status"] == true) {
      print("Notifications: ${data['data']}");
      notifications.assignAll(data['notifications'] ?? []);
      for (var i = 0; i < data['notifications'].length; i++) {
        unreadNotifications.add(data['notifications'][i]['date'].toString());
        log("Unread Notification: ${data['notifications'][i]['date']}");
      }
      checkNotifications();
    } else {
      print("Error: ${data['message']}");
    }
  }

  readAllNotifications() async {
    for (var i = 0; i < unreadNotifications.length; i++) {
      readNotifications.add(unreadNotifications[i]);
    }
    unreadNotifications.clear();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setStringList('readNotifications', readNotifications);
  }

  checkNotifications() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String>? readNotificationsList = prefs.getStringList(
      'readNotifications',
    );
    if (readNotificationsList != null) {
      for (var i = 0; i < readNotificationsList.length; i++) {
        readNotifications.add(readNotificationsList[i]);
      }
    }
    for (var i = 0; i < readNotifications.length; i++) {
      if (unreadNotifications.contains(readNotifications[i])) {
        unreadNotifications.remove(readNotifications[i]);
        log("Removed Read Notification: ${readNotifications[i]}");
      }
    }
  }

  Future<void> balanceHistory() async {
    try {
      final apiToken = await getApiToken();
      var headers = <String, String>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'X-API-SECRET-TOKEN': apiToken.isNotEmpty ? apiToken : API_SECRET_TOKEN,
        'Language': language.value,
      };
      print(BASE_URL + '/api/balance-history');
      final response = await http.post(
        Uri.parse(BASE_URL + '/api/balance-history'),
        headers: headers,
      );
      var data = jsonDecode(response.body);
      if (data["status"] == true && data['history'] != null) {
        balanceHistoryList.assignAll(data['history']);
        print("Balance History: ${data['history']}");
        noTransactions.value = false;
      } else {
        // No transactions found
        balanceHistoryList.clear();
        noTransactions.value = true;
        print("No transactions found");
      }
    } catch (error) {
      balanceHistoryList.clear();
      noTransactions.value = true;
    }
  }

  Future<void> redeemCode(String redeemCode) async {
    try {
      final apiToken = await getApiToken();
      var headers = <String, String>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'X-API-SECRET-TOKEN': apiToken.isNotEmpty ? apiToken : API_SECRET_TOKEN,
        'Language': language.value,
      };
      final response = await http.post(
        Uri.parse(BASE_URL + '/api/redeem-code'),
        headers: headers,
        body: jsonEncode({"redeem_code": redeemCode}),
      );
      var data = jsonDecode(response.body);
      if (data["status"] == true) {
        invalidCodeKey.value = "";
        Get.snackbar(
          MultiLanguage.Translate('Success', defaultText: "Success"),
          data['message'] != null && data['message'].toString().isNotEmpty
              ? (data['message'])
              : MultiLanguage.Translate(
                'Code redeemed successfully',
                defaultText: "Code redeemed successfully",
              ),
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: Duration(seconds: 2),
        );
        await getBalance();
        await balanceHistory();
      } else {
        print("Redeem Error: ${data}");
        invalidCodeKey.value =
            data['message'] != null && data['message'].toString().isNotEmpty
                ? MultiLanguage.Translate(
                  data['message'],
                  defaultText: data['message'],
                )
                : MultiLanguage.Translate(
                  'Invalid Code',
                  defaultText: "Invalid Code",
                );
      }
    } catch (error) {
      Get.snackbar(
        MultiLanguage.Translate('Error', defaultText: "Error"),
        MultiLanguage.Translate(
          'An error occurred while redeeming the code',
          defaultText: "An error occurred while redeeming the code",
        ),
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: Duration(seconds: 2),
      );
    }
  }

  // Observable list to hold DNS providers and their DNS addresses

  Future<void> getDNS() async {
    try {
      final apiToken = await getApiToken();
      var headers = <String, String>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'X-API-SECRET-TOKEN': apiToken.isNotEmpty ? apiToken : API_SECRET_TOKEN,
        'Language': language.value,
      };
      final response = await http.post(
        Uri.parse("https://naeconot.com/api/get-dns"),
        headers: headers,
      );
      print("Response: ${response.body}");
      var data = jsonDecode(response.body);
      if (data["status"] == true && data["dns_list"] is List) {
        // Store the dns_list in the observable list
        dnsList.assignAll(List<Map<String, dynamic>>.from(data["dns_list"]));
        dnsL2.clear();
        dnsL.clear();

        for (var dns in dnsList) {
          if (dns['is_adblock'] == true) {
            dnsL2.add(dns['dns']['first_dns']);
            dnsL2.add(dns['dns']['second_dns']);
          } else {
            dnsL.add(dns['dns']['first_dns']);
            dnsL.add(dns['dns']['second_dns']);
          }
        }

        log("DNS List: $dnsL");
      } else {
        print("Error: ${data['message']}");
        dnsList.clear();
      }
    } catch (error) {
      print("Error: $error");
      dnsList.clear();
    }
  }

  List<Map<String, dynamic>> buildOutbounds(Map<String, dynamic> shadowsocks) {
    List<Map<String, dynamic>> outbounds = [];

    // Collect entry nodes
    Map<String, dynamic> entries = {};
    shadowsocks.forEach((key, value) {
      if (key.startsWith("entry")) {
        entries[key] = value;
      }
    });

    // Sort keys by suffix number (entry_3 > entry_2 > entry), descending
    List<String> sortedKeys =
        entries.keys.toList()..sort((a, b) {
          int getNumber(String key) {
            final match = RegExp(r'entry(?:_(\d+))?').firstMatch(key);
            return match?.group(1) != null ? int.parse(match!.group(1)!) : 0;
          }

          return getNumber(b).compareTo(getNumber(a));
        });

    // Add the exit node
    String? lastTag = sortedKeys.isNotEmpty ? sortedKeys.first : "entry";

    outbounds.add({
      "tag": "exit",
      "protocol": "shadowsocks",
      "settings": {
        "servers": [
          {
            "address": shadowsocks["exit"]["endpoint"].split(":")[0],
            "port": int.parse(shadowsocks["exit"]["endpoint"].split(":")[1]),
            "method": shadowsocks["exit"]["cipher"],
            "password": shadowsocks["exit"]["secret"],
            "level": 8,
            "ota": false,
          },
        ],
      },
      "streamSettings": {
        "sockopt": {"dialerProxy": lastTag},
      },
    });

    // Build entry nodes
    for (int i = 0; i < sortedKeys.length; i++) {
      String tag = sortedKeys[i];
      Map<String, dynamic> node = shadowsocks[tag];

      Map<String, dynamic> entryConfig = {
        "tag": tag,
        "protocol": "shadowsocks",
        "settings": {
          "servers": [
            {
              "address": node["endpoint"].split(":")[0],
              "port": int.parse(node["endpoint"].split(":")[1]),
              "method": node["cipher"],
              "password": node["secret"],
              "level": 8,
              "ota": false,
            },
          ],
        },
      };

      if (i < sortedKeys.length - 1) {
        entryConfig["streamSettings"] = {
          "sockopt": {"dialerProxy": sortedKeys[i + 1]},
        };
      }

      outbounds.add(entryConfig);
    }

    return outbounds;
  }

  List<Map<String, dynamic>> buildOutboundsWebSocket(
    Map<String, dynamic> websocket,
  ) {
    List<Map<String, dynamic>> outbounds = [];

    // Collect entry nodes
    Map<String, dynamic> entries = {};
    websocket.forEach((key, value) {
      if (key.startsWith("entry")) {
        entries[key] = value;
      }
    });

    // Sort keys by suffix number (entry_3 > entry_2 > entry), descending
    List<String> sortedKeys =
        entries.keys.toList()..sort((a, b) {
          int getNumber(String key) {
            final match = RegExp(r'entry(?:_(\d+))?').firstMatch(key);
            return match?.group(1) != null ? int.parse(match!.group(1)!) : 0;
          }

          return getNumber(b).compareTo(getNumber(a));
        });

    // Add the exit node
    String? lastTag = sortedKeys.isNotEmpty ? sortedKeys.first : "entry";
    String serverName = websocket["exit"]["url"].toString().split("//")[1];
    outbounds.add({
      "tag": "exit",
      "protocol": "shadowsocks",
      "settings": {
        "servers": [
          {
            "address": websocket["exit"]["endpoint"].split(":")[0],
            "port": int.parse(websocket["exit"]["endpoint"].split(":")[1]),
            "method": websocket["exit"]["cipher"],
            "password": websocket["exit"]["secret"],
            "level": 8,
            "ota": false,
          },
        ],
      },
      "streamSettings": {
        "sockopt": {"dialerProxy": lastTag},
        "network": "ws",
        "security": "tls",
        "tlsSettings": {"allowInsecure": false, "serverName": serverName},
        "wsSettings": {
          "path": "",
          "headers": {"Host": serverName},
        },
      },
    });

    // Build entry nodes
    for (int i = 0; i < sortedKeys.length; i++) {
      String tag = sortedKeys[i];
      Map<String, dynamic> node = websocket[tag];
      String nodeServerName = node["url"].toString().split("//")[1];

      Map<String, dynamic> entryConfig = {
        "tag": tag,
        "protocol": "shadowsocks",
        "settings": {
          "servers": [
            {
              "address": node["endpoint"].split(":")[0],
              "port": int.parse(node["endpoint"].split(":")[1]),
              "method": node["cipher"],
              "password": node["secret"],
              "level": 8,
              "ota": false,
            },
          ],
        },
      };

      if (i < sortedKeys.length - 1) {
        entryConfig["streamSettings"] = {
          "sockopt": {"dialerProxy": sortedKeys[i + 1]},
          "network": "ws",
          "security": "tls",
          "tlsSettings": {"allowInsecure": false, "serverName": nodeServerName},
          "wsSettings": {
            "path": "",
            "headers": {"Host": nodeServerName},
          },
        };
      }

      outbounds.add(entryConfig);
    }

    outbounds.add({
      "tag": "direct",
      "protocol": "freedom",
      "settings": {"domainStrategy": "UseIP"},
    });
    outbounds.add({
      "tag": "block",
      "protocol": "blackhole",
      "settings": {
        "response": {"type": "http"},
      },
    });

    return outbounds;
  }

  toggleConnection({int session_ids = 0}) async {
    try {
      log("Toggling VPN connection");
      if (vpnStatus.value == "Disconnect" ||
          vpnStatus.value == "Connecting" ||
          isConnecting.value) {
        log("Disconnecting VPN");
        vpnService.disconnect();
        isVpnRunning.value = false;
        isConnecting.value = false;
        removeFromLocalStorage();
        serverprice.value = "";
        gb_estimated_remaining_traffic.value = "";
        vpnStatus.value = "Connect";
      } else {
        var chiper, chipher1 = "";
        var endpoint, endpoint1 = "";
        var secret, secret1 = "";
        var port, port1 = 443;
        var serverName, serverName1 = "";
        Map<String, dynamic> configData = {};
        var session_id = 0;
        vpnStatus.value = "Connecting";
        isConnecting.value = true;
        if (session_ids != 0) {
          session_id = session_ids;
          log("Using provided session ID: $session_id");
        }
        if (selectedVpnType.value == VPNType.shadowsocks) {
          log(
            " Current Country ${servers[0].countries![selectedServerIndex.value].countrySlug!}",
          );
          var data = await getShadowSocksConfig(
            servers[0].countries![selectedServerIndex.value].countrySlug!,
            session_id: session_id,
          );
          if (data != null) {
            chiper = data['exit']['cipher'];
            endpoint = data['exit']['endpoint'].toString().split(":")[0];
            port = int.parse(data['exit']['endpoint'].toString().split(":")[1]);
            secret = data['exit']['secret'];
            session_id = data['session']['id'] ?? 0;
            if (data['entry'] != null) {
              configData = data as Map<String, dynamic>;
            }
          } else {
            isConnecting.value = false;
            vpnStatus.value = "Disconnected";
            log("Error: Shadowsocks data is null");
            vpnService.disconnect();
            return;
          }
        } else if (selectedVpnType.value == VPNType.websocket) {
          var data = await getWebSocket(
            servers[0].countries![selectedServerIndex.value].countrySlug!,
            session_id: session_id,
          );
          if (data != null) {
            chiper = data['exit']['cipher'];
            serverName = data['exit']['url'].toString().split("//")[1];
            log("Server Name: $serverName");
            endpoint = data['exit']['endpoint'].toString().split(":")[0];
            port = int.parse(data['exit']['endpoint'].toString().split(":")[1]);
            secret = data['exit']['secret'];
            session_id = data['session']['id'] ?? 0;

            if (data['entry'] != null) {
              chipher1 = data['entry']['cipher'];
              endpoint1 = data['entry']['endpoint'].toString().split(":")[0];
              port1 = int.parse(
                data['entry']['endpoint'].toString().split(":")[1],
              );
              secret1 = data['entry']['secret'];
            }
          } else {
            isConnecting.value = false;
            vpnStatus.value = "Connect";
            log("Error: WebSocket data is null");
            vpnService.disconnect();
            return;
          }
        } else if (selectedVpnType.value == VPNType.warp) {
          var data = await getWrap(
            servers[0].countries![selectedServerIndex.value].countrySlug!,
            session_id: session_id,
          );
          if (data != null) {
            chiper = data['exit']['cipher'];
            endpoint = data['exit']['endpoint'].toString().split(":")[0];
            port = int.parse(data['exit']['endpoint'].toString().split(":")[1]);
            secret = data['exit']['secret'];
            session_id = data['session']['id'] ?? 0;
            if (data['entry'] != null) {
              configData = data as Map<String, dynamic>;
            }
          } else {
            isConnecting.value = false;
            vpnStatus.value = "Disconnected";
            log("Error: Warp data is null");
            vpnService.disconnect();
            return;
          }
        }

        var outBounds = [];

        if (configData.isNotEmpty) {
          // If configData is not empty, extract entry node details
          outBounds =
              selectedVpnType.value == VPNType.websocket
                  ? buildOutboundsWebSocket(configData)
                  : buildOutbounds(configData);
          log("Outbounds: $outBounds");
        }

        vpnService.connect(
          method: chiper,
          server: endpoint,
          password: secret,
          port: port,
          dns: isAdBlock.value ? dnsL2.cast<String>() : dnsL.cast<String>(),
          isWebSocket: (selectedVpnType.value == VPNType.websocket),
          isMultiHop: configData.isNotEmpty,
          outBounds: outBounds,
          serverName:
              (selectedVpnType.value == VPNType.websocket) ? serverName : null,
        );
        isVpnRunning.value = true;
        await Future.delayed(Duration(seconds: 2));
        log("VPN Status: ${vpnStatus.value}");
        var networkTestResult = await networkTest();
        var isMultiHop =
            configData.isNotEmpty; // Check if configData has entry nodes
        if (networkTestResult || isMultiHop) {
          isConnecting.value = false;
          log("Network Test Passed");
        } else {
          log("Network Test Failed");
          Fluttertoast.showToast(
            msg: MultiLanguage.Translate(
              'Network Connection Failed Retrying to Connect',
              defaultText: "Network Connection Failed Retrying to Connect",
            ),
            backgroundColor: Colors.red,
            textColor: Colors.white,
            toastLength: Toast.LENGTH_LONG,
            gravity: ToastGravity.BOTTOM,
          );
          vpnService.disconnect();
          isVpnRunning.value = false;
          vpnStatus.value = "Disconnected";
          connectNextSession(session_id);
        }
      }
    } catch (e) {
      log("Error toggling connection: $e");
      isConnecting.value = false;
    }
  }

  connectNextSession(session_id) async {
    log("isConnecting: ${isConnecting.value}");
    if (isConnecting.value == false) {
      log("Already connecting, skipping next session connection");
      isConnecting.value = false;
      vpnStatus.value = "Disconnected";
      log("Error: Shadowsocks data is null");
      vpnService.disconnect();
      return;
    }
    var chiper, chipher1 = "";
    var endpoint, endpoint1 = "";
    var secret, secret1 = "";
    var port, port1 = 443;
    var serverName, serverName1 = "";
    Map<String, dynamic> configData = {};
    var session_id1 = 0;
    vpnStatus.value = "Connecting";
    isConnecting.value = true;
    if (selectedVpnType.value == VPNType.shadowsocks) {
      log(
        " Current Country ${servers[0].countries![selectedServerIndex.value].countrySlug!}",
      );
      var data = await getShadowSocksConfig(
        servers[0].countries![selectedServerIndex.value].countrySlug!,
        session_id: session_id,
      );
      if (data != null) {
        chiper = data['exit']['cipher'];
        endpoint = data['exit']['endpoint'].toString().split(":")[0];
        port = int.parse(data['exit']['endpoint'].toString().split(":")[1]);
        secret = data['exit']['secret'];
        session_id1 = session_id;
        if (data['entry'] != null) {
          configData = data as Map<String, dynamic>;
        }
      } else {
        isConnecting.value = false;
        vpnStatus.value = "Disconnected";
        log("Error: Shadowsocks data is null");
        vpnService.disconnect();
        return;
      }
    } else if (selectedVpnType.value == VPNType.websocket) {
      var data = await getWebSocket(
        servers[0].countries![selectedServerIndex.value].countrySlug!,
        session_id: session_id,
      );
      if (data != null) {
        chiper = data['exit']['cipher'];
        serverName = data['exit']['url'].toString().split("//")[1];
        log("Server Name: $serverName");
        endpoint = data['exit']['endpoint'].toString().split(":")[0];
        port = int.parse(data['exit']['endpoint'].toString().split(":")[1]);
        secret = data['exit']['secret'];
        session_id1 = session_id;

        if (data['entry'] != null) {
          chipher1 = data['entry']['cipher'];
          endpoint1 = data['entry']['endpoint'].toString().split(":")[0];
          port1 = int.parse(data['entry']['endpoint'].toString().split(":")[1]);
          secret1 = data['entry']['secret'];
        }
      } else {
        isConnecting.value = false;
        vpnStatus.value = "Connect";
        log("Error: WebSocket data is null");
        vpnService.disconnect();
        return;
      }
    } else if (selectedVpnType.value == VPNType.warp) {
      var data = await getWrap(
        servers[0].countries![selectedServerIndex.value].countrySlug!,
        session_id: session_id,
      );
      if (data != null) {
        chiper = data['exit']['cipher'];
        endpoint = data['exit']['endpoint'].toString().split(":")[0];
        port = int.parse(data['exit']['endpoint'].toString().split(":")[1]);
        secret = data['exit']['secret'];
        session_id1 = session_id;
        if (data['entry'] != null) {
          configData = data as Map<String, dynamic>;
        }
      } else {
        isConnecting.value = false;
        vpnStatus.value = "Disconnected";
        log("Error: Warp data is null");
        vpnService.disconnect();
        return;
      }
    }

    var outBounds = [];

    if (configData.isNotEmpty) {
      // If configData is not empty, extract entry node details
      outBounds =
          selectedVpnType.value == VPNType.websocket
              ? buildOutboundsWebSocket(configData)
              : buildOutbounds(configData);
      log("Outbounds: $outBounds");
    }

    vpnService.connect(
      method: chiper,
      server: endpoint,
      password: secret,
      port: port,
      dns: isAdBlock.value ? dnsL2.cast<String>() : dnsL.cast<String>(),
      isWebSocket: (selectedVpnType.value == VPNType.websocket),
      isMultiHop: configData.isNotEmpty,
      outBounds: outBounds,
      serverName:
          (selectedVpnType.value == VPNType.websocket) ? serverName : null,
    );
    isVpnRunning.value = true;
    await Future.delayed(Duration(seconds: 2));
    log("VPN Status: ${vpnStatus.value}");
    var networkTestResult = await networkTest();
    if (networkTestResult) {
      isConnecting.value = false;
      log("Network Test Passed");
    } else {
      Fluttertoast.showToast(
        msg: MultiLanguage.Translate(
          'Again Network Connection Failed Retrying to Connect',
          defaultText: "Again Network Connection Failed Retrying to Connect",
        ),
        backgroundColor: Colors.red,
        textColor: Colors.white,
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
      );
      vpnService.disconnect();
      isVpnRunning.value = false;
      vpnStatus.value = "Disconnected";
      connectNextSession(session_id1);
    }
  }

  connectNextSession2(session_id) async {
    var chiper, chipher1 = "";
    var endpoint, endpoint1 = "";
    var secret, secret1 = "";
    var port, port1 = 443;
    var serverName, serverName1 = "";
    Map<String, dynamic> configData = {};
    var session_id1 = 0;
    vpnStatus.value = "Connecting";
    isConnecting.value = true;
    if (selectedVpnType.value == VPNType.shadowsocks) {
      log(
        " Current Country ${servers[0].countries![selectedServerIndex.value].countrySlug!}",
      );
      var data = await getShadowSocksConfig(
        servers[0].countries![selectedServerIndex.value].countrySlug!,
      );
      if (data != null) {
        chiper = data['exit']['cipher'];
        endpoint = data['exit']['endpoint'].toString().split(":")[0];
        port = int.parse(data['exit']['endpoint'].toString().split(":")[1]);
        secret = data['exit']['secret'];
        session_id1 = data['session']['id'] ?? 0;
        if (data['entry'] != null) {
          configData = data as Map<String, dynamic>;
        }
      } else {
        isConnecting.value = false;
        vpnStatus.value = "Disconnected";
        log("Error: Shadowsocks data is null");
        vpnService.disconnect();
        return;
      }
    } else if (selectedVpnType.value == VPNType.websocket) {
      var data = await getWebSocket(
        servers[0].countries![selectedServerIndex.value].countrySlug!,
      );
      if (data != null) {
        chiper = data['exit']['cipher'];
        serverName = data['exit']['url'].toString().split("//")[1];
        log("Server Name: $serverName");
        endpoint = data['exit']['endpoint'].toString().split(":")[0];
        port = int.parse(data['exit']['endpoint'].toString().split(":")[1]);
        secret = data['exit']['secret'];
        session_id1 = data['session']['id'] ?? 0;

        if (data['entry'] != null) {
          chipher1 = data['entry']['cipher'];
          endpoint1 = data['entry']['endpoint'].toString().split(":")[0];
          port1 = int.parse(data['entry']['endpoint'].toString().split(":")[1]);
          secret1 = data['entry']['secret'];
        }
      } else {
        isConnecting.value = false;
        vpnStatus.value = "Connect";
        log("Error: WebSocket data is null");
        vpnService.disconnect();
        return;
      }
    } else if (selectedVpnType.value == VPNType.warp) {
      var data = await getWrap(
        servers[0].countries![selectedServerIndex.value].countrySlug!,
      );
      if (data != null) {
        chiper = data['exit']['cipher'];
        endpoint = data['exit']['endpoint'].toString().split(":")[0];
        port = int.parse(data['exit']['endpoint'].toString().split(":")[1]);
        secret = data['exit']['secret'];
        session_id1 = data['session']['id'] ?? 0;
        if (data['entry'] != null) {
          configData = data as Map<String, dynamic>;
        }
      } else {
        isConnecting.value = false;
        vpnStatus.value = "Disconnected";
        log("Error: Warp data is null");
        vpnService.disconnect();
        return;
      }
    }

    var outBounds = [];

    if (configData.isNotEmpty) {
      // If configData is not empty, extract entry node details
      outBounds =
          selectedVpnType.value == VPNType.websocket
              ? buildOutboundsWebSocket(configData)
              : buildOutbounds(configData);
      log("Outbounds: $outBounds");
    }

    vpnService.connect(
      method: chiper,
      server: endpoint,
      password: secret,
      port: port,
      dns: isAdBlock.value ? dnsL2.cast<String>() : dnsL.cast<String>(),
      isWebSocket: (selectedVpnType.value == VPNType.websocket),
      isMultiHop: configData.isNotEmpty,
      outBounds: outBounds,
      serverName:
          (selectedVpnType.value == VPNType.websocket) ? serverName : null,
    );
    isVpnRunning.value = true;
    await Future.delayed(Duration(seconds: 2));
    log("VPN Status: ${vpnStatus.value}");
    var networkTestResult = await networkTest();
    if (networkTestResult) {
      isConnecting.value = false;
      log("Network Test Passed");
    } else {
      isConnecting.value = false;
      Fluttertoast.showToast(
        msg: "3 Times Network Connection Failed",
        backgroundColor: Colors.red,
        textColor: Colors.white,
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
      );
      vpnService.disconnect();
      isVpnRunning.value = false;
      vpnStatus.value = "Disconnected";
    }
  }

  Future<bool> networkTest() async {
    try {
      // Try to fetch a small file from a reliable server
      final response = await http
          .get(Uri.parse('https://www.google.com/generate_204'))
          .timeout(const Duration(seconds: 2));

      // If we get a 204 response, connection is working
      log("Network test status code: ${response.statusCode}");
      return response.statusCode == 204;
    } on SocketException catch (e) {
      log("Network connection failed: $e");
      return false;
    } on TimeoutException catch (e) {
      log("Network connection timeout: $e");
      return false;
    } catch (e) {
      log("Network test error: $e");
      return false;
    }
  }

  getShadowSocksConfig(String country_slug, {int session_id = 0}) async {
    try {
      final apiToken = await getApiToken();
      var headers = <String, String>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'X-API-SECRET-TOKEN': apiToken.isNotEmpty ? apiToken : API_SECRET_TOKEN,
        'Language': language.value,
      };
      log("Session ID: $session_id");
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
      print("Response: ${response.body}");
      log("Response Shadowsocks: $data");
      if (response.statusCode == 200) {
        if (data['status'] == false) {
          Fluttertoast.showToast(
            msg:
                data['message'] != null && data['message'].toString().isNotEmpty
                    ? MultiLanguage.Translate(
                      data['message'],
                      defaultText: data['message'],
                    )
                    : MultiLanguage.Translate(
                      'Failed to get config from server',
                      defaultText: "Failed to get config from server",
                    ),
            backgroundColor: Colors.red,
            textColor: Colors.white,
            toastLength: Toast.LENGTH_LONG,
            gravity: ToastGravity.BOTTOM,
          );
          print("Error: ${data['message']}");
          return null;
        }
        if (data['shadowsocks'] != null &&
            data['shadowsocks']['price'] != null) {
          serverprice.value =
              data['shadowsocks']['price']['gb_price'].toString();

          gb_estimated_remaining_traffic.value =
              data['shadowsocks']['price']['gb_estimated_remaining_traffic']
                  .toString();
          saveToLocalStorage(
            serverprice.value,
            gb_estimated_remaining_traffic.value,
          );

          update();
          return data['shadowsocks'];
        } else {
          Fluttertoast.showToast(
            msg:
                data['message'] != null && data['message'].toString().isNotEmpty
                    ? MultiLanguage.Translate(
                      data['message'],
                      defaultText: data['message'],
                    )
                    : MultiLanguage.Translate(
                      'Failed to get config from server',
                      defaultText: "Failed to get config from server",
                    ),
            backgroundColor: Colors.red,
            textColor: Colors.white,
            toastLength: Toast.LENGTH_LONG,
            gravity: ToastGravity.BOTTOM,
          );
          print("Error: ${data['message']}");
          return null;
        }
      } else {
        print("Error: ${data['message']}");
        Fluttertoast.showToast(
          msg:
              data['message'] != null && data['message'].toString().isNotEmpty
                  ? data['message']
                  : MultiLanguage.Translate(
                    'Server is not responding or is down try again later',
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
      log("Error: $error");
      Fluttertoast.showToast(
        msg: MultiLanguage.Translate(
          'Server is not responding or is down try again later',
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

  getWebSocket(String country_slug, {int session_id = 0}) async {
    try {
      final apiToken = await getApiToken();
      var headers = <String, String>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'X-API-SECRET-TOKEN': apiToken.isNotEmpty ? apiToken : API_SECRET_TOKEN,
        'Language': language.value,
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
      log("Response: $data");
      if (response.statusCode == 200) {
        if (data['websocket'] != null && data['websocket']['price'] != null) {
          serverprice.value = data['websocket']['price']['gb_price'].toString();

          gb_estimated_remaining_traffic.value =
              data['websocket']['price']['gb_estimated_remaining_traffic']
                  .toString();
          print("WebSocket Price: ${serverprice.value}");
          print(
            "Estimated Remaining Traffic: ${gb_estimated_remaining_traffic.value}",
          );
          saveToLocalStorage(
            serverprice.value,
            gb_estimated_remaining_traffic.value,
          );

          update();
        }
        return data['websocket'];
      } else {
        Fluttertoast.showToast(
          msg:
              data['message'] != null && data['message'].toString().isNotEmpty
                  ? data['message']
                  : MultiLanguage.Translate(
                    'Server is not responding or is down try again later',
                    defaultText:
                        "Server is not responding or is down try again later",
                  ),
          backgroundColor: Colors.red,
          textColor: Colors.white,
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.BOTTOM,
        );
        print("Error: ${data['message']}");
        return null;
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: MultiLanguage.Translate(
          'Server is not responding or is down try again later',
          defaultText: "Server is not responding or is down try again later",
        ),
        backgroundColor: Colors.red,
        textColor: Colors.white,
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
      );
      log("Error getting WebSocket: $e");
      return null;
    }
  }

  getWrap(String country_slug, {int session_id = 0}) async {
    try {
      final apiToken = await getApiToken();
      var headers = <String, String>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'X-API-SECRET-TOKEN': apiToken.isNotEmpty ? apiToken : API_SECRET_TOKEN,
        'Language': language.value,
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
      log("Response: ${response.body}");
      var data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        if (data['warp'] != null && data['warp']['price'] != null) {
          serverprice.value = data['warp']['price']['gb_price'].toString();

          gb_estimated_remaining_traffic.value =
              data['warp']['price']['gb_estimated_remaining_traffic']
                  .toString();
          saveToLocalStorage(
            serverprice.value,
            gb_estimated_remaining_traffic.value,
          );

          update();
        }
        return data['warp'];
      } else {
        Fluttertoast.showToast(
          msg:
              data['message'] != null && data['message'].toString().isNotEmpty
                  ? data['message']
                  : MultiLanguage.Translate(
                    'Server is not responding or is down try again later',
                    defaultText:
                        "Server is not responding or is down try again later",
                  ),
          backgroundColor: Colors.red,
          textColor: Colors.white,
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.BOTTOM,
        );
        print("Error: ${data['message']}");
        return null;
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: MultiLanguage.Translate(
          'Server is not responding or is down try again later',
          defaultText: "Server is not responding or is down try again later",
        ),
        backgroundColor: Colors.red,
        textColor: Colors.white,
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
      );
      log("Error getting Wrap: $e");
      return null;
    }
  }
}
