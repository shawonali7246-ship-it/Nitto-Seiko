import 'package:flutter/material.dart';
import 'package:nittoseiko_health_care/core/values/app_color.dart';
import '../../../l10n/app_localizations.dart';

class SignUpButtonWidget extends StatelessWidget {
  const SignUpButtonWidget({
    super.key,
    required this.onPressed,
    this.isLoading = false,
  });

  final VoidCallback onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.colorPrimary,
        minimumSize: const Size(double.infinity, 48),
        shape: ContinuousRectangleBorder(
          borderRadius: BorderRadius.circular(5),
        ),
      ),
      child: isLoading
          ? const SizedBox(
        width: 22, height: 22,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
        ),
      )
          : Text(l10n.t('signUp'), style: const TextStyle(color: Colors.white)),
    );
  }
}