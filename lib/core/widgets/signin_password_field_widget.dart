import 'package:flutter/material.dart';
import 'package:nittoseiko_health_care/core/values/app_style.dart';
import '../../l10n/app_localizations.dart';

class SignInPasswordField extends StatefulWidget {
  const SignInPasswordField({super.key, required this.controller});
  final TextEditingController controller;

  @override
  State<SignInPasswordField> createState() => _SignInPasswordFieldState();
}

class _SignInPasswordFieldState extends State<SignInPasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return TextFormField(
      controller: widget.controller,
      obscureText: _obscure,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      decoration: InputDecoration(
        hintText: l10n.t('password'),
        labelText: l10n.t('password'),
        labelStyle: subTitleTextStyleGray,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(5)),
        suffixIcon: IconButton(
          icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
          onPressed: () => setState(() => _obscure = !_obscure),
        ),
      ),
      validator: (v) => (v == null || v.isEmpty) ? l10n.t('passwordRequired') : null,
    );
  }
}