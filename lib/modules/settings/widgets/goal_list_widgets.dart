// goal_list_widgets.dart
import 'package:flutter/material.dart';
import 'package:nittoseiko_health_care/core/values/app_color.dart';
import 'package:flutter/services.dart';
import '../../../core/values/app_style.dart';
import 'update_goal_alart__dialog_widegets copy.dart'; // keep your existing import path/name

class GoalListWidgets extends StatefulWidget {
  final String hint;
  final String value;

  const GoalListWidgets({
    super.key,
    required this.hint,
    required this.value,
  });

  @override
  State<GoalListWidgets> createState() => _GoalListWidgetsState();
}

class _GoalListWidgetsState extends State<GoalListWidgets> {
  String? _updatedGoal; // stores the integer value as string

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () async {
        // Show dialog and wait for the integer result
        final int? newGoal = await showDialog<int>(
          context: context,
          builder: (context) => UpdateGoalAlartDialogWidegets(title: 'stepGoal'),
        );

        if (newGoal != null) {
          setState(() {
            _updatedGoal = newGoal.toString();
          });
        }
      },
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(color: AppColors.pageBackgroundGray),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(widget.hint, style: subTitleTextStyleGray),
            Text(
              _updatedGoal ?? widget.value,
              style: subTitleTextStylePrimary,
            ),
          ],
        ),
      ),
    );
  }
}