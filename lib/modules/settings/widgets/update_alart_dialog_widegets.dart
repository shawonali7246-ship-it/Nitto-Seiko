import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../core/values/app_style.dart';
import '../../../l10n/app_localizations.dart';

class UpdateAlartDialogWidegets extends StatefulWidget {
  const UpdateAlartDialogWidegets({
    super.key,
    required this.title,
    this.initialValue,
  });

  final String title;
  final String? initialValue;

  @override
  State<UpdateAlartDialogWidegets> createState() =>
      _UpdateAlartDialogWidegetsState();
}

class _UpdateAlartDialogWidegetsState extends State<UpdateAlartDialogWidegets> {
  late final TextEditingController _controller;
  DateTime? _selectedDate;
  String? _selectedGender; // 'Male' | 'Female' | 'Other', etc.

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue ?? '');
    if (_isBirthday) {
      // Try to parse yyyy-MM-dd initial text if present
      final txt = widget.initialValue ?? '';
      if (RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(txt)) {
        try {
          _selectedDate = DateTime.parse(txt);
        } catch (_) {}
      }
    }
    if (_isGender) {
      _selectedGender = widget.initialValue?.isNotEmpty == true
          ? widget.initialValue
          : null;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ----- Helpers -----
  bool get _isNumeric =>
      _lc(widget.title) == 'height' ||
          _lc(widget.title) == 'weight' ||
          _lc(widget.title) == 'step goal';

  bool get _isBirthday =>
      ['birthday', 'date of birth', 'dob'].contains(_lc(widget.title));

  bool get _isGender => _lc(widget.title) == 'gender';

  String _lc(String s) => s.trim().toLowerCase();

  String _localizedTitle(AppLocalizations l10n) {
    switch (_lc(widget.title)) {
      case 'name':
        return l10n.t('yourFullName');
      case 'nick name':
      case 'nickname':
        return l10n.t('yourNickName');
      case 'gender':
        return l10n.t('gender');
      case 'birthday':
      case 'date of birth':
      case 'dob':
        return l10n.t('dateOfBirth');
      case 'height':
        return l10n.t('height');
      case 'weight':
        return l10n.t('weight');
      case 'step goal':
        return l10n.t('stepGoal');
      case 'personal code':
        return l10n.t('personalCode');
      case 'company name':
        return l10n.t('companyName');
      default:
        return widget.title;
    }
  }

  /// Map visible title to Firestore field key
  String get _fieldKey {
    switch (_lc(widget.title)) {
      case 'name':
        return 'name';
      case 'nick name':
      case 'nickname':
        return 'nickName';
      case 'gender':
        return 'gender';
      case 'birthday':
      case 'date of birth':
      case 'dob':
        return 'birthday';
      case 'height':
        return 'height';
      case 'weight':
        return 'weight';
      case 'step goal':
        return 'stepGoal';
      case 'personal code':
        return 'personalCode';
      case 'company name':
        return 'companyName';
      default:
      // Fallback: try a safe camelCase-ish key
      // e.g. "Some Field" -> "someField"
        final parts = widget.title.trim().split(RegExp(r'\s+'));
        if (parts.isEmpty) return _lc(widget.title);
        final first = parts.first.toLowerCase();
        final rest = parts
            .skip(1)
            .map((p) => p.isEmpty ? '' : p[0].toUpperCase() + p.substring(1))
            .join();
        return '$first$rest';
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final firstDate = DateTime(1900, 1, 1);
    final initial =
        _selectedDate ?? DateTime(now.year - 18, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: firstDate,
      lastDate: now,
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _controller.text =
        '${picked.year.toString().padLeft(4, '0')}-'
            '${picked.month.toString().padLeft(2, '0')}-'
            '${picked.day.toString().padLeft(2, '0')}';
      });
    }
  }

  Future<void> _update() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final key = _fieldKey;

    dynamic valueToSave;

    if (_isBirthday) {
      if (_selectedDate == null) {
        // no date selected, try parse controller as last resort
        try {
          final parsed = DateTime.parse(_controller.text.trim());
          valueToSave = Timestamp.fromDate(parsed);
        } catch (_) {
          // Invalid date -> ignore and just close
          if (mounted) Navigator.pop(context);
          return;
        }
      } else {
        valueToSave = Timestamp.fromDate(_selectedDate!);
      }
    } else if (_isGender) {
      if (_selectedGender == null || _selectedGender!.trim().isEmpty) {
        if (mounted) Navigator.pop(context);
        return;
      }
      valueToSave = _selectedGender!.trim();
    } else {
      final txt = _controller.text.trim();
      if (txt.isEmpty) {
        if (mounted) Navigator.pop(context);
        return;
      }
      valueToSave = txt; // keep as string
    }

    await FirebaseFirestore.instance.collection('users').doc(uid).set({
      key: valueToSave,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final localizedTitle = _localizedTitle(l10n);
    return AlertDialog(
      title: Text(
        '${l10n.t('update')} $localizedTitle',
        style: titleTextStyleBlack,
      ),
      content: _isBirthday
          ? TextField(
        controller: _controller,
        readOnly: true,
        decoration: InputDecoration(
          hintText: l10n.t('selectBirthdate'),
          suffixIcon: IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: _pickDate,
          ),
        ),
        onTap: _pickDate,
      )
          : _isGender
          ? DropdownButtonFormField<String>(
        value: _selectedGender,
        items: [
          DropdownMenuItem(value: 'Male', child: Text(l10n.t('male'))),
          DropdownMenuItem(
            value: 'Female',
            child: Text(l10n.t('female')),
          ),
          DropdownMenuItem(value: 'Other', child: Text(l10n.t('other'))),
        ],
        onChanged: (v) => setState(() => _selectedGender = v),
        decoration: InputDecoration(hintText: l10n.t('selectGender')),
      )
          : TextField(
        controller: _controller,
        keyboardType: _isNumeric
            ? TextInputType.number
            : TextInputType.text,
        decoration: InputDecoration(
          hintText: '${l10n.t('update')} $localizedTitle',
          hintStyle: subTitleTextStyleGray,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.t('cancel'), style: subTitleTextStyleBlack),
        ),
        ElevatedButton(
          onPressed: _update,
          child: Text(l10n.t('update'), style: titleTextStylePrimary),
        ),
      ],
    );
  }
}