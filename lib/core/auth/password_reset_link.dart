import 'package:firebase_auth/firebase_auth.dart';

enum AuthActionLinkMode { resetPassword, verifyEmail }

class AuthActionLink {
  const AuthActionLink({
    required this.mode,
    required this.oobCode,
    this.continueUrl,
  });

  static const String androidPackageName =
      'jp.co.nittoseiko.nittoseiko_health_care';
  static const String iOSBundleId =
      'jp.co.nittosiko.nittoseiko-health-care-test2';
  static const String appContinueUrl =
      'https://nittoseko-health-care-11eb1.firebaseapp.com/password-reset';
  static const Set<String> supportedHosts = {
    'nittoseko-health-care-11eb1.firebaseapp.com',
    'nittoseko-health-care-11eb1.web.app',
  };

  final AuthActionLinkMode mode;
  final String oobCode;
  final String? continueUrl;

  String get actionKey => '${mode.name}:$oobCode';

  static ActionCodeSettings actionCodeSettings() {
    return ActionCodeSettings(
      url: appContinueUrl,
      handleCodeInApp: true,
      androidPackageName: androidPackageName,
      androidInstallApp: true,
      iOSBundleId: iOSBundleId,
    );
  }

  static AuthActionLink? tryParse(Uri uri) {
    final directMatch = _fromActionUri(uri);
    if (directMatch != null) {
      return directMatch;
    }

    for (final key in const ['link', 'deep_link_id', 'continueUrl']) {
      final nestedValue = uri.queryParameters[key];
      if (nestedValue == null || nestedValue.isEmpty) {
        continue;
      }

      final nestedMatch = _fromNestedValue(nestedValue);
      if (nestedMatch != null) {
        return nestedMatch;
      }
    }

    if (uri.fragment.isNotEmpty) {
      final fragmentMatch = _fromNestedValue(uri.fragment);
      if (fragmentMatch != null) {
        return fragmentMatch;
      }
    }

    return null;
  }

  static AuthActionLink? _fromNestedValue(String value) {
    final nestedUri = Uri.tryParse(value);
    if (nestedUri != null) {
      final directMatch = _fromActionUri(nestedUri);
      if (directMatch != null) {
        return directMatch;
      }
    }

    final queryIndex = value.indexOf('?');
    if (queryIndex >= 0 && queryIndex + 1 < value.length) {
      final queryMatch = _fromActionUri(
        Uri(query: value.substring(queryIndex + 1)),
      );
      if (queryMatch != null) {
        return queryMatch;
      }
    }

    return _fromActionUri(Uri(query: value));
  }

  static AuthActionLink? _fromActionUri(Uri uri) {
    final mode = uri.queryParameters['mode'];
    final oobCode = uri.queryParameters['oobCode'];
    final parsedMode = _parseMode(mode);
    if (parsedMode == null || oobCode == null || oobCode.isEmpty) {
      return null;
    }

    return AuthActionLink(
      mode: parsedMode,
      oobCode: oobCode,
      continueUrl: uri.queryParameters['continueUrl'],
    );
  }

  static AuthActionLinkMode? _parseMode(String? mode) {
    switch (mode) {
      case 'resetPassword':
        return AuthActionLinkMode.resetPassword;
      case 'verifyEmail':
        return AuthActionLinkMode.verifyEmail;
      default:
        return null;
    }
  }
}