import 'package:flutter/services.dart';

class AppLinkSettings {
  static const MethodChannel _channel = MethodChannel(
    'com.nittoseiko.health/app_links',
  );

  static Future<bool> open() async {
    final result = await _channel.invokeMethod<bool>(
      'openOpenByDefaultSettings',
    );
    return result ?? false;
  }
}