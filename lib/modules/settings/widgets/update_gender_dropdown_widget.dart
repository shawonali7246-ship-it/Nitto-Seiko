import 'package:flutter/material.dart';
import 'package:nittoseiko_health_care/core/values/app_style.dart';

import '../../../core/utils/gender_options.dart';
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
      initialValue: GenderOptions.normalize(selectedGender),
      items: GenderOptions.dropdownItems(l10n),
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
