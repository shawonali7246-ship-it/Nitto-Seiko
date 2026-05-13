import 'package:flutter/material.dart';
import 'package:nittoseiko_health_care/core/values/app_color.dart';
import 'package:nittoseiko_health_care/core/values/app_style.dart';

class SignInButtonWidget extends StatelessWidget {
  final VoidCallback onPressed;
  final String hint;

  const SignInButtonWidget({
    super.key,
    required this.onPressed,
    required this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.colorPrimary,
        minimumSize: const Size(double.infinity, 48),
        shape: ContinuousRectangleBorder(
          borderRadius: BorderRadius.circular(5),
        ),
      ),
      child: Text(hint, style: titleTextStyleWhite),
    );
  }
}
