import 'package:shared_preferences/shared_preferences.dart';

class SessionLocalData {
  static const String firebaseTokenKey = 'firebase_token';
  static const String lastSeenUidKey = 'lastSeenUid';
  static const String accountDeletionInProgressKey =
      'accountDeletionInProgress';

  static String _userKey(String uid, String base) =>
      (uid.isEmpty ? 'anon::$base' : 'uid::$uid::$base');

  static String _ymdNow() {
    final d = DateTime.now();
    return '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
  }

  static Future<void> _clearScopedStepPrefsForUid(
    SharedPreferences prefs,
    String uid,
  ) async {
    final today = _ymdNow();
    final todayStepsKey = _userKey(uid, 'todaySteps_$today');
    final lastUploadedYmdKey = _userKey(uid, 'lastUploadedYmd');
    final lastUploadedStepsKey = _userKey(uid, 'lastUploadedSteps');
    final lastUploadTsKey = _userKey(uid, 'lastUploadTimestamp');

    await prefs.setInt(todayStepsKey, 0);
    await prefs.setString(lastUploadedYmdKey, today);
    await prefs.setInt(lastUploadedStepsKey, 0);
    await prefs.setInt(lastUploadTsKey, 0);
  }

  static Future<void> clearLocalSessionData(String uid) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(firebaseTokenKey);
    await prefs.remove(accountDeletionInProgressKey);

    await _clearScopedStepPrefsForUid(prefs, uid);
    await _clearScopedStepPrefsForUid(prefs, '');
    await prefs.setString(lastSeenUidKey, '');
  }

  static Future<void> setAccountDeletionInProgress(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value) {
      await prefs.setBool(accountDeletionInProgressKey, true);
    } else {
      await prefs.remove(accountDeletionInProgressKey);
    }
  }

  static Future<bool> isAccountDeletionInProgress() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(accountDeletionInProgressKey) ?? false;
  }
}
