// ignore_for_file: use_build_context_synchronously

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../../core/controller/auth_controller.dart';
import '../../../core/platform/app_link_settings.dart';
import '../widgets/signin_button_widget.dart';
import '../../../l10n/app_localizations.dart';

class ForgetPasswordView extends StatefulWidget {
  const ForgetPasswordView({super.key});

  @override
  State<ForgetPasswordView> createState() => _ForgetPasswordViewState();
}

class _ForgetPasswordViewState extends State<ForgetPasswordView> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  bool _sending = false;

  String _resetLinkSentIfRegistered(AppLocalizations l10n) {
    if (l10n.locale.languageCode == 'ja') {
      return '\u3053\u306e\u30e1\u30fc\u30eb\u30a2\u30c9\u30ec\u30b9\u304c\u767b\u9332\u3055\u308c\u3066\u3044\u308b\u5834\u5408\u306f\u3001\u518d\u8a2d\u5b9a\u30ea\u30f3\u30af\u304c\u9001\u4fe1\u3055\u308c\u307e\u3059\u3002';
    }
    return 'If this email is registered, you will receive a reset link.';
  }

  String _couldNotSendResetEmail(AppLocalizations l10n) {
    if (l10n.locale.languageCode == 'ja') {
      return '\u518d\u8a2d\u5b9a\u30e1\u30fc\u30eb\u3092\u9001\u4fe1\u3067\u304d\u307e\u305b\u3093\u3067\u3057\u305f\u3002';
    }
    return 'Could not send reset email.';
  }

  String _friendlyResetError(FirebaseAuthException e, AppLocalizations l10n) {
    switch (e.code) {
      case 'invalid-email':
        return l10n.t('validEmail');
      case 'user-not-found':
        return _resetLinkSentIfRegistered(l10n);
      case 'missing-email':
        return l10n.t('emailRequired');
      case 'too-many-requests':
        return l10n.t('tooManyAttempts');
      default:
        return e.message ?? _couldNotSendResetEmail(l10n);
    }
  }

  Future<void> _openLinkSettings() async {
    final l10n = context.l10n;
    try {
      final opened = await AppLinkSettings.open();
      if (!mounted || opened) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.t('couldNotOpenLinkSettings'))),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('${l10n.t('errorPrefix')}$e')));
    }
  }

  Future<void> _showResetSentDialog() async {
    final l10n = context.l10n;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.t('passwordResetLinkSentTitle')),
        content: Text(l10n.t('passwordResetLinkSentHelp')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.t('ok')),
          ),
          if (defaultTargetPlatform == TargetPlatform.android)
            ElevatedButton(
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                await _openLinkSettings();
              },
              child: Text(l10n.t('openLinkSettings')),
            ),
        ],
      ),
    );
  }

  Future<void> _resetPassword() async {
    if (_sending) return;
    if (!_formKey.currentState!.validate()) return;

    final l10n = context.l10n;
    setState(() => _sending = true);
    final email = _emailController.text.trim();

    try {
      await FirebaseAuth.instance.setLanguageCode(
        Localizations.localeOf(context).languageCode,
      );
      await AuthController().sendPasswordResetLink(email: email);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.t('passwordResetLinkSent'))));
      await _showResetSentDialog();
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_friendlyResetError(e, l10n))));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('${l10n.t('errorPrefix')}$e')));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.t('forgotPassword')), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                l10n.t('enterEmailToReceiveResetLink'),
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                decoration: InputDecoration(
                  labelText: l10n.t('email'),
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  final v = (value ?? '').trim();
                  if (v.isEmpty) return l10n.t('emailRequired');
                  final emailRegex = RegExp(
                    r'^[\w\.\-+%]+@([\w\-]+\.)+[\w]{2,}$',
                  );
                  if (!emailRegex.hasMatch(v)) return l10n.t('validEmail');
                  return null;
                },
              ),
              const SizedBox(height: 20),
              AbsorbPointer(
                absorbing: _sending,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SignInButtonWidget(
                      hint: _sending
                          ? l10n.t('sending')
                          : l10n.t('sendResetLink'),
                      onPressed: _resetPassword,
                    ),
                    if (_sending)
                      const Positioned(
                        right: 16,
                        child: SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}