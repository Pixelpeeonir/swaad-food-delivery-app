import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Firebase Auth + users collection ka kaam yahan hota hai.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Login/logout hone par ye stream khud update deti hai.
  Stream<User?> get authChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  /// Naya account banao aur profile Firestore mein save karo.
  Future<void> signUp({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = cred.user;
    if (user == null) return;

    await user.updateDisplayName(name.trim());

    await _db.collection('users').doc(user.uid).set({
      'name': name.trim(),
      'email': email.trim(),
      'phone': phone.trim(),
      'role': 'user',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> signIn({required String email, required String password}) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> sendResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// Firebase ke English errors ko simple Hinglish mein badalta hai.
  static String friendlyError(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'Ye email pehle se registered hai. Login karo.';
      case 'invalid-email':
        return 'Email sahi format mein nahi hai.';
      case 'weak-password':
        return 'Password kam se kam 6 characters ka rakho.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email ya password galat hai.';
      case 'user-disabled':
        return 'Ye account band kar diya gaya hai.';
      case 'too-many-requests':
        return 'Bahut zyada koshish ho gayi. Thodi der baad try karo.';
      case 'network-request-failed':
        return 'Internet check karo aur dobara try karo.';
      default:
        return 'Kuch gadbad ho gayi (${e.code}). Dobara try karo.';
    }
  }
}
