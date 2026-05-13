// ignore_for_file: use_build_context_synchronously

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../core/controller/auth_controller.dart';
import '../../../core/widgets/password_field_widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../widgets/signin_button_widget.dart';

class ResetPasswordView extends StatefulWidget {
  const ResetPasswordView({super.key, required this.oobCode});

  final String oobCode;

  @override
  State<ResetPasswordView> createState() => _ResetPasswordViewState();
}

class _ResetPasswordViewState extends State<ResetPasswordView> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _verifying = true;
  bool _updating = false;
  bool _confirmObscured = true;
  String? _email;
  String? _linkError;

  String _friendlyResetError(FirebaseAuthException e, AppLocalizations l10n) {
    switch (e.code) {
      case 'expired-action-code':
      case 'invalid-action-code':
        return l10n.t('invalidOrExpiredResetLink');
      case 'weak-password':
        return e.message ?? l10n.t('minimum10Characters');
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

  Future<void> _verifyResetLink() async {
    final l10n = context.l10n;
    try {
      final email = await AuthController().verifyPasswordResetCode(
        widget.oobCode,
      );
      if (!mounted) return;
      setState(() {
        _email = email;
        _verifying = false;
      });
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _linkError = _friendlyResetError(e, l10n);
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

  Future<void> _submit() async {
    if (_updating) return;
    if (!_formKey.currentState!.validate()) return;

    final l10n = context.l10n;
    setState(() => _updating = true);
    try {
      await AuthController().confirmPasswordReset(
        code: widget.oobCode,
        newPassword: _passwordController.text,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.t('passwordResetSuccess'))));
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) {
        Navigator.of(context).pop();
      }
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_friendlyResetError(e, l10n))));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('${l10n.t('errorPrefix')}$e')));
    } finally {
      if (mounted) {
        setState(() => _updating = false);
      }
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _verifyResetLink();
      }
    });
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.t('resetYourPassword')),
        centerTitle: true,
      ),
      body: SafeArea(
        child: _verifying
            ? Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(l10n.t('verifyingResetLink')),
            ],
          ),
        )
            : _linkError != null
            ? Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _linkError!,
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
        )
            : SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.t(
                    'createNewPasswordFor',
                    params: {'email': _email ?? ''},
                  ),
                  style: const TextStyle(fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                PasswordField(controller: _passwordController),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _confirmPasswordController,
                  obscureText: _confirmObscured,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  decoration: InputDecoration(
                    labelText: l10n.t('confirmNewPassword'),
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _confirmObscured
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                      onPressed: () {
                        setState(() {
                          _confirmObscured = !_confirmObscured;
                        });
                      },
                    ),
                  ),
                  validator: (value) {
                    if ((value ?? '').isEmpty) {
                      return l10n.t('confirmPasswordRequired');
                    }
                    if (value != _passwordController.text) {
                      return l10n.t('passwordsDoNotMatch');
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                AbsorbPointer(
                  absorbing: _updating,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SignInButtonWidget(
                        hint: _updating
                            ? l10n.t('updatingPassword')
                            : l10n.t('updatePassword'),
                        onPressed: _submit,
                      ),
                      if (_updating)
                        const Positioned(
                          right: 16,
                          child: SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}