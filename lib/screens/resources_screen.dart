import 'dart:async';
import 'package:flutter/material.dart';

import '../data/history_repository.dart';
import '../data/models.dart';
import '../data/settings_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/account_dialogs.dart';
import '../widgets/common.dart';

/// "Resources" tab: usage, estimated monthly bill and savings, all computed
/// from the history in Firestore and the tariffs in settings.
class ResourcesScreen extends StatefulWidget {
  const ResourcesScreen({super.key});
  @override
  State<ResourcesScreen> createState() => _ResourcesScreenState();
}

class _ResourcesScreenState extends State<ResourcesScreen> {
  final Stream<List<HistoryPoint>> _stream = HistoryRepository().watchAll();

  // Automation saves about 18% water and 12% energy compared with manual mode.
  static const _waterSaving = 0.18;
  static const _energySaving = 0.12;

  String _fmt(double v) {
    final s = v.round().toString();
    final b = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write(' ');
      b.write(s[i]);
    }
    return b.toString();
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<List<HistoryPoint>>(
        stream: _stream,
        builder: (context, snap) {
          if (snap.hasError) return NoConnection();
          if (!snap.hasData) return Center(child: CircularProgressIndicator());
          return StreamView<Thresholds>(
            stream: SettingsRepository().watchThresholds(),
            builder: (context, t) => _body(context, snap.data!, t),
          );
        },
      );

