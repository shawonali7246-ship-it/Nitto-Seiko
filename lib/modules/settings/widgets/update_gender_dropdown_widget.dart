import 'package:flutter/material.dart';
import 'package:nittoseiko_health_care/core/values/app_style.dart';

import '../../../l10n/app_localizations.dart';

class UpdateGenderDropdownWidget extends StatelessWidget {
  final String? selectedGender;

  final ValueChanged<String?> onChanged;

  const UpdateGenderDropdownWidget({
    super.key,
    required this.onChanged,
    required this.selectedGender,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
        labelText: l10n.t('gender'),
        labelStyle: subTitleTextStyleGray,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(5),
          borderSide: BorderSide(color: Colors.black, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.black, width: 1),
        ),
      ),
      value: selectedGender,
      items: [
        DropdownMenuItem<String>(value: 'Male', child: Text(l10n.t('male'))),
        DropdownMenuItem<String>(
          value: 'Female',
          child: Text(l10n.t('female')),
        ),
        DropdownMenuItem<String>(value: 'Other', child: Text(l10n.t('other'))),
      ],
      onChanged: onChanged,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return l10n.t('pleaseSelectGender');
        }
        return null;
      },
    );
  }
}