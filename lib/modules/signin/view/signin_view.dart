import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:nittoseiko_health_care/core/controller/auth_controller.dart';
import 'package:nittoseiko_health_care/core/main/view/main_view.dart';
import 'package:nittoseiko_health_care/modules/signin/widgets/signin_button_widget.dart';
import 'package:nittoseiko_health_care/modules/signup/view/signup_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/auth/password_reset_link.dart';
import '../../../core/widgets/signin_password_field_widget.dart';
import '../../../l10n/app_localizations.dart';
import '../widgets/auth_language_switcher.dart';
import '../widgets/forgot_password_widget.dart';
import '../widgets/sign_up_link_button_widget.dart';
import '../widgets/signin_email_text_field_widget.dart';

class SignInView extends StatefulWidget {
  const SignInView({super.key});

  @override
  State<SignInView> createState() => _SignInViewState();
}

class _SignInViewState extends State<SignInView> {
  final _formKey = GlobalKey<FormState>();
  final _controllerEmail = TextEditingController();
  final _controllerPassword = TextEditingController();

  bool _loading = false;

  @override
  void dispose() {
    _controllerEmail.dispose();
    _controllerPassword.dispose();
    super.dispose();
  }

  Future<void> _showVerifyDialog(User user) async {
    final l10n = context.l10n;
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.t('emailNotVerifiedTitle')),
        content: Text(
          l10n.t('emailNotVerifiedBody', params: {'email': user.email ?? ''}),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              try {
                await user.sendEmailVerification(
                  AuthActionLink.actionCodeSettings(),
                );
                Fluttertoast.showToast(msg: l10n.t('verificationEmailSent'));
              } catch (e) {
                Fluttertoast.showToast(msg: l10n.failedToResend(e.toString()));
              }
            },
            child: Text(l10n.t('resendEmail')),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await FirebaseAuth.instance.signOut();
              } catch (_) {}
              if (!mounted) return;
              Navigator.of(ctx).pop();
            },
            child: Text(l10n.t('ok')),
          ),
        ],
      ),
    );
  }

  String _friendlyAuthError(FirebaseAuthException e, AppLocalizations l10n) {
    switch (e.code) {
      case 'user-not-found':
        return l10n.t('noAccountFound');
      case 'wrong-password':
        return l10n.t('incorrectPassword');
      case 'invalid-credential':
        return l10n.t('invalidEmailOrPassword');
      case 'user-disabled':
        return l10n.t('accountDisabled');
      case 'too-many-requests':
        return l10n.t('tooManyAttempts');
      case 'network-request-failed':
        return l10n.t('networkError');
      default:
        return e.message ?? l10n.t('loginFailedSimple');
    }
  }

  Future<void> _signIn() async {
    if (_loading) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    final l10n = context.l10n;
    try {
      final email = _controllerEmail.text.trim();
      final password = _controllerPassword.text;

      await AuthController().signInwithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = FirebaseAuth.instance.currentUser;
      if (user != null && !user.emailVerified) {
        await _showVerifyDialog(user);
        return; // keep them on sign-in until verified
      }

      // Optional: store token
      final idToken = await FirebaseAuth.instance.currentUser?.getIdToken();
      if (idToken != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('firebase_token', idToken);
      }

      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const MainView()),
            (_) => false,
      );
    } on FirebaseAuthException catch (e) {
      Fluttertoast.showToast(
        msg: _friendlyAuthError(e, l10n),
        toastLength: Toast.LENGTH_SHORT,
      );
    } catch (e) {
      Fluttertoast.showToast(
        msg: l10n.loginFailed(e.toString()),
        toastLength: Toast.LENGTH_SHORT,
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: AbsorbPointer(
          absorbing: _loading,
          child: Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24.0,
                  vertical: 36.0,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Align(
                        alignment: Alignment.centerRight,
                        child: AuthLanguageSwitcher(),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        height: 200,
                        child: Image.asset(
                          "asset/login.png",
                          height: 200,
                          width: 200,
                        ),
                      ),
                      const SizedBox(height: 20),

                      SignInEmailTextFieldWidget(controller: _controllerEmail),
                      const SizedBox(height: 12),

                      // Compact password field (no guidance)
                      SignInPasswordField(controller: _controllerPassword),
                      const SizedBox(height: 20),

                      SignInButtonWidget(
                        hint: _loading ? l10n.t('signingIn') : l10n.t('signIn'),
                        onPressed: _signIn,
                      ),
                      const SizedBox(height: 10),

                      const ForgotPasswordWidget(),
                      const SizedBox(height: 40),

                      SignUpLinkButtonWidget(
                        onTap: () {
                          if (_loading) return;
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (_) => const SignUpView(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),

              if (_loading)
                const Align(
                  alignment: Alignment.center,
                  child: CircularProgressIndicator(),
                ),
            ],
          ),
        ),
      ),
    );
  }
}