import 'package:firebase_auth/firebase_auth.dart';

/// Week 4 (M1) will connect this to the login screen.
class AuthRepository {
  const AuthRepository();

  Future<void> signIn(String email, String password) async {
    await FirebaseAuth.instance
        .signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> signOut() async {
    await FirebaseAuth.instance.signOut();
  }

  Future<void> sendPasswordReset(String email) =>
      FirebaseAuth.instance.sendPasswordResetEmail(email: email);
}