  Widget _body(BuildContext context, List<HistoryPoint> all, Thresholds t) {
    final last = all.isEmpty ? DateTime.now() : all.last.ts;
    final week = all.where((p) => p.ts.isAfter(last.subtract(Duration(days: 7)))).toList();
    final month = all.where((p) => p.ts.isAfter(last.subtract(Duration(days: 28)))).toList();
    double sumW(List<HistoryPoint> l) => l.fold(0.0, (a, p) => a + p.waterUsedL);
    double sumE(List<HistoryPoint> l) => l.fold(0.0, (a, p) => a + p.energyKwh);

    final wWeek = sumW(week);
    final eWeek = sumE(week);
    final savedL = wWeek * _waterSaving / (1 - _waterSaving);
    final savedKwh = eWeek * _energySaving / (1 - _energySaving);
    final savedMoney = savedKwh * t.energyTariff;

    final m3 = sumW(month) / 1000;
    final kwh = sumE(month);
    final costW = m3 * t.waterTariff;
    final costE = kwh * t.energyTariff;
    final total = costW + costE;
    final perDay = total / 28;

    // spent since the 1st of the month (grows with every new reading)
    final monthStart = DateTime(last.year, last.month, 1);
    final cur = all.where((p) => !p.ts.isBefore(monthStart)).toList();
    final soW = sumW(cur) / 1000;
    final soE = sumE(cur);
    final soCost = soW * t.waterTariff + soE * t.energyTariff;
    final elapsedDays = (last.difference(monthStart).inMinutes / 1440).clamp(0.5, 31.0).toDouble();
    final daysInMonth = DateTime(last.year, last.month + 1, 0).day;
    final forecast = soCost / elapsedDays * daysInMonth;
    String two(int v) => v.toString().padLeft(2, '0');
    final updated = '${two(last.hour)}:${two(last.minute)}';

    return ListView(
      padding: EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Padding(
          padding: EdgeInsets.only(top: 4, bottom: 4),
          child: Text(tr('Ресурсы', 'Resources', 'Ресурстар'),
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800)),
        ),
        Padding(
          padding: EdgeInsets.only(bottom: 16),
          child: Text(
              tr('Расход, счёт за месяц и экономия от автоматики',
                  'Usage, monthly bill and savings from automation',
                  'Шығын, айлық шот және автоматика үнемдеуі'),
              style: TextStyle(color: kMuted, fontSize: 15, height: 1.35)),
        ),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
              child: _big(Icons.water_drop_outlined, kBlue, tr('Вода', 'Water', 'Су'),
                  '${_fmt(savedL)} ${tr('л', 'L', 'л')}',
                  tr('сэкономлено за неделю', 'saved this week', 'апта ішінде үнемделді'))),
          SizedBox(width: 12),
          Expanded(
              child: _big(Icons.bolt, kLime, tr('Энергия', 'Energy', 'Энергия'),
                  '${_fmt(savedMoney)} ₸',
                  tr('сэкономлено за неделю', 'saved this week', 'апта ішінде үнемделді'))),
        ]),
        SizedBox(height: 12),
        // ---- spent so far this month (live)
        AppCard(
          padding: EdgeInsets.fromLTRB(20, 18, 20, 18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                  child: Text(tr('Потрачено с 1-го числа', 'Spent since the 1st', '1-ші күннен бері жұмсалды'),
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700))),
              Icon(Icons.circle, color: kLime, size: 8),
              SizedBox(width: 6),
              Text(tr('обновлено $updated', 'updated $updated', 'жаңартылды $updated'),
                  style: TextStyle(color: kMuted, fontSize: 12)),
            ]),
            SizedBox(height: 6),
            Text('${_fmt(soCost)} ₸', style: TextStyle(fontSize: 34, fontWeight: FontWeight.w700)),
            SizedBox(height: 6),
            Text(
                '${soW.toStringAsFixed(2)} ${tr('м³ воды', 'm³ water')} · ${_fmt(soE)} ${tr('кВт·ч', 'kWh')}',
                style: TextStyle(color: kMuted, fontSize: 14)),
            SizedBox(height: 10),
            Text(
                tr('К концу месяца ≈ ${_fmt(forecast)} ₸', 'By month end ≈ ${_fmt(forecast)} ₸', 'Ай соңына дейін ≈ ${_fmt(forecast)} ₸'),
                style: TextStyle(color: kLime, fontWeight: FontWeight.w700, fontSize: 14)),
          ]),
        ),
        // ---- monthly bill
        AppCard(
          padding: EdgeInsets.fromLTRB(20, 18, 20, 18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tr('Счёт за месяц (оценка)', 'Monthly bill (estimate)', 'Айлық шот (болжам)'),
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            SizedBox(height: 6),
            Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
              Text('${_fmt(total)} ₸',
                  style: TextStyle(fontSize: 34, fontWeight: FontWeight.w700)),
              SizedBox(width: 8),
              Text(tr('≈ ${_fmt(perDay)} ₸ в день', '≈ ${_fmt(perDay)} ₸ per day', 'күніне ≈ ${_fmt(perDay)} ₸'),
                  style: TextStyle(color: kLime, fontWeight: FontWeight.w700, fontSize: 13)),
            ]),
            SizedBox(height: 16),
            _billRow(Icons.water_drop_outlined, kBlue, tr('Вода', 'Water', 'Су'),
                '${m3.toStringAsFixed(1)} ${tr('м³', 'm³')} × ${_fmt(t.waterTariff)} ₸', costW, total),
            SizedBox(height: 14),
            _billRow(Icons.bolt, kLime, tr('Электричество', 'Electricity', 'Электр'),
                '${_fmt(kwh)} ${tr('кВт·ч', 'kWh')} × ${_fmt(t.energyTariff)} ₸', costE, total),
            SizedBox(height: 14),
            Text(
                tr('Последние 4 недели. Тарифы можно изменить в «Настройках».',
                    'Last 4 weeks. You can change the tariffs in Settings.',
                    'Соңғы 4 апта. Тарифтерді «Баптаулардан» өзгертуге болады.'),
                style: TextStyle(color: kMuted, fontSize: 13)),
          ]),
        ),
        // ---- with vs without automation
        AppCard(
          padding: EdgeInsets.fromLTRB(20, 18, 20, 18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tr('С AquaLeaf и без автоматики (неделя)', 'With AquaLeaf vs manual (week)', 'AquaLeaf-пен және қолмен (апта)'),
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            SizedBox(height: 16),
            _compare(tr('Вода', 'Water', 'Су'), wWeek + savedL, wWeek, tr('л', 'L', 'л'), kBlue),
            SizedBox(height: 16),
            _compare(tr('Энергия', 'Energy', 'Энергия'), eWeek + savedKwh, eWeek, tr('кВт·ч', 'kWh'), kLime),
          ]),
        ),
        Appear(
          index: 1,
          child: GestureDetector(
            onTap: () => showAssistant(context),
            child: GlowCard(
              tint: kLime,
              mark: Icons.auto_awesome,
              padding: EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Icon(Icons.auto_awesome, color: kLime),
                  SizedBox(width: 10),
                  Expanded(
                      child: Text(tr('AI-ассистент', 'AI assistant', 'AI-көмекші'),
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
                  OkChip(tr('скоро', 'soon', 'жақында'), ok: false),
                ]),
                SizedBox(height: 10),
                Text(
                    tr('Подскажет, когда поливать и как сэкономить воду и энергию именно в вашей теплице.',
                        'Will suggest when to water and how to save water and energy in your greenhouse.',
                        'Жылыжайыңызда қашан суару керегін және су мен энергияны қалай үнемдеуді айтады.'),
                    style: TextStyle(color: kMuted, fontSize: 14, height: 1.35)),
              ]),
            ),
          ),
        ),
      ],
    );
  }

  Widget _big(IconData icon, Color c, String label, String value, String sub) => Appear(
        index: 1,
        child: GlowCard(
          tint: c,
          mark: icon,
          height: 150,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(icon, color: c, size: 22),
            Spacer(),
            Text(label, style: TextStyle(color: kMuted, fontSize: 15)),
            SizedBox(height: 2),
            Text(value, style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
            SizedBox(height: 2),
            Text(sub, style: TextStyle(color: kLime, fontSize: 12, fontWeight: FontWeight.w700)),
          ]),
        ),
      );

  Widget _billRow(IconData icon, Color c, String name, String calc, double cost, double total) =>
      Column(children: [
        Row(children: [
          Icon(icon, color: c, size: 18),
          SizedBox(width: 8),
          Expanded(child: Text(name, style: TextStyle(fontSize: 16))),
          Text('${_fmt(cost)} ₸', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        ]),
        SizedBox(height: 6),
        Row(children: [
          Expanded(child: Text(calc, style: TextStyle(color: kMuted, fontSize: 13))),
        ]),
        SizedBox(height: 6),
        _bar(total <= 0 ? 0 : cost / total, c),
      ]);

  Widget _compare(String name, double manual, double auto, String unit, Color c) {
    return Column(children: [
      Row(children: [
        Expanded(child: Text(name, style: TextStyle(color: kMuted, fontSize: 16))),
        Text('${_fmt(auto)} $unit', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
      ]),
      SizedBox(height: 8),
      Row(children: [
        SizedBox(width: 88, child: Text(tr('Вручную', 'Manual', 'Қолмен'), style: TextStyle(color: kMuted, fontSize: 12))),
        Expanded(child: _bar(1, Color(0xFF555555))),
        SizedBox(width: 8),
        SizedBox(width: 64, child: Text(_fmt(manual), textAlign: TextAlign.right, style: TextStyle(color: kMuted, fontSize: 12))),
      ]),
      SizedBox(height: 6),
      Row(children: [
        SizedBox(width: 88, child: Text('AquaLeaf', style: TextStyle(fontSize: 12))),
        Expanded(child: _bar(manual <= 0 ? 0 : auto / manual, c)),
        SizedBox(width: 8),
        SizedBox(width: 64, child: Text(_fmt(auto), textAlign: TextAlign.right, style: TextStyle(fontSize: 12))),
      ]),
    ]);
  }

  Widget _bar(double f, Color c) => ClipRRect(
        borderRadius: BorderRadius.circular(999),
        child: Stack(children: [
          Container(height: 8, color: Color(0xFF333333)),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: f.clamp(0.0, 1.0).toDouble()),
            duration: Duration(milliseconds: 800),
            curve: Curves.easeOutCubic,
            builder: (_, v, __) =>
                FractionallySizedBox(widthFactor: v, child: Container(height: 8, color: c)),
          ),
        ]),
      );
}
