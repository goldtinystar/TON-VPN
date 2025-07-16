import 'package:get/get.dart';

enum VPNConnectionStatus {
  disconnected,
  connecting,
  connected,
  disconnecting,
  error,
}

RxString API_SECRET_TOKEN = ''.obs;
String BASE_URL = 'https://naeconot.com';
