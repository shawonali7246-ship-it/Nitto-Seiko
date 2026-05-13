// lib/modules/home/steps/platform/exact_alarm_channel.dart
import 'dart:io' show Platform;
import 'package:flutter/services.dart';

class ExactAlarmChannel {
  static const _ch = MethodChannel('com.nittoseiko.health/alarms');

  static Future<void> requestExactAlarm() async {
    if (!Platform.isAndroid) return;
    try { await _ch.invokeMethod('requestExactAlarm'); } catch (_) {}
  }
}
