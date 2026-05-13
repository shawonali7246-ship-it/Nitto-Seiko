import 'package:flutter/material.dart';
import '../../../l10n/app_localizations.dart';

class SignInLinkButtonWidget extends StatelessWidget {
  const SignInLinkButtonWidget({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(l10n.t('alreadyHaveAccount')),
        GestureDetector(
          onTap: onTap,
          child: Text(l10n.t('signIn'), style: const TextStyle(color: Colors.blue)),
        ),
      ],
    );
  }
}