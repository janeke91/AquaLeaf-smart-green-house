import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'refs.dart';

/// M1: sign in / sign out and "which greenhouse is mine".
class AuthRepository {
  const AuthRepository();

  /// `login` can be a full email or a short login such as "aigerim"
  /// (then "@aqualeaf.test" is added).
  Future<void> signIn(String login, String password) async {
    final l = login.trim();
    final email = l.contains('@') ? l : '$l@aqualeaf.test';
    final cred = await FirebaseAuth.instance
        .signInWithEmailAndPassword(email: email, password: password);
    try {
      await loadGreenhouse(cred.user!);
    } catch (_) {
      await FirebaseAuth.instance.signOut();
      throw FirebaseAuthException(code: 'no-greenhouse');
    }
  }

  /// Reads users/{uid}.greenhouseId. Security Rules allow a user to read only
  /// their own users/{uid} document and their own greenhouse.
  Future<void> loadGreenhouse(User user) async {
    final d = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
    final id = d.data()?['greenhouseId'];
    if (id is! String || id.isEmpty) throw StateError('no greenhouse for this user');
    kGreenhouseId = id;
  }

  Future<void> signOut() async {
    await FirebaseAuth.instance.signOut();
  }

  Future<void> sendPasswordReset(String email) =>
      FirebaseAuth.instance.sendPasswordResetEmail(email: email);
}
