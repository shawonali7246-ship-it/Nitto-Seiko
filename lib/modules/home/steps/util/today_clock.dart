
class TodayClock {
  static String ymd(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static String ymdNow() => ymd(DateTime.now());

  static DateTime startOf(DateTime d) => DateTime(d.year, d.month, d.day);
  static DateTime startOfToday() => startOf(DateTime.now());

  static Duration untilNextMidnight() {
    final now = DateTime.now();
    final next = DateTime(now.year, now.month, now.day).add(const Duration(days: 1));
    return next.difference(now);
  }
}
