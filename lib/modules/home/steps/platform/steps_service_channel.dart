import 'dart:io' show Platform;
import 'package:flutter/services.dart';

class StepsServiceChannel {
  static const _ch = MethodChannel('com.nittoseiko.health/steps_service');

  static Future<void> start() async {
    if (!Platform.isAndroid) return;
    await _ch.invokeMethod('start');
  }

  static Future<void> stop() async {
    if (!Platform.isAndroid) return;
    await _ch.invokeMethod('stop');
  }

  static Future<void> setThresholds({int minSteps = 30, int minMinutes = 1}) async {
    if (!Platform.isAndroid) return;
    await _ch.invokeMethod('setThresholds', {
      'minSteps': minSteps,
      'minMinutes': minMinutes,
    });
  }

  static Future<void> setGoal(int goal) async {
    if (!Platform.isAndroid) return;
    await _ch.invokeMethod('setGoal', {'goal': goal});
  }

  static Future<void> setForceReadOnly(bool value) async {
    if (!Platform.isAndroid) return;
    await _ch.invokeMethod('setForceReadOnly', {'value': value});
  }

  /// NEW: force-write the current pending sample to local DB
  static Future<void> flush() async {
    if (!Platform.isAndroid) return;
    await _ch.invokeMethod('flush');
  }

  static Future<int> getToday() async {
    if (!Platform.isAndroid) return 0;
    final v = await _ch.invokeMethod<int>('getToday');
    return v ?? 0;
  }

  static Future<int> getDayTotal({String? ymd}) async {
    if (!Platform.isAndroid) return 0;
    final v = await _ch.invokeMethod<int>('getDayTotal', {'ymd': ymd});
    return v ?? 0;
  }

  static Future<List<Map<String, dynamic>>> getDayLog(String ymd) async {
    if (!Platform.isAndroid) return const [];
    final res = await _ch.invokeMethod<List<dynamic>>('getDayLog', {'ymd': ymd});
    if (res == null) return const [];
    return res
        .cast<Map>()
        .map((e) => e.map((k, v) => MapEntry(k.toString(), v)))
        .toList()
        .cast<Map<String, dynamic>>();
  }

  static Future<Map<String, int>> getRecentDays({int days = 2}) async {
    if (!Platform.isAndroid) return const {};
    final res =
    await _ch.invokeMethod<Map<dynamic, dynamic>>('getRecentDays', {'days': days});
    if (res == null) return const {};
    return res.map((k, v) => MapEntry(k.toString(), (v as num).toInt()));
  }
}
