import 'dart:async';
import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../steps/platform/steps_service_channel.dart';
import '../../../../core/values/app_color.dart';

/// Single-date activity browser (local DB only).
/// - Samples roughly every 30s (including zero-deltas)
/// - Navigate within a 7-day window: today back to today-6
/// - Row format:  [icon]  HH:mm  ─────────────  +N
class ActivityHistoryPage extends StatefulWidget {
  const ActivityHistoryPage({super.key});

  @override
  State<ActivityHistoryPage> createState() => _ActivityHistoryPageState();
}

class _ActivityHistoryPageState extends State<ActivityHistoryPage> {
  final _dfYmd = DateFormat('yyyy-MM-dd');
  final _dfLabel = DateFormat('EEE, d MMM');
  final _dfTime = DateFormat('HH:mm');

  DateTime _day = DateTime.now();
  bool _loading = true;
  List<Map<String, dynamic>> _rows = const [];
  Timer? _ticker;

  DateTime get _today => DateTime.now();
  DateTime get _earliest =>
      DateTime(_today.year, _today.month, _today.day).subtract(const Duration(days: 6));

  String get _ymd => _dfYmd.format(_day);

  @override
  void initState() {
    super.initState();
    _load();
    _ticker = Timer.periodic(const Duration(seconds: 20), (_) {
      if (_isSameDate(_day, _today)) _load();
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  bool _isSameDate(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool get _canPrev {
    final prev = _day.subtract(const Duration(days: 1));
    final p = DateTime(prev.year, prev.month, prev.day);
    final e = DateTime(_earliest.year, _earliest.month, _earliest.day);
    return !p.isBefore(e);
  }

  bool get _canNext {
    final next = _day.add(const Duration(days: 1));
    final n = DateTime(next.year, next.month, next.day);
    final t = DateTime(_today.year, _today.month, _today.day);
    return !n.isAfter(t);
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      // >>> ensure DB has the latest pending delta before we read
      await StepsServiceChannel.flush();
      final r = await StepsServiceChannel.getDayLog(_ymd);
      setState(() => _rows = r);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final titleDate = _dfLabel.format(_day);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My activity'),
      ),
      body: Column(
        children: [
          // Date selector (only 7-day window)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              border: Border(bottom: BorderSide(color: AppColors.colorShadow)),
            ),
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Previous day',
                  icon: const Icon(Icons.chevron_left),
                  onPressed: _canPrev
                      ? () async {
                    setState(() => _day = _day.subtract(const Duration(days: 1)));
                    await _load();
                  }
                      : null,
                ),
                Expanded(
                  child: Center(
                    child: Text(
                      titleDate,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Next day',
                  icon: const Icon(Icons.chevron_right),
                  onPressed: _canNext
                      ? () async {
                    setState(() => _day = _day.add(const Duration(days: 1)));
                    await _load();
                  }
                      : null,
                ),
              ],
            ),
          ),

          // Timeline rows
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _rows.isEmpty
                ? const Center(child: Text('No local samples for this day.'))
                : ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              itemCount: _rows.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final e = _rows[i];
                final ts = DateTime.fromMillisecondsSinceEpoch(
                    (e['ts'] as num).toInt());
                final delta = (e['delta'] as num).toInt();

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      const Icon(Icons.directions_walk, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        _dfTime.format(ts),
                        style: const TextStyle(
                          fontFeatures: [FontFeature.tabularFigures()],
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          margin: const EdgeInsets.only(right: 12),
                          height: 1,
                          color: AppColors.colorShadow,
                        ),
                      ),
                      Text(
                        delta >= 0 ? '+$delta' : '$delta',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}