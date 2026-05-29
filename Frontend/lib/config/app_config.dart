import 'dart:io';

import 'package:flutter/foundation.dart';

abstract final class AppConfig {
  /// 可通过 `--dart-define=API_BASE_URL=http://192.168.1.100:8000` 覆盖。
  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  static String get apiBaseUrl {
    if (_envBaseUrl.isNotEmpty) {
      return _envBaseUrl;
    }
    if (kIsWeb) {
      return 'http://localhost:8000';
    }
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:8000';
    }
    return 'http://localhost:8000';
  }
}
