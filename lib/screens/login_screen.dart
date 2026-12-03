import '../widgets/common.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/account_dialogs.dart';

/// Week 3: navigation only. Week 4 (M1) connects AuthRepository.signIn.
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 22),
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
            _field('aigerim', false),
            SizedBox(height: 14),
            _label(tr('Пароль', 'Password')),
            _field('••••••••', true),
            SizedBox(height: 22),
            GestureDetector(
              onTap: () => Navigator.pushReplacementNamed(context, '/home'),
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
                child: Text(tr('Войти', 'Sign in'),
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
              padding: EdgeInsets.only(bottom: 16),
              child: Text(
                tr('Доступ только к своей теплице — данные видит только владелец аккаунта', 'Access to your own greenhouse only — data is visible only to the account owner'),
                textAlign: TextAlign.center,
                style: TextStyle(color: kMuted, fontSize: 13),
              ),
            ),
          ]),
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

  Widget _field(String hint, bool obscure) => SizedBox(
        height: 54,
        child: TextField(
          obscureText: obscure,
          decoration: InputDecoration(
            hintText: hint,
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
