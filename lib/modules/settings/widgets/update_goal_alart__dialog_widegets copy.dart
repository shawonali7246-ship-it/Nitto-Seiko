// ignore_for_file: file_names

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // <-- needed for FilteringTextInputFormatter
import 'package:nittoseiko_health_care/core/values/app_style.dart';

class UpdateGoalAlartDialogWidegets extends StatelessWidget {
  UpdateGoalAlartDialogWidegets({super.key, required this.title});

  final TextEditingController showUpdateDialogController =
  TextEditingController();
  final String title;

  bool _isIntegerOnly() => title == 'stepGoal';

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Update $title', style: titleTextStyleBlack),
      content: TextField(
        controller: showUpdateDialogController,
        keyboardType: _isIntegerOnly() ? TextInputType.number : TextInputType.text,
        // ✅ Enforce integers only when title == 'stepGoal'
        inputFormatters:
        _isIntegerOnly() ? [FilteringTextInputFormatter.digitsOnly] : const [],
        textInputAction: TextInputAction.done,
        decoration: InputDecoration(
          hintText: "Enter new $title",
          hintStyle: subTitleTextStyleGray,
        ),
        onSubmitted: (_) => _handleUpdate(context),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          }, // Cancel
          child: Text('Cancel', style: subTitleTextStyleBlack),
        ),
        ElevatedButton(
          onPressed: () => _handleUpdate(context),
          child: Text('Update', style: titleTextStylePrimary),
        ),
      ],
    );
  }

  void _handleUpdate(BuildContext context) async {
    final text = showUpdateDialogController.text.trim();

    // Basic validation
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a value')),
      );
      return;
    }

    if (_isIntegerOnly()) {
      // Extra guard even though inputFormatters already restrict input
      final isDigits = RegExp(r'^\d+$').hasMatch(text);
      if (!isDigits) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Integers only')),
        );
        return;
      }
      // Optional: prevent leading zeros like "0005"
      if (text.length > 1 && text.startsWith('0')) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Remove leading zeros')),
        );
        return;
      }
    }

    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        // Store as string as in your original code; if you prefer int:
        // title: _isIntegerOnly() ? int.parse(text) : text,
        title: text,
      });
      // Close dialog on success
      // ignore: use_build_context_synchronously
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Update failed: $e')),
      );
    }
  }
}