import 'package:flutter/material.dart';
import 'package:nittoseiko_health_care/core/values/app_style.dart';

import '../../../l10n/app_localizations.dart';

class SignUpEmailTextFieldWidget extends StatelessWidget {
  final TextEditingController controller;
  final String? Function(String?)? validator;

  const SignUpEmailTextFieldWidget({
    super.key,
    required this.controller,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      textCapitalization: TextCapitalization.none,
      autocorrect: false,
      enableSuggestions: false,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      decoration: InputDecoration(
        hintText: l10n.t('email'),
        labelText: l10n.t('email'),
        labelStyle: subTitleTextStyleGray,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(5)),
      ),
      validator: validator,
      autofillHints: const [AutofillHints.email],
    );
  }
}