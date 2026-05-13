// lib/modules/home/steps/platform/bg_writer_channel.dart
import 'dart:io' show Platform;
import 'package:flutter/services.dart';

class BgWriterChannel {
  static const _channel = MethodChannel('com.nittoseiko.health/steps');

  /// Start/stop the Android background writer based on permissions and mode.
  /// - If [forceReadOnly] is true, we tell the service to stay RO and stop it.
  /// - If [granted] is false, we stop it as well.
  static Future<void> startIfAndroidAndGranted(
      bool granted, {
        bool forceReadOnly = false,
      }) async {
    if (!Platform.isAndroid) return;
    try {
      // Inform service of forced RO (no-op on iOS / if method not available)
      await _channel.invokeMethod('setForceReadOnly', forceReadOnly);
    } catch (_) {
      // Older native without setForceReadOnly? Ignore gracefully.
    }

    if (forceReadOnly || !granted) {
      await stopIfAndroid();
      return;
    }

    try {
      await _channel.invokeMethod('start');
    } catch (_) {/* ignore */}
  }

  static Future<void> stopIfAndroid() async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod('stop');
    } catch (_) {/* ignore */}
  }

  static Future<void> flush() async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod('flush');
    } catch (_) {/* ignore */}
  }

  static Future<void> resetBucket() async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod('reset');
    } catch (_) {/* ignore */}
  }

  /// Explicitly toggle the force-read-only flag without starting/stopping.
  static Future<void> setForceReadOnly(bool value) async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod('setForceReadOnly', value);
    } catch (_) {/* ignore */}
  }

  static Future<Map<String, String>> status() async {
    if (!Platform.isAndroid) return <String, String>{};
    try {
      final m = await _channel.invokeMethod<dynamic>('status');
      if (m is Map) {
        return m.map((k, v) => MapEntry(k.toString(), v?.toString() ?? ''));
      }
    } catch (_) {/* ignore */}
    return <String, String>{};
  }
}
