import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../data/auth_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/account_dialogs.dart';
import '../widgets/common.dart';

/// M1: real login. The app switches to the home screen by itself
/// (see AuthGate in main.dart) as soon as Firebase reports a signed-in user.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _login = TextEditingController();
  final _pass = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _login.dispose();
    _pass.dispose();
    super.dispose();
  }

  String _message(String code) {
    switch (code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
      case 'invalid-email':
        return tr('Неверный логин или пароль', 'Wrong login or password', 'Логин немесе құпия сөз қате');
      case 'too-many-requests':
        return tr('Слишком много попыток. Попробуйте позже', 'Too many attempts. Try again later', 'Тым көп әрекет. Кейінірек қайталаңыз');
      case 'network-request-failed':
        return tr('Нет связи с сервером', 'No connection to the server', 'Серверге қосылу жоқ');
      case 'no-greenhouse':
        return tr('Для этого аккаунта не назначена теплица', 'No greenhouse is assigned to this account', 'Бұл аккаунтқа жылыжай тағайындалмаған');
      default:
        return tr('Не удалось войти', 'Could not sign in', 'Кіру мүмкін болмады');
    }
  }

  Future<void> _submit() async {
    if (_busy) return;
    if (_login.text.trim().isEmpty || _pass.text.isEmpty) {
      setState(() => _error = tr('Введите логин и пароль', 'Enter login and password', 'Логин мен құпия сөзді енгізіңіз'));
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await const AuthRepository().signIn(_login.text, _pass.text);
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() => _error = _message(e.code));
    } catch (_) {
      if (mounted) setState(() => _error = _message('other'));
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 22),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight),
              child: IntrinsicHeight(
                child: Column(children: [
                  Spacer(flex: 3),
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Color(0xFF2C5560)),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFF1B3A42), Color(0xFF24626E)],
                      ),
                    ),
                    child: Icon(Icons.eco, size: 44, color: Color(0xFF9BE58A)),
                  ),
                  SizedBox(height: 18),
                  Text('AquaLeaf',
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
                  SizedBox(height: 10),
                  Text(tr('Теплица и бассейн — под одним контролем', 'Greenhouse and pool — under one control'),
                      textAlign: TextAlign.center,
                      style: TextStyle(color: kMuted, fontSize: 15)),
                  SizedBox(height: 26),
                  _label(tr('Логин', 'Login')),
                  _field(_login, tr('Введите логин', 'Enter your login', 'Логинді енгізіңіз'), false),
                  SizedBox(height: 14),
                  _label(tr('Пароль', 'Password')),
                  _field(_pass, tr('Введите пароль', 'Enter your password', 'Құпия сөзді енгізіңіз'), true),
                  if (_error != null) ...[
                    SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                          color: kDangerBg, borderRadius: BorderRadius.circular(14)),
                      child: Text(_error!,
                          style: TextStyle(color: kDanger, fontWeight: FontWeight.w600)),
                    ),
                  ],
                  SizedBox(height: 22),
                  GestureDetector(
                    onTap: _submit,
                    child: Container(
                      width: double.infinity,
                      height: 54,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        gradient: LinearGradient(
                            colors: [Color(0xFF72B06A), Color(0xFF3F9468)]),
                        boxShadow: [
                          BoxShadow(color: Color(0x3372B06A), blurRadius: 24, offset: Offset(0, 10))
                        ],
                      ),
                      child: _busy
                          ? SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white))
                          : Text(tr('Войти', 'Sign in'),
                              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                    ),
                  ),
                  SizedBox(height: 18),
                  GestureDetector(
                    onTap: () => showForgotPassword(context),
                    child: Text(tr('Забыли пароль?', 'Forgot password?'),
                        style: TextStyle(color: kBlue, fontWeight: FontWeight.w600)),
                  ),
                  Spacer(flex: 4),
                  Padding(
                    padding: EdgeInsets.only(bottom: 16, top: 16),
                    child: Text(
                      tr('Доступ только к своей теплице — данные видит только владелец аккаунта', 'Access to your own greenhouse only — data is visible only to the account owner'),
                      textAlign: TextAlign.center,
                      style: TextStyle(color: kMuted, fontSize: 13),
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(String t) => Align(
        alignment: Alignment.centerLeft,
        child: Padding(
          padding: EdgeInsets.only(bottom: 8, left: 2),
          child: Text(t,
              style: TextStyle(color: kMuted, fontWeight: FontWeight.w600)),
        ),
      );

  Widget _field(TextEditingController c, String hint, bool obscure) => SizedBox(
        height: 54,
        child: TextField(
          controller: c,
          obscureText: obscure,
          autocorrect: false,
          enableSuggestions: false,
          autofillHints: const <String>[],
          onChanged: (_) {
            if (_error != null) setState(() => _error = null);
          },
          keyboardType: obscure ? TextInputType.text : TextInputType.emailAddress,
          textInputAction: obscure ? TextInputAction.done : TextInputAction.next,
          onSubmitted: obscure ? (_) => _submit() : null,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Color(0xFF6B6B6B)),
            filled: true,
            fillColor: kField,
            contentPadding: EdgeInsets.symmetric(horizontal: 18),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: kBorder)),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: kBorder)),
          ),
        ),
      );
}
