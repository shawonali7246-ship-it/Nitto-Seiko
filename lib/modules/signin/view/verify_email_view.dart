// ignore_for_file: use_build_context_synchronously

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../core/controller/auth_controller.dart';
import '../../../l10n/app_localizations.dart';
import '../widgets/signin_button_widget.dart';

class VerifyEmailView extends StatefulWidget {
  const VerifyEmailView({super.key, required this.oobCode});

  final String oobCode;

  @override
  State<VerifyEmailView> createState() => _VerifyEmailViewState();
}

class _VerifyEmailViewState extends State<VerifyEmailView> {
  bool _verifying = true;
  String? _verifiedEmail;
  String? _linkError;

  String _friendlyVerificationError(
      FirebaseAuthException e,
      AppLocalizations l10n,
      ) {
    switch (e.code) {
      case 'expired-action-code':
      case 'invalid-action-code':
        return l10n.t('invalidOrExpiredVerificationLink');
      case 'user-disabled':
        return l10n.t('accountDisabled');
      case 'network-request-failed':
        return l10n.t('networkError');
      case 'too-many-requests':
        return l10n.t('tooManyAttempts');
      default:
        return e.message ?? l10n.t('errorOccurred');
    }
  }

  Future<void> _verifyEmailLink() async {
    final l10n = context.l10n;
    try {
      final email = await AuthController().applyEmailVerificationCode(
        widget.oobCode,
      );
      if (!mounted) return;
      setState(() {
        _verifiedEmail = email;
        _verifying = false;
      });
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _linkError = _friendlyVerificationError(e, l10n);
        _verifying = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _linkError = '${l10n.t('errorPrefix')}$e';
        _verifying = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _verifyEmailLink();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.t('verifyYourEmail')), centerTitle: true),
      body: SafeArea(
        child: _verifying
            ? Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(l10n.t('verifyingEmailLink')),
            ],
          ),
        )
            : Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _linkError ??
                      l10n.t(
                        'emailVerifiedSuccess',
                        params: {'email': _verifiedEmail ?? ''},
                      ),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 20),
                SignInButtonWidget(
                  hint: l10n.t('goToSignIn'),
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}