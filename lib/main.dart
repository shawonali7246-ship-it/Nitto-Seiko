import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'l10n/locale_controller.dart';
import 'modules/home/steps/state/steps_view_model.dart';
import 'core/my_app.dart';

Future<void> _initFirebaseOnce() async {
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    } else {
      Firebase.app();
    }
  } on FirebaseException catch (e) {
    FlutterError.reportError(FlutterErrorDetails(exception: e));
  } catch (e, st) {
    FlutterError.reportError(FlutterErrorDetails(exception: e, stack: st));
  }
}

void main() {
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.dumpErrorToConsole(details);
  };

  ErrorWidget.builder = (FlutterErrorDetails details) {
    return Material(
      color: Colors.white,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            kDebugMode
                ? details.toStringShort()
                : 'Something went wrong. Please restart the app.',
            style: const TextStyle(color: Colors.red),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    FlutterError.reportError(
      FlutterErrorDetails(exception: error, stack: stack),
    );
    return true;
  };

  runZonedGuarded(
        () async {
      WidgetsFlutterBinding.ensureInitialized();
      await _initFirebaseOnce();
      AppLinks();

      final localeController = LocaleController();
      await localeController.load();

      runApp(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<LocaleController>.value(
              value: localeController,
            ),
            ChangeNotifierProvider<StepsViewModel>(
              create: (_) => StepsViewModel(),
            ),
          ],
          child: const MyApp(),
        ),
      );
    },
        (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack),
      );
    },
  );
}