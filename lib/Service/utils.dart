import 'package:get/get.dart';

enum VPNConnectionStatus {
  disconnected,
  connecting,
  connected,
  disconnecting,
  error,
}


abstract class VPNService {
  Future<void> connect(dynamic config);
  Future<void> disconnect();
}

RxString API_SECRET_TOKEN = ''.obs;
String BASE_URL = 'https://naeconot.com';
