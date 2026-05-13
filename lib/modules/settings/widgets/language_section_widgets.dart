import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/values/app_color.dart';
import '../../../core/values/app_style.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/locale_controller.dart';

class LanguageSectionWidgets extends StatelessWidget {
  const LanguageSectionWidgets({super.key});

  @override
  Widget build(BuildContext context) {
    final localeController = context.watch<LocaleController>();
    final isJapanese = localeController.locale.languageCode == 'ja';
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.language),
                const SizedBox(width: 10),
                Text(l10n.t('language'), style: titleTextStyleBlack),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _LanguageChoiceButton(
                    label: l10n.t('japanese'),
                    selected: isJapanese,
                    onTap: () => localeController.setLocale(const Locale('ja')),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _LanguageChoiceButton(
                    label: l10n.t('english'),
                    selected: !isJapanese,
                    onTap: () => localeController.setLocale(const Locale('en')),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              isJapanese ? l10n.t('japanese') : l10n.t('english'),
              style: subTitleTextStyleGray,
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageChoiceButton extends StatelessWidget {
  const _LanguageChoiceButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        backgroundColor: selected ? AppColors.colorPrimary : Colors.white,
        foregroundColor: selected ? Colors.white : AppColors.colorPrimary,
        side: BorderSide(
          color: selected ? AppColors.colorPrimary : AppColors.colorBorderGray,
        ),
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      child: Text(label),
    );
  }
}