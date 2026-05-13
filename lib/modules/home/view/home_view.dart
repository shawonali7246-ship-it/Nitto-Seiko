
// lib/modules/home/view/home_view.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:nittoseiko_health_care/modules/home/view/steps_view.dart';

import '../../../l10n/app_localizations.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    // This can be part of a larger screen with a StreamBuilder for auth state
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      // Replace with your actual login screen or logic
      return Scaffold(
        body: Center(child: Text(context.l10n.t('pleaseSignInToContinue'))),
      );
    }
    return const Scaffold(
      // Add AppBar etc. as needed
      body: StepsView(),
    );
  }
}