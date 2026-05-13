// lib/modules/home/steps/data/health_repository.dart
import 'dart:async';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';

import '../platform/steps_service_channel.dart';

// iOS HealthKit
import 'package:health/health.dart';

class HealthRepository {
  StreamController<int>? _controller;
  Timer? _timer;
  bool _configured = false;

  // health ^13.x exposes `Health`
  final Health _health = Health();

  Future<void> _ensureConfigured() async {
    if (_configured) return;
    _configured = true;
  }

  /// Android uses native service; iOS uses HealthKit.
  Future<bool> isHealthConnectAvailable() async {
    await _ensureConfigured();
    return true;
  }

  /// Android: no-op (handled in ViewModel)
  /// iOS: request READ access for steps
  Future<bool> requestPermissions() async {
    await _ensureConfigured();
    if (Platform.isIOS) {
      final types = <HealthDataType>[HealthDataType.STEPS];
      final perms = <HealthDataAccess>[HealthDataAccess.READ];
      try {
        final ok = await _health.requestAuthorization(types, permissions: perms);
        return ok;
      } catch (e) {
        debugPrint('HealthKit requestAuthorization error: $e');
        return false;
      }
    }
    return true;
  }

  /// Convert a HealthDataPoint's value to an int if numeric.
  int _valueToSteps(HealthDataPoint p) {
    final v = p.value;
    if (v is NumericHealthValue) {
      // numericValue is a double — convert safely to int
      final d = v.numericValue;
      if (d.isFinite) {
        final asInt = d.toInt();
        return asInt >= 0 ? asInt : 0;
      }
      return 0;
    }
    // Non-numeric HealthValue (shouldn't happen for STEPS)
    return 0;
  }

  /// iOS: sum steps in [start, end)
  Future<int> _sumStepsIOS(DateTime start, DateTime end) async {
    try {
      // Ensure permission
      final has = await _health.hasPermissions(
        [HealthDataType.STEPS],
        permissions: [HealthDataAccess.READ],
      );
      if (has != true) {
        final ok = await requestPermissions();
        if (!ok) return 0;
      }

      // Prefer the total API if available
      try {
        final totalAny = await _health.getTotalStepsInInterval(start, end);
        if (totalAny != null) {
          if (totalAny is int) return totalAny >= 0 ? totalAny : 0;
          if (totalAny is num) {
            final ti = totalAny.toInt();
            return ti >= 0 ? ti : 0;
          }
        }
      } catch (_) {
        // Fall back to summing points below.
      }

      // Fallback: fetch points and sum NumericHealthValue.numericValue
      final points = await _health.getHealthDataFromTypes(
        startTime: start,
        endTime: end,
        types: const [HealthDataType.STEPS],
      );

      int sum = 0;
      for (final p in points) {
        sum += _valueToSteps(p);
      }
      return sum >= 0 ? sum : 0;
    } catch (e) {
      debugPrint('_sumStepsIOS error: $e');
      return 0;
    }
  }

  /// Steps total for "today" (midnight -> now).
  Future<int> fetchStepsToday() async {
    await _ensureConfigured();
    try {
      if (Platform.isAndroid) {
        // Android: our native mirror from the foreground service
        return await StepsServiceChannel.getToday();
      } else {
        final now = DateTime.now();
        final start = DateTime(now.year, now.month, now.day);
        return await _sumStepsIOS(start, now);
      }
    } catch (e) {
      debugPrint('fetchStepsToday error: $e');
      return 0;
    }
  }

  /// Steps total for a specific day (midnight..next midnight).
  Future<int> fetchStepsForDay(DateTime day) async {
    await _ensureConfigured();
    if (Platform.isAndroid) {
      final ymd =
          '${day.year.toString().padLeft(4, '0')}-'
          '${day.month.toString().padLeft(2, '0')}-'
          '${day.day.toString().padLeft(2, '0')}';
      return StepsServiceChannel.getDayTotal(ymd: ymd);
    } else {
      final start = DateTime(day.year, day.month, day.day);
      final end = start.add(const Duration(days: 1));
      return _sumStepsIOS(start, end);
    }
  }

  /// Lightweight polling so UI feels live on both platforms.
  Stream<int> watchLiveSteps() {
    _controller ??= StreamController<int>.broadcast(
      onListen: _start,
      onCancel: _stop,
    );
    return _controller!.stream;
  }

  void _start() {
    fetchStepsToday().then((v) => _controller?.add(v));
    _timer = Timer.periodic(const Duration(seconds: 30), (_) async {
      final v = await fetchStepsToday();
      _controller?.add(v);
    });
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
  }

  void dispose() {
    _stop();
    _controller?.close();
  }
}
