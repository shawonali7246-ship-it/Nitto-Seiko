import 'package:flutter/material.dart';
import '../../../l10n/app_localizations.dart';

class SignUpLinkButtonWidget extends StatelessWidget {
  const SignUpLinkButtonWidget({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(l10n.t('dontHaveAccount')),
        GestureDetector(
          onTap: onTap,
          child: Text(l10n.t('signUp'), style: const TextStyle(color: Colors.blue)),
        ),
      ],
    );
  }
}