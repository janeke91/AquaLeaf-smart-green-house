import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'data/auth_repository.dart';
import 'firebase_options.dart';
import 'screens/alerts_screen.dart';
import 'screens/app_shell.dart';
import 'screens/login_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/common.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const AquaLeafApp());
}

class AquaLeafApp extends StatelessWidget {
  const AquaLeafApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AquaLeaf',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      scaffoldMessengerKey: messengerKey,
      initialRoute: '/',
      routes: {
        '/': (_) => const AuthGate(),
        '/home': (_) => const AppShell(),
        '/alerts': (_) => const AlertsScreen(),
      },
    );
  }
}

/// M1: decides what to show. Not signed in -> login. Signed in -> loads the
/// user's own greenhouse id from users/{uid} and opens the app.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  String? _uid;
  Future<void>? _loading;

  Widget _spinner() =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) return _spinner();
        final user = snap.data;
        if (user == null) {
          _uid = null;
          _loading = null;
          return const LoginScreen();
        }
        if (_uid != user.uid || _loading == null) {
          _uid = user.uid;
          _loading = const AuthRepository().loadGreenhouse(user);
        }
        return FutureBuilder<void>(
          future: _loading,
          builder: (context, f) {
            if (f.connectionState != ConnectionState.done) return _spinner();
            if (f.hasError) {
              WidgetsBinding.instance.addPostFrameCallback(
                  (_) => const AuthRepository().signOut());
              return const LoginScreen();
            }
            return const AppShell();
          },
        );
      },
    );
  }
}
