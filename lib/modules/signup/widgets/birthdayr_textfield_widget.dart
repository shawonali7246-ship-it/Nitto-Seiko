import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/values/app_style.dart';

class BirthdayPickerTextFieldWidget extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final TextStyle? hintStyle;

  const BirthdayPickerTextFieldWidget({
    super.key,
    required this.controller,
    required this.hintText,
    this.hintStyle,
  });

  @override
  State<BirthdayPickerTextFieldWidget> createState() =>
      _BirthdayPickerTextFieldWidgetState();
}

class _BirthdayPickerTextFieldWidgetState
    extends State<BirthdayPickerTextFieldWidget> {
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (pickedDate != null) {
      final formatted = DateFormat('yyyy-MM-dd').format(pickedDate);
      widget.controller.text = formatted;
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
        hintStyle: widget.hintStyle ?? subTitleTextStyleGray,
        labelStyle: subTitleTextStyleGray,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(5),
          borderSide: const BorderSide(color: Colors.black, width: 1),
        ),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.black, width: 1),
        ),
      ),
    );
  }
}
