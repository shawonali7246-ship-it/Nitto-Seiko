import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/values/app_style.dart';

class UpdateBirthdayPickerTextFieldWidget extends StatefulWidget {
  final TextEditingController controller = TextEditingController();
  final String hintText;

  UpdateBirthdayPickerTextFieldWidget({super.key, required this.hintText});

  @override
  State<UpdateBirthdayPickerTextFieldWidget> createState() =>
      _BirthdayPickerTextFieldWidgetState();
}

class _BirthdayPickerTextFieldWidgetState
    extends State<UpdateBirthdayPickerTextFieldWidget> {
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (pickedDate != null) {
      String formattedDate = DateFormat('yyyy-MM-dd').format(pickedDate);
      String uid = FirebaseAuth.instance.currentUser!.uid;
      // Update the value
      if (formattedDate.isNotEmpty) {
        FirebaseFirestore.instance.collection('users').doc(uid).update({
          widget.hintText: formattedDate.toString(),
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      readOnly: true,
      onTap: () => _selectDate(context),
      decoration: InputDecoration(
        hintText: widget.hintText,
        labelStyle: subTitleTextStyleGray,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(5),
          borderSide: BorderSide(color: Colors.black, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.black, width: 1),
        ),
      ),
    );
  }
}