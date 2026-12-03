import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class AppInfoHelper {
  static const MethodChannel _channel = MethodChannel('com.expressErp.appInfo');

  static Future<String?> getAppInfo() async {
    if (kIsWeb) {
      return const String.fromEnvironment('APP_VERSION', defaultValue: '1.2.95+157');
    }
    try {
      final result = await _channel.invokeMethod<String>('getAppInfo');
      return result;
    } catch (e) {
      log("Error fetching app info: $e");
      return null;
    }
  }
}
