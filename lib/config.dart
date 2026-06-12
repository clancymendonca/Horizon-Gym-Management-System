import "dart:io" show Platform;

import "package:flutter/foundation.dart" show kIsWeb;

class AppConfig {
  // Point this at the running Dart shelf server.
  static const String _definedBaseUrl = String.fromEnvironment("API_BASE_URL");

  /// API base URL. Override with --dart-define=API_BASE_URL=...; otherwise
  /// defaults to localhost, or 10.0.2.2 on Android (the emulator's alias for
  /// the host machine's loopback interface).
  static String get baseUrl {
    if (_definedBaseUrl.isNotEmpty) return _definedBaseUrl;
    if (!kIsWeb && Platform.isAndroid) return "http://10.0.2.2:8080";
    return "http://localhost:8080";
  }
}
