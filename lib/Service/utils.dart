

enum VPNConnectionStatus {
  disconnected,
  connecting,
  connected,
  disconnecting,
  error,
}

enum VPNType {
  shadowsocks,
  warp,
  websocket,
}

String API_SECRET_TOKEN= '';
String BASE_URL = 'https://naeconot.com';