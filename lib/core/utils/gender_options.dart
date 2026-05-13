import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

class GenderOptions {
  static const String male = 'Male';
  static const String female = 'Female';

  static String? normalize(String? value) {
    switch (value?.trim().toLowerCase()) {
      case 'male':
        return male;
      case 'female':
        return female;
      default:
        return null;
    }
  }

  static List<DropdownMenuItem<String>> dropdownItems(AppLocalizations l10n) {
    return [
      DropdownMenuItem<String>(value: male, child: Text(l10n.t('male'))),
      DropdownMenuItem<String>(value: female, child: Text(l10n.t('female'))),
    ];
  }

  static String localizedLabel(AppLocalizations l10n, String value) {
    switch (value.trim().toLowerCase()) {
      case 'male':
        return l10n.t('male');
      case 'female':
        return l10n.t('female');
      case 'other':
        return l10n.t('other');
      default:
        return value;
    }
  }
}
