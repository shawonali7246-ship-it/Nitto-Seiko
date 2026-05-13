import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/controller/auth_controller.dart';
import '../../../l10n/app_localizations.dart';
import '../../signin/view/signin_view.dart';

class SignOutButtonWidget extends StatelessWidget {
  const SignOutButtonWidget({super.key});

  // Keep these in sync with StepsView's keys and key pattern.
  static const _kLastSeenUid = 'lastSeenUid';
  static const _kAccountDeletionInProgress = 'accountDeletionInProgress';

  static String _userKey(String uid, String base) =>
      (uid.isEmpty ? 'anon::$base' : 'uid::$uid::$base');

  static String _ymdNow() {
    final d = DateTime.now();
    return '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
  }

  Future<void> _clearScopedStepPrefsForUid(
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

  Future<void> _clearLocalSessionData(String uid) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('firebase_token');
    await prefs.remove(_kAccountDeletionInProgress);

    await _clearScopedStepPrefsForUid(prefs, uid);
    await _clearScopedStepPrefsForUid(prefs, '');
    await prefs.setString(_kLastSeenUid, '');
  }

  Future<void> _setAccountDeletionInProgress(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value) {
      await prefs.setBool(_kAccountDeletionInProgress, true);
    } else {
      await prefs.remove(_kAccountDeletionInProgress);
    }
  }

  Future<bool> _showDeleteConfirmation(BuildContext context) async {
    final l10n = context.l10n;
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.t('areYouSure')),
          content: Text(l10n.t('deleteAccountWarning')),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.t('cancel')),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: Text(l10n.t('deleteNow')),
            ),
          ],
        );
      },
    );

    return result == true;
  }

  Future<String?> _promptForDeletePassword(BuildContext context) {
    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _ConfirmDeletePasswordDialog(l10n: context.l10n),
    );
  }

  String _friendlyDeleteError(FirebaseAuthException e, AppLocalizations l10n) {
    switch (e.code) {
      case 'wrong-password':
      case 'invalid-credential':
        return l10n.t('deleteAccountWrongPassword');
      case 'requires-recent-login':
        return l10n.t('deleteAccountRecentLoginRequired');
      case 'network-request-failed':
        return l10n.t('networkError');
      case 'too-many-requests':
        return l10n.t('tooManyAttempts');
      case 'unsupported-provider':
      case 'missing-email':
        return l10n.t('deleteAccountUnsupportedProvider');
      default:
        return e.message ??
            l10n.t('deleteAccountFailed', params: {'error': e.toString()});
    }
  }

  Future<void> _deleteAccount(BuildContext context) async {
    final l10n = context.l10n;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final confirmed = await _showDeleteConfirmation(context);
    if (!confirmed) return;
    if (!context.mounted) return;

    final password = await _promptForDeletePassword(context);
    if (password == null || password.isEmpty) return;
    if (!context.mounted) return;

    final uid = user.uid;
    final rootNavigator = Navigator.of(context, rootNavigator: true);

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        content: Row(
          children: [
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
            const SizedBox(width: 16),
            Expanded(child: Text(l10n.t('deletingAccount'))),
          ],
        ),
      ),
    );

    try {
      await AuthController().reauthenticateWithPassword(password: password);
      await _setAccountDeletionInProgress(true);
      await AuthController().deleteCurrentUserAndData();
      await _clearLocalSessionData(uid);

      if (rootNavigator.mounted && rootNavigator.canPop()) {
        rootNavigator.pop();
      }
      if (!context.mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const SignInView()),
            (route) => false,
      );
    } on FirebaseAuthException catch (e) {
      await _setAccountDeletionInProgress(false);
      if (rootNavigator.mounted && rootNavigator.canPop()) {
        rootNavigator.pop();
      }
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_friendlyDeleteError(e, l10n))));
    } catch (e) {
      await _setAccountDeletionInProgress(false);
      if (rootNavigator.mounted && rootNavigator.canPop()) {
        rootNavigator.pop();
      }
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n.t('deleteAccountFailed', params: {'error': e.toString()}),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0),
      child: Column(
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 16,
            runSpacing: 8,
            children: [
              TextButton.icon(
                onPressed: () async {
                  final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
                  try {
                    await AuthController().signOut();
                  } catch (_) {}
                  await _clearLocalSessionData(uid);
                  if (!context.mounted) return;
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => const SignInView()),
                  );
                },
                icon: const Icon(Icons.logout, color: Colors.red),
                label: Text(
                  context.l10n.t('signOut'),
                  style: const TextStyle(color: Colors.red),
                ),
              ),
              const SizedBox(width: 16),
              TextButton.icon(
                onPressed: () => _deleteAccount(context),
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                label: Text(
                  context.l10n.t('deleteAccount'),
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FutureBuilder<PackageInfo>(
            future: PackageInfo.fromPlatform(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SizedBox(
                  height: 40,
                  child: Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                );
              }
              if (!snapshot.hasData) {
                return Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    context.l10n.t('versionUnknown'),
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                );
              }
              final info = snapshot.data!;
              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${context.l10n.t('version')} ${info.version}',
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                    Text(
                      '${context.l10n.t('build')} ${info.buildNumber}',
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ConfirmDeletePasswordDialog extends StatefulWidget {
  const _ConfirmDeletePasswordDialog({required this.l10n});

  final AppLocalizations l10n;

  @override
  State<_ConfirmDeletePasswordDialog> createState() =>
      _ConfirmDeletePasswordDialogState();
}

class _ConfirmDeletePasswordDialogState
    extends State<_ConfirmDeletePasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;
    return AlertDialog(
      title: Text(l10n.t('confirmPasswordTitle')),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.t('enterPasswordToDeleteAccount')),
            const SizedBox(height: 12),
            TextFormField(
              controller: _passwordController,
              autofocus: true,
              obscureText: _obscure,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              validator: (value) => (value == null || value.isEmpty)
                  ? l10n.t('passwordRequired')
                  : null,
              decoration: InputDecoration(
                labelText: l10n.t('currentPassword'),
                hintText: l10n.t('currentPassword'),
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  onPressed: () => setState(() => _obscure = !_obscure),
                  icon: Icon(
                    _obscure ? Icons.visibility_off : Icons.visibility,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.t('cancel')),
        ),
        ElevatedButton(
          onPressed: _submit,
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          child: Text(l10n.t('deleteNow')),
        ),
      ],
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(_passwordController.text);
  }
}