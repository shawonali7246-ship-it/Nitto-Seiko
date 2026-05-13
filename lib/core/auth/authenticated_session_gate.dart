import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../controller/auth_controller.dart';
import 'session_local_data.dart';

class AuthenticatedSessionGate extends StatefulWidget {
  const AuthenticatedSessionGate({
    super.key,
    required this.user,
    required this.child,
  });

  final User user;
  final Widget child;

  @override
  State<AuthenticatedSessionGate> createState() =>
      _AuthenticatedSessionGateState();
}

class _AuthenticatedSessionGateState extends State<AuthenticatedSessionGate>
    with WidgetsBindingObserver {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _userDocSub;
  bool _signingOut = false;
  bool _forceSignOutInProgress = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startMonitoring();
  }

  @override
  void didUpdateWidget(covariant AuthenticatedSessionGate oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user.uid != widget.user.uid) {
      _userDocSub?.cancel();
      _signingOut = false;
      _startMonitoring();
    }
  }

  void _startMonitoring() {
    _listenToUserDocument(widget.user.uid);
    unawaited(_verifyCurrentUserStillExists());
  }

  void _listenToUserDocument(String uid) {
    _userDocSub?.cancel();
    _userDocSub = _db
        .collection('users')
        .doc(uid)
        .snapshots()
        .listen(
          (snapshot) async {
            if (snapshot.exists) return;
            await _handleUnavailableUserDocument(uid);
          },
          onError: (Object error) async {
            if (_shouldSignOutForFirestoreError(error)) {
              await _handleUnavailableUserDocument(uid);
            }
          },
        );
  }

  bool _shouldSignOutForFirestoreError(Object error) {
    if (error is! FirebaseException) return false;
    return error.code == 'permission-denied' || error.code == 'unauthenticated';
  }

  bool _shouldSignOutForAuthError(String code) {
    switch (code) {
      case 'user-not-found':
      case 'user-disabled':
      case 'invalid-user-token':
      case 'user-token-expired':
        return true;
      default:
        return false;
    }
  }

  Future<void> _verifyCurrentUserStillExists() async {
    if (_signingOut) return;

    final currentUser = _auth.currentUser;
    if (currentUser == null || currentUser.uid != widget.user.uid) return;

    try {
      await currentUser.reload();
      if (_auth.currentUser != null) return;
      await _forceSignOut(widget.user.uid);
    } on FirebaseAuthException catch (e) {
      if (_shouldSignOutForAuthError(e.code)) {
        await _forceSignOut(widget.user.uid);
      }
    }
  }

  Future<void> _handleUnavailableUserDocument(String uid) async {
    if (_signingOut) return;
    _setSigningOut(true);

    try {
      if (await SessionLocalData.isAccountDeletionInProgress()) {
        await _waitForDeletionFlowToFinish(uid);
        return;
      }

      final currentUser = _auth.currentUser;
      if (currentUser == null || currentUser.uid != uid) {
        await _forceSignOut(uid);
        return;
      }

      try {
        await currentUser.reload();
      } on FirebaseAuthException catch (e) {
        if (_shouldSignOutForAuthError(e.code)) {
          await _forceSignOut(uid);
          return;
        }
      }

      final refreshedUser = _auth.currentUser;
      if (refreshedUser == null || refreshedUser.uid != uid) {
        await _forceSignOut(uid);
        return;
      }

      final canReadUserDocNow = await _canReadUserDocument(uid);
      if (canReadUserDocNow == true) {
        _setSigningOut(false);
        return;
      }

      await Future<void>.delayed(const Duration(milliseconds: 600));

      if (await SessionLocalData.isAccountDeletionInProgress()) {
        await _waitForDeletionFlowToFinish(uid);
        return;
      }

      final canReadUserDocAfterRetry = await _canReadUserDocument(uid);
      if (canReadUserDocAfterRetry == true) {
        _setSigningOut(false);
        return;
      }

      if (canReadUserDocAfterRetry == false) {
        await _forceSignOut(uid);
        return;
      }
    } catch (_) {
      // Leave the current session intact on unknown transient failures.
    }

    _setSigningOut(false);
  }

  Future<bool?> _canReadUserDocument(String uid) async {
    try {
      final snapshot = await _db.collection('users').doc(uid).get();
      return snapshot.exists;
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied' || e.code == 'unauthenticated') {
        return false;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> _waitForDeletionFlowToFinish(String uid) async {
    for (var i = 0; i < 20; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 250));

      if (!await SessionLocalData.isAccountDeletionInProgress()) {
        final currentUser = _auth.currentUser;
        if (currentUser == null || currentUser.uid != uid) {
          _setSigningOut(false);
          return;
        }

        final userDocState = await _canReadUserDocument(uid);
        if (userDocState == true) {
          _setSigningOut(false);
          return;
        }

        await _forceSignOut(uid);
        return;
      }
    }

    final currentUser = _auth.currentUser;
    if (currentUser == null || currentUser.uid != uid) {
      _setSigningOut(false);
      return;
    }

    await _forceSignOut(uid);
  }

  void _setSigningOut(bool value) {
    if (_signingOut == value) return;
    if (mounted) {
      setState(() => _signingOut = value);
    } else {
      _signingOut = value;
    }
  }

  Future<void> _forceSignOut(String uid) async {
    if (_forceSignOutInProgress) return;
    _forceSignOutInProgress = true;
    _setSigningOut(true);

    try {
      await AuthController().signOut();
    } catch (_) {}

    try {
      await SessionLocalData.clearLocalSessionData(uid);
    } finally {
      _setSigningOut(false);
      _forceSignOutInProgress = false;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_verifyCurrentUserStillExists());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _userDocSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_signingOut) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return widget.child;
  }
}
