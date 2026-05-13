import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../l10n/locale_controller.dart';
import 'auth/authenticated_session_gate.dart';
import '../modules/signin/view/verify_email_view.dart';
import '../modules/signin/view/reset_password_view.dart';
import '../modules/signin/view/signin_view.dart';
import 'auth/password_reset_link.dart';
import 'main/view/main_view.dart';

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  final AppLinks _appLinks = AppLinks();
  StreamSubscription<Uri>? _appLinkSubscription;
  String? _lastHandledActionKey;

  @override
  void initState() {
    super.initState();
    _listenForPasswordResetLinks();
  }

  Future<void> _listenForPasswordResetLinks() async {
    try {
      final initialLink = await _appLinks.getInitialLink();
      if (initialLink != null) {
        _handleIncomingUri(initialLink);
      }
    } catch (_) {
      // Ignore malformed or unavailable initial links.
    }

    _appLinkSubscription = _appLinks.uriLinkStream.listen(
      _handleIncomingUri,
      onError: (_) {
        // Ignore malformed runtime links.
      },
    );
  }

  void _handleIncomingUri(Uri uri) {
    final link = AuthActionLink.tryParse(uri);
    if (link == null || link.actionKey == _lastHandledActionKey) {
      return;
    }

    _lastHandledActionKey = link.actionKey;

    void pushActionRoute() {
      final navigator = _navigatorKey.currentState;
      if (navigator == null) {
        WidgetsBinding.instance.addPostFrameCallback((_) => pushActionRoute());
        return;
      }

      switch (link.mode) {
        case AuthActionLinkMode.resetPassword:
          navigator.push(
            MaterialPageRoute(
              builder: (_) => ResetPasswordView(oobCode: link.oobCode),
            ),
          );
        case AuthActionLinkMode.verifyEmail:
          navigator.push(
            MaterialPageRoute(
              builder: (_) => VerifyEmailView(oobCode: link.oobCode),
            ),
          );
      }
    }

    WidgetsBinding.instance.addPostFrameCallback((_) => pushActionRoute());
  }

  @override
  void dispose() {
    _appLinkSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localeController = context.watch<LocaleController>();
    return MaterialApp(
      navigatorKey: _navigatorKey,
      debugShowCheckedModeBanner: false,
      locale: localeController.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      title: AppLocalizations(localeController.locale).t('appTitle'),
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          final user = snap.data;
          if (user == null) {
            return const SignInView();
          }

          return AuthenticatedSessionGate(user: user, child: const MainView());
        },
      ),
    );
  }
}
