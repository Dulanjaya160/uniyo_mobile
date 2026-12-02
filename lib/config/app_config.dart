// lib/config/app_config.dart
//
// ⚠️  BEFORE RUNNING ON A REAL DEVICE:
//   1. Run `ipconfig` and find your machine's IPv4 address (e.g. 192.168.1.42)
//   2. Change baseUrl below to http://<your-ip>:5000/api
//   3. Make sure your backend is running and reachable from the phone
//
// Emulator default : http://10.0.2.2:5000/api
// Real device      : http://192.168.x.x:5000/api

class AppConfig {
  AppConfig._();

  // Production live backend hosted on Render:
  static const String baseUrl = 'https://uniyo-api.onrender.com/api';

  // Local fallback if running offline:
  static const String localEmulatorUrl = 'http://10.0.2.2:5000/api';
  static const String localDeviceUrl = 'http://192.168.1.100:5000/api';

  // LLM generation can take 15–30 s — keep timeouts generous.
  static const Duration connectTimeout = Duration(seconds: 25);
  static const Duration receiveTimeout = Duration(seconds: 90);
}