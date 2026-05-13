import 'package:flutter/material.dart';
import 'package:nittoseiko_health_care/modules/signin/view/forget_password_view.dart';
import '../../../l10n/app_localizations.dart';

class ForgotPasswordWidget extends StatelessWidget {
  const ForgotPasswordWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Align(
      alignment: Alignment.center,
      child: TextButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const ForgetPasswordView()),
          );
        },
        child: Text(l10n.t('forgotPassword'), style: const TextStyle(color: Colors.blue)),
      ),
    );
  }
}