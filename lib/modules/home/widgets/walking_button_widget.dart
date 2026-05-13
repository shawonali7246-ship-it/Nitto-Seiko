import 'package:flutter/material.dart';

import '../../../core/values/app_style.dart';

class WalkingbuttonWidgets extends StatelessWidget {
  const WalkingbuttonWidgets({
    super.key,
    required this.title,
    required this.color,
    required this.onPressed,
  });

  final String title;
  final VoidCallback onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
      ),
      child: Text(title, style: subTitleTextStyleWhite),
    );
  }
}
