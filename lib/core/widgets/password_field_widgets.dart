import 'package:flutter/material.dart';
import 'package:nittoseiko_health_care/core/values/app_style.dart';

import '../../l10n/app_localizations.dart';

class PasswordField extends StatefulWidget {
  const PasswordField({super.key, required this.controller});

  final TextEditingController controller;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscure = true;
  String _value = '';

  bool get _hasUpper => RegExp(r'[A-Z]').hasMatch(_value);
  bool get _hasLower => RegExp(r'[a-z]').hasMatch(_value);
  bool get _hasDigit => RegExp(r'\d').hasMatch(_value);
  bool get _len10 => _value.length >= 10;

  int get _score {
    int s = 0;
    if (_len10) s++;
    if (_hasUpper) s++;
    if (_hasLower) s++;
    if (_hasDigit) s++;
    return s;
  }

  String _strengthLabel(AppLocalizations l10n) {
    switch (_score) {
      case 0:
      case 1:
        return l10n.t('weak');
      case 2:
      case 3:
        return l10n.t('okay');
      default:
        return l10n.t('strong');
    }
  }

  Color get _strengthColor {
    switch (_score) {
      case 0:
      case 1:
        return Colors.red;
      case 2:
      case 3:
        return Colors.orange;
      default:
        return Colors.green;
    }
  }

  String? _validator(String? v, AppLocalizations l10n) {
    final s = (v ?? '');
    if (s.isEmpty) return l10n.t('passwordRequired');
    if (s.length < 10) return l10n.t('minimum10Characters');
    if (!RegExp(r'[A-Z]').hasMatch(s)) return l10n.t('addUppercase');
    if (!RegExp(r'[a-z]').hasMatch(s)) return l10n.t('addLowercase');
    if (!RegExp(r'\d').hasMatch(s)) return l10n.t('addNumber');
    return null;
  }

  Widget _rule(String text, bool ok) {
    return Row(
      children: [
        Icon(
          ok ? Icons.check_circle : Icons.radio_button_unchecked,
          size: 14,
          color: ok ? Colors.green : Colors.grey,
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            style: subTitleTextStyleGray.copyWith(
              fontSize: 12,
              color: ok ? Colors.green.shade700 : Colors.grey.shade600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _strengthBar() {
    return Row(
      children: List.generate(4, (i) {
        final active = i < _score;
        return Expanded(
          child: Container(
            height: 5,
            margin: EdgeInsets.only(right: i == 3 ? 0 : 4),
            decoration: BoxDecoration(
              color: active ? _strengthColor : Colors.grey.shade300,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: widget.controller,
          obscureText: _obscure,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          decoration: InputDecoration(
            hintText: l10n.t('passwordMin10'),
            labelText: l10n.t('password'),
            labelStyle: subTitleTextStyleGray,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(5)),
            suffixIcon: IconButton(
              icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
              onPressed: () => setState(() => _obscure = !_obscure),
            ),
          ),
          onChanged: (v) => setState(() => _value = v),
          validator: (v) => _validator(v, l10n),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(child: _strengthBar()),
            const SizedBox(width: 6),
            Text(
              _strengthLabel(l10n),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: _strengthColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Wrap(
          runSpacing: 4,
          children: [
            _rule(l10n.t('minimum10Characters'), _len10),
            _rule(l10n.t('addUppercase'), _hasUpper),
            _rule(l10n.t('addLowercase'), _hasLower),
            _rule(l10n.t('addNumber'), _hasDigit),
          ],
        ),
      ],
    );
  }
}