import 'package:flutter/material.dart';

import '../data/alerts_repository.dart';
import '../data/models.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: StreamView<List<AlertItem>>(
            stream: AlertsRepository().watch(),
            builder: (context, items) => ListView(
              padding: EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                ScreenHeader(tr('Уведомления', 'Notifications'), onBack: () => Navigator.pop(context)),
                for (final a in items) _card(context, a),
                Padding(
                  padding: EdgeInsets.only(top: 18),
                  child: Center(
                      child: Text(tr('Больше уведомлений нет', 'No more notifications'),
                          style: TextStyle(color: kMuted, fontSize: 15))),
                ),
              ],
            ),
          ),
        ),
      );

  String _x(String s) {
    if (langCode == 'ru') return s;
    final en = langCode == 'en';
    final m = <String, String>{
      'Перегрев в теплице': en ? 'Greenhouse overheating' : 'Жылыжайдың қызып кетуі',
      'Влажность бассейна выше нормы': en ? 'Pool humidity above normal' : 'Бассейн ылғалдылығы нормадан жоғары',
      'Датчик pH откалиброван': en ? 'pH sensor calibrated' : 'pH сенсоры калибрленді',
      'выше порога': en ? 'above threshold' : 'шектен жоғары',
    };
    var r = s;
    m.forEach((k, v) => r = r.replaceAll(k, v));
    return r;
  }

  Widget _card(BuildContext context, AlertItem a) {
    final (bg, fg, icon) = switch (a.severity) {
      'critical' => (kDangerBg, kDanger, Icons.warning_amber_rounded),
      'warning' => (kWarningBg, kWarning, Icons.water_drop_outlined),
      _ => (kOkBg, kLime, Icons.check),
    };
    // message format "Title: details" (info alerts have only a title)
    final i = a.message.indexOf(': ');
    final title = _x(i > 0 ? a.message.substring(0, i) : a.message);
    final details = i > 0 ? _x(a.message.substring(i + 2)) : null;
    final when = a.ts == null ? '' : ago(a.ts!);
    final sub = a.severity == 'info'
        ? tr('Бассейн · $when', 'Pool · $when', 'Бассейн · $when')
        : '${details ?? ''} · $when';

    String? action;
    int tab = 0;
    if (a.type == 'overheat') {
      action = tr('Открыть окно', 'Open window');
      tab = 2;
    } else if (a.type == 'humidity_high') {
      action = tr('Посмотреть бассейн', 'View pool');
      tab = 12;
    }

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(22)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 46,
          height: 46,
          decoration:
              BoxDecoration(color: fg, borderRadius: BorderRadius.circular(14)),
          child: Icon(icon, color: Colors.black),
        ),
        SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title,
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: a.severity == 'info' ? Colors.white : fg)),
            SizedBox(height: 4),
            Text(sub, style: TextStyle(color: kMuted, fontSize: 14, height: 1.3)),
            if (action != null) ...[
              SizedBox(height: 10),
              GestureDetector(
                onTap: () => Navigator.pushNamedAndRemoveUntil(
                    context, '/home', (r) => false,
                    arguments: tab),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  decoration: BoxDecoration(
                      color: fg, borderRadius: BorderRadius.circular(12)),
                  child: Text(action,
                      style: TextStyle(
                          color: Colors.black, fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ]),
        ),
      ]),
    );
  }
}
