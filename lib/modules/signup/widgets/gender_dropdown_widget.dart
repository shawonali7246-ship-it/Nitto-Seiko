import 'package:flutter/material.dart';
import 'package:nittoseiko_health_care/core/values/app_style.dart';

import '../../../core/utils/gender_options.dart';
import '../../../l10n/app_localizations.dart';

class GenderDropdownWidget extends StatelessWidget {
  final String? selectedGender;
  final ValueChanged<String?> onChanged;

  const GenderDropdownWidget({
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
          borderSide: const BorderSide(color: Colors.black, width: 1),
        ),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.black, width: 1),
        ),
      ),
      initialValue: GenderOptions.normalize(selectedGender),
      items: GenderOptions.dropdownItems(l10n),
      onChanged: onChanged,
      validator: (value) => (value == null || value.isEmpty)
          ? l10n.t('pleaseSelectGender')
          : null,
    );
  }
}
