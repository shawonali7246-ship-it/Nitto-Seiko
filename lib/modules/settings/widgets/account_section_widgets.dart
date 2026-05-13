import 'package:flutter/material.dart';

import '../../../core/values/app_style.dart';
import '../../../l10n/app_localizations.dart';
import 'personal_list_widgets.dart';

class AccountSectionWidgets extends StatelessWidget {
  final String nickName;
  final String gender;
  final String birthday;
  final String height;
  final String weight;
  final String personalCode;
  final VoidCallback onPressedNickName;
  final VoidCallback onPressedGender;
  final VoidCallback onPressedBirthday;
  final VoidCallback onPressedHeight;
  final VoidCallback onPressedWeight;
  final String companyName;
  final VoidCallback? onPressedCompanyName;
  final VoidCallback onPressedPersonalCode;

  const AccountSectionWidgets({
    super.key,
    required this.nickName,
    required this.gender,
    required this.height,
    required this.weight,
    required this.personalCode,
    required this.birthday,
    required this.onPressedGender,
    required this.onPressedBirthday,
    required this.onPressedHeight,
    required this.onPressedWeight,
    required this.companyName,
    required this.onPressedCompanyName,
    required this.onPressedPersonalCode,
    required this.onPressedNickName,
  });

  String _localizedGender(AppLocalizations l10n, String value) {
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(top: 25),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Row(
              children: [
                const Icon(Icons.person_outline),
                const SizedBox(width: 10),
                Text(l10n.t('profile'), style: titleTextStyleBlack),
                const Spacer(),
                const Icon(Icons.keyboard_arrow_down),
              ],
            ),
            const SizedBox(height: 20),
            PersonalListWidgets(
              hint: l10n.t('yourNickName'),
              data: nickName,
              onPressed: onPressedNickName,
            ),
            PersonalListWidgets(
              hint: l10n.t('gender'),
              data: _localizedGender(l10n, gender),
              onPressed: onPressedGender,
            ),
            PersonalListWidgets(
              hint: l10n.t('dateOfBirth'),
              data: birthday,
              onPressed: onPressedBirthday,
            ),
            PersonalListWidgets(
              hint: l10n.t('height'),
              data: height,
              onPressed: onPressedHeight,
            ),
            PersonalListWidgets(
              hint: l10n.t('weight'),
              data: weight,
              onPressed: onPressedWeight,
            ),
            PersonalListWidgets(
              hint: l10n.t('companyName'),
              data: companyName,
              dataStyle: subTitleTextStyleGray,
              onPressed: onPressedCompanyName,
            ),
            PersonalListWidgets(
              hint: l10n.t('personalCode'),
              data: personalCode,
              onPressed: onPressedPersonalCode,
            ),
          ],
        ),
      ),
    );
  }
}