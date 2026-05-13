import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/values/app_color.dart';
import '../../../core/values/app_style.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/locale_controller.dart';

class AuthLanguageSwitcher extends StatelessWidget {
  const AuthLanguageSwitcher({super.key});

  @override
  Widget build(BuildContext context) {
    final localeController = context.watch<LocaleController>();
    final l10n = context.l10n;
    final currentCode = localeController.locale.languageCode;
    final currentLabel = currentCode == 'ja'
        ? l10n.t('japanese')
        : l10n.t('english');

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.colorBorderGray),
        borderRadius: BorderRadius.circular(999),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: PopupMenuButton<String>(
        initialValue: currentCode,
        onSelected: (value) => localeController.setLocale(Locale(value)),
        color: Colors.white,
        elevation: 2,
        padding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        itemBuilder: (context) => [
          PopupMenuItem<String>(
            value: 'ja',
            child: _LanguageMenuItem(
              label: l10n.t('japanese'),
              selected: currentCode == 'ja',
            ),
          ),
          PopupMenuItem<String>(
            value: 'en',
            child: _LanguageMenuItem(
              label: l10n.t('english'),
              selected: currentCode == 'en',
            ),
          ),
        ],
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.language_rounded,
                size: 18,
                color: AppColors.colorPrimary,
              ),
              const SizedBox(width: 8),
              Text(currentLabel, style: othersTextStyleBlack),
              const SizedBox(width: 4),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 20,
                color: AppColors.colorTextBlack,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageMenuItem extends StatelessWidget {
  const _LanguageMenuItem({required this.label, required this.selected});

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          selected ? Icons.check_circle : Icons.circle_outlined,
          size: 18,
          color: selected ? AppColors.colorPrimary : AppColors.colorText,
        ),
        const SizedBox(width: 10),
        Text(
          label,
          style: selected ? othersTextStylePrimary : othersTextStyleBlack,
        ),
      ],
    );
  }
}