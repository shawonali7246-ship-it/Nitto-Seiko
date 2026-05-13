import 'dart:io' show Platform;
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BatteryOptChannel {
  static const _ch = MethodChannel('com.nittoseiko.health/power');
  static const _kAskedKey = 'asked_ignore_battery_optimizations';

  /// Ask the system to ignore battery optimizations (Android M+). Only once.
  static Future<void> requestIgnoreOptimizationsOnce() async {
    if (!Platform.isAndroid) return;
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_kAskedKey) == true) return;

    try {
      await _ch.invokeMethod('requestIgnore');
      await prefs.setBool(_kAskedKey, true);
    } catch (_) {
      // ignore — some OEMs may block the intent; we just skip
    }
  }
}
