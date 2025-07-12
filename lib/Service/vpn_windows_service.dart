import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import 'package:ton/Service/utils.dart';

class MihomoService extends GetxController {
  Process? _mihomoProcess;
  final isRunning = false.obs;
  final currentConfig = Rx<Map<String, dynamic>?>(null);
  final connectionStatus = VPNConnectionStatus.disconnected.obs;
  final configList = <Map<String, dynamic>>[].obs;
  String? _configPath;
  String? _mihomoPath;

  @override
  void onInit() {
    super.onInit();
    _initializePaths();
    loadConfigs();
  }

  Future<void> _initializePaths() async {
    final appDir = await getApplicationDocumentsDirectory();
    _configPath = '${appDir.path}/mihomo_config.json';
    _mihomoPath = '${appDir.path}/mihomo-windows-amd64.exe';
    
    // Copy mihomo executable if it doesn't exist
    await _copyMihomoExecutable();
  }

  Future<void> _copyMihomoExecutable() async {
    if (_mihomoPath == null) return;
    
    final mihomoFile = File(_mihomoPath!);
    if (!await mihomoFile.exists()) {
      try {
        // Copy from assets or project root
        final sourceFile = File('mihomo-windows-amd64.exe');
        if (await sourceFile.exists()) {
          await sourceFile.copy(_mihomoPath!);
          // Make executable
          await Process.run('chmod', ['+x', _mihomoPath!]);
        }
      } catch (e) {
        log('Error copying mihomo executable: $e');
      }
    }
  }

  void handleMihomoStatus(String status) {
    log('Mihomo status: $status');
    if (status.contains('started')) {
      connectionStatus.value = VPNConnectionStatus.connected;
      isRunning.value = true;
    } else if (status.contains('stopped') || status.contains('disconnected')) {
      connectionStatus.value = VPNConnectionStatus.disconnected;
      isRunning.value = false;
    } else if (status.contains('starting') || status.contains('connecting')) {
      connectionStatus.value = VPNConnectionStatus.connecting;
    } else if (status.contains('error')) {
      connectionStatus.value = VPNConnectionStatus.error;
      isRunning.value = false;
    }
  }

  Future<void> loadConfigs() async {
    final prefs = await SharedPreferences.getInstance();
    final configsString = prefs.getString('mihomoConfigs');
    if (configsString != null) {
      final List<dynamic> configs = jsonDecode(configsString);
      configList.assignAll(configs.cast<Map<String, dynamic>>());
    }
  }

  Future<void> saveConfigs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('mihomoConfigs', jsonEncode(configList));
  }

  Future<void> addConfig(Map<String, dynamic> config) async {
    configList.add(config);
    await saveConfigs();
  }

  Future<void> setCurrentConfig(Map<String, dynamic> config) async {
    currentConfig.value = config;
    await addConfig(config);
  }

  String generateMihomoConfig({
    required String server,
    required int port,
    required String password,
    required String method,
    bool enableAdBlock = false,
    List<String> dns = const ['1.1.1.1', '8.8.8.8'],
  }) {
    final config = {
      "port": 7890,
      "socks-port": 7891,
      "allow-lan": true,
      "mode": "rule",
      "log-level": "info",
      "external-controller": "127.0.0.1:9090",
      "tun": {
        "enable": true,
        "stack": "system",
        "auto-route": true,
        "auto-detect-interface": true
      },
      "dns": {
        "enable": true,
        "nameserver": dns,
        "enhanced-mode": "fake-ip",
        "fake-ip-range": "198.18.0.1/16",
      },
      "proxies": [
        {
          "name": "ss-direct",
          "type": "ss",
          "server": server,
          "port": port,
          "cipher": method,
          "password": password,
        }
      ],
      "proxy-groups": [
        {
          "name": "Auto",
          "type": "select",
          "proxies": ["ss-direct"]
        }
      ],
      "rules": [
        if (enableAdBlock) ...[
          "DOMAIN-SUFFIX,adsystem.com,REJECT",
          "DOMAIN-SUFFIX,adtech.com,REJECT",
          "DOMAIN-SUFFIX,doubleclick.net,REJECT",
          "DOMAIN-SUFFIX,googlesyndication.com,REJECT",
          "DOMAIN-SUFFIX,moatads.com,REJECT",
          "DOMAIN-SUFFIX,outbrain.com,REJECT",
          "DOMAIN-SUFFIX,scorecardresearch.com,REJECT",
          "DOMAIN-SUFFIX,taboola.com,REJECT",
          "DOMAIN-SUFFIX,adnxs.com,REJECT",
          "DOMAIN-SUFFIX,amazon-adsystem.com,REJECT",
          "DOMAIN-SUFFIX,facebook.com,REJECT",
          "DOMAIN-SUFFIX,fbcdn.net,REJECT",
          "DOMAIN-SUFFIX,instagram.com,REJECT",
          "DOMAIN-SUFFIX,twitter.com,REJECT",
          "DOMAIN-SUFFIX,t.co,REJECT",
          "DOMAIN-SUFFIX,linkedin.com,REJECT",
          "DOMAIN-SUFFIX,googleadservices.com,REJECT",
          "DOMAIN-SUFFIX,googletagmanager.com,REJECT",
          "DOMAIN-SUFFIX,google-analytics.com,REJECT",
          "DOMAIN-SUFFIX,googletagservices.com,REJECT",
        ],
        "MATCH,Auto"
      ]
    };

    return jsonEncode(config);
  }

  Future<void> connectMihomo({
    required String server,
    required int port,
    required String password,
    required String method,
    bool enableAdBlock = false,
    List<String> dns = const ['1.1.1.1', '8.8.8.8'],
  }) async {
    if (_mihomoPath == null || _configPath == null) {
      throw Exception('Mihomo paths not initialized');
    }

    connectionStatus.value = VPNConnectionStatus.connecting;
    
    try {
      // Generate configuration
      final config = generateMihomoConfig(
        server: server,
        port: port,
        password: password,
        method: method,
        enableAdBlock: enableAdBlock,
        dns: dns,
      );

      // Save configuration to file
      final configFile = File(_configPath!);
      await configFile.writeAsString(config);
      
      // Kill existing process if running
      await disconnectMihomo();

      // Start mihomo process
      _mihomoProcess = await Process.start(
        _mihomoPath!,
        ['-c', _configPath!],
        mode: ProcessStartMode.detached,
      );

      // Listen to process output
      _mihomoProcess!.stdout.transform(utf8.decoder).listen((data) {
        handleMihomoStatus(data);
      });

      _mihomoProcess!.stderr.transform(utf8.decoder).listen((data) {
        log('Mihomo error: $data');
        if (data.contains('error')) {
          connectionStatus.value = VPNConnectionStatus.error;
        }
      });

      // Wait a bit for process to start
      await Future.delayed(Duration(seconds: 2));
      
      if (_mihomoProcess!.exitCode == null) {
        isRunning.value = true;
        currentConfig.value = jsonDecode(config);
      } else {
        throw Exception('Failed to start mihomo process');
      }

    } catch (e) {
      connectionStatus.value = VPNConnectionStatus.error;
      isRunning.value = false;
      log('Error connecting to mihomo: $e');
      rethrow;
    }
  }

  Future<void> disconnectMihomo() async {
    try {
      if (_mihomoProcess != null) {
        _mihomoProcess!.kill();
        await _mihomoProcess!.exitCode;
        _mihomoProcess = null;
      }
      
      isRunning.value = false;
      connectionStatus.value = VPNConnectionStatus.disconnected;
      currentConfig.value = null;
    } catch (e) {
      log('Error disconnecting mihomo: $e');
      connectionStatus.value = VPNConnectionStatus.error;
      rethrow;
    }
  }

  Future<void> updateConfig({
    required String server,
    required int port,
    required String password,
    required String method,
    bool enableAdBlock = false,
    List<String> dns = const ['1.1.1.1', '8.8.8.8'],
  }) async {
    if (isRunning.value) {
      await disconnectMihomo();
    }
    
    await connectMihomo(
      server: server,
      port: port,
      password: password,
      method: method,
      enableAdBlock: enableAdBlock,
      dns: dns,
    );
  }

  @override
  void onClose() {
    disconnectMihomo();
    super.onClose();
  }
}

