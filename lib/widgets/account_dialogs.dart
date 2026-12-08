import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../data/auth_repository.dart';
import '../theme/app_theme.dart';
import 'common.dart';

/// Profile sheet opened from the round person button on Home.
void showProfile(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: kCard,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) => ValueListenableBuilder<bool>(
      valueListenable: isRu,
      builder: (_, __, ___) => Padding(
        padding: EdgeInsets.fromLTRB(24, 16, 24, 28 + MediaQuery.of(ctx).viewPadding.bottom),
        child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: kBorder, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 20),
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
                color: Color(0xFF282828), shape: BoxShape.circle),
            child: const Icon(Icons.person_outline, size: 36),
          ),
          const SizedBox(height: 12),
          Text(_who(),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(_email(), style: const TextStyle(color: kMuted)),
          const SizedBox(height: 18),
          _row(tr('Теплица', 'Greenhouse'),
              tr('Атырау, Теплица №1', 'Atyrau, Greenhouse #1')),
          const Divider(color: Color(0xFF2E2E2E)),
          Row(children: [
            Expanded(
                child: Text(tr('Язык', 'Language'),
                    style: const TextStyle(color: kMuted))),
            _lang('RU', langCode == 'ru', () => setLang('ru')),
            const SizedBox(width: 8),
            _lang('EN', langCode == 'en', () => setLang('en')),
            SizedBox(width: 8),
            _lang('KZ', langCode == 'kk', () => setLang('kk')),
          ]),
          const SizedBox(height: 22),
          GestureDetector(
            onTap: () async {
              try {
                await const AuthRepository().signOut();
              } catch (_) {}
              if (ctx.mounted) {
                Navigator.pushNamedAndRemoveUntil(ctx, '/', (r) => false);
              }
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                  color: kDangerBg, borderRadius: BorderRadius.circular(999)),
              alignment: Alignment.center,
              child: Text(tr('Выйти', 'Sign out'),
                  style: const TextStyle(
                      color: kDanger, fontWeight: FontWeight.w700)),
            ),
          ),
        ])),
      ),
    ),
  );
}

Widget _row(String a, String b) => Row(children: [
      Expanded(child: Text(a, style: const TextStyle(color: kMuted))),
      Text(b, style: const TextStyle(fontWeight: FontWeight.w600)),
    ]);

Widget _lang(String t, bool on, VoidCallback tap) => GestureDetector(
      onTap: tap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
            color: on ? kLime : const Color(0xFF282828),
            borderRadius: BorderRadius.circular(10)),
        child: Text(t,
            style: TextStyle(
                fontWeight: FontWeight.w700,
                color: on ? Colors.black : kMuted)),
      ),
    );

/// "Forgot password?" dialog: sends a Firebase password-reset email.
void showForgotPassword(BuildContext context) {
  final messenger = ScaffoldMessenger.of(context);
  final c = TextEditingController(text: 'aigerim@aqualeaf.test');
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: kCard,
      title: Text(tr('Восстановление пароля', 'Password recovery')),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(
            tr('Мы отправим ссылку для сброса пароля на вашу почту.',
                'We will send a password reset link to your email.'),
            style: const TextStyle(color: kMuted)),
        const SizedBox(height: 12),
        TextField(
          controller: c,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(hintText: 'Email'),
        ),
      ]),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(tr('Отмена', 'Cancel'))),
        TextButton(
          onPressed: () async {
            final email = c.text.trim();
            Navigator.pop(ctx);
            String msg;
            try {
              await const AuthRepository().sendPasswordReset(email);
              msg = tr('Ссылка отправлена на $email', 'Link sent to $email', 'Сілтеме $email мекенжайына жіберілді');
            } on FirebaseAuthException catch (e) {
              msg = switch (e.code) {
                'user-not-found' => tr('Пользователь не найден', 'User not found'),
                'invalid-email' => tr('Неверный email', 'Invalid email'),
                _ => e.message ?? e.code,
              };
            } catch (e) {
              msg = tr('Нет связи', 'No connection');
            }
            messenger.showSnackBar(SnackBar(content: Text(msg)));
          },
          child: Text(tr('Отправить', 'Send'),
              style: const TextStyle(color: kLime)),
        ),
      ],
    ),
  );
}


/// Placeholder for the future AI assistant.
void showAssistant(BuildContext context) {
  showModalBottomSheet(
    context: context,
    backgroundColor: kCard,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) => Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Center(
          child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: kBorder, borderRadius: BorderRadius.circular(2))),
        ),
        const SizedBox(height: 20),
        Row(children: [
          const Icon(Icons.auto_awesome, color: kLime),
          const SizedBox(width: 10),
          Expanded(
              child: Text(tr('AI-ассистент AquaLeaf', 'AquaLeaf AI assistant', 'AquaLeaf AI-көмекшісі'),
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700))),
          OkChip(tr('скоро', 'soon', 'жақында'), ok: false),
        ]),
        const SizedBox(height: 12),
        Text(
            tr('Задайте вопрос о теплице и бассейне, а ассистент ответит по вашим данным. Функция в разработке.',
                'Ask about your greenhouse and pool and the assistant will answer from your data. In development.',
                'Жылыжай мен бассейн туралы сұраңыз, көмекші деректеріңіз бойынша жауап береді. Әзірленуде.'),
            style: const TextStyle(color: kMuted, height: 1.35)),
        const SizedBox(height: 16),
        for (final q in [
          tr('Когда лучше поливать?', 'When is the best time to water?', 'Қашан суарған дұрыс?'),
          tr('Почему вырос pH в бассейне?', 'Why did the pool pH go up?', 'Бассейнде pH неге көтерілді?'),
          tr('Как снизить расход воды?', 'How can I use less water?', 'Су шығынын қалай азайтуға болады?'),
        ])
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
                color: const Color(0xFF282828), borderRadius: BorderRadius.circular(14)),
            child: Text(q, style: const TextStyle(color: kMuted)),
          ),
      ]),
    ),
  );
}


String _email() => FirebaseAuth.instance.currentUser?.email ?? '';
String _who() {
  final n = _email().split('@').first;
  return n.isEmpty ? '—' : n[0].toUpperCase() + n.substring(1);
}
