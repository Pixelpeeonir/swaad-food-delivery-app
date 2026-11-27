import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';

/// Har method String? deta hai: null = sab theek, warna error ka message.
class AuthProvider extends ChangeNotifier {
  final AuthService _service = AuthService();
  StreamSubscription<User?>? _sub;

  User? _user;
  bool _isReady =
      false; // Firebase ne pehli baar bata diya ki login hai ya nahi
  bool _isLoading = false;

  AuthProvider() {
    _sub = _service.authChanges.listen((user) {
      _user = user;
      _isReady = true;
      notifyListeners();
    });
  }

  User? get user => _user;
  bool get isReady => _isReady;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _user != null;

  Future<String?> signUp({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) {
    return _run(
      () => _service.signUp(
        name: name,
        email: email,
        phone: phone,
        password: password,
      ),
    );
  }

  Future<String?> signIn(String email, String password) {
    return _run(() => _service.signIn(email: email, password: password));
  }

  Future<String?> resetPassword(String email) {
    return _run(() => _service.sendResetEmail(email));
  }

  Future<void> signOut() async {
    await _service.signOut();
  }

  Future<String?> _run(Future<void> Function() action) async {
    _isLoading = true;
    notifyListeners();
    try {
      await action();
      return null;
    } on FirebaseAuthException catch (e) {
      return AuthService.friendlyError(e);
    } catch (_) {
      return 'Kuch gadbad ho gayi. Dobara try karo.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

