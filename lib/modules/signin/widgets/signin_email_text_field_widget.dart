import 'package:flutter/material.dart';
import 'package:nittoseiko_health_care/core/values/app_style.dart';
import '../../../l10n/app_localizations.dart';

class SignInEmailTextFieldWidget extends StatelessWidget {
  final TextEditingController controller;

  const SignInEmailTextFieldWidget({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.emailAddress,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      decoration: InputDecoration(
        hintText: l10n.t('enterYourEmail'),
        labelText: l10n.t('email'),
        labelStyle: subTitleTextStyleGray,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(5),
          borderSide: const BorderSide(color: Colors.black, width: 1),
        ),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.black, width: 1),
        ),
      ),
      validator: (value) {
        final v = (value ?? '').trim();
        if (v.isEmpty) return l10n.t('emailRequired');
        final emailRegex = RegExp(r'^[\w\.\-+%]+@([\w\-]+\.)+[\w]{2,}$');
        if (!emailRegex.hasMatch(v)) return l10n.t('validEmail');
        return null;
      },
    );
  }
}