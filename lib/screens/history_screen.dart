import 'package:flutter/material.dart';

import '../data/alerts_repository.dart';
import '../data/history_repository.dart';
import '../data/models.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'app_shell.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late Future<List<HistoryPoint>> _future = const HistoryRepository().loadAll();
  int _soilRange = 1; // 0 day, 1 week, 2 month
  int _tempRange = 1;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<HistoryPoint>>(
      future: _future,
      builder: (context, snap) {
        if (snap.hasError) return const NoConnection();
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final all = snap.data!;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            ScreenHeader(tr('История и отчёты', 'History and reports'),
                onBack: () => AppShell.goTo(context, 0), center: true, menu: true),
            Appear(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                    color: kHeroBg, borderRadius: BorderRadius.circular(24)),
                child: Row(children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(tr('Обновление данных', 'Data refresh'),
                            style: const TextStyle(
                                fontSize: 17, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 6),
                        Text(
                            tr('Данные обновляются автоматически каждые 30 секунд',
                                'Data refreshes automatically every 30 seconds'),
                            style: const TextStyle(
                                color: kMuted, fontSize: 14, height: 1.3)),
                        const SizedBox(height: 14),
                        Pressable(
                          child: GestureDetector(
                            onTap: () => setState(() =>
                                _future = const HistoryRepository().loadAll()),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 18, vertical: 10),
                              decoration: BoxDecoration(
                                  color: kLime,
                                  borderRadius: BorderRadius.circular(14)),
                              child: Text(tr('Обновить сейчас', 'Refresh now'),
                                  style: const TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.w700)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.spa_outlined, color: kLime, size: 48),
                ]),
              ),
            ),
            StreamView<List<AlertItem>>(
              stream: const AlertsRepository().watch(),
              builder: (context, alerts) {
                final active = alerts.where((a) => a.isActive).length;
                return Column(children: [
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(
                        child: _stat(Icons.water_drop_outlined, kLime, '3',
                            tr('Всего зон', 'Total zones'),
                            tr('↑ 1 к прошлому сезону', '↑ 1 vs last season'), kLime)),
                    const SizedBox(width: 12),
                    Expanded(
                        child: _stat(Icons.grass, kBlue, tr('1 240 л', '1,240 L'),
                            tr('Расход воды сегодня', 'Water use today'),
                            tr('↓ 18% ко вчера', '↓ 18% vs yesterday'), kLime)),
                  ]),
                  const SizedBox(height: 12),
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(
                        child: _stat(Icons.check, kLime, '87 / 100',
                            tr('Индекс здоровья растений', 'Plant health index'),
                            tr('↑ 6.3% — хорошее состояние', '↑ 6.3% — good condition'),
                            kLime)),
                    const SizedBox(width: 12),
                    Expanded(
                        child: _stat(Icons.notifications_none, kWarning, '$active',
                            tr('Активные тревоги', 'Active alerts'),
                            tr('↓ 25% ко вчера', '↓ 25% vs yesterday'), kDanger)),
                  ]),
                ]);
              },
            ),
            const SizedBox(height: 12),
            _chartCard(
                tr('Влажность почвы', 'Soil moisture'), all, (p) => p.soilMoisture,
                '%', _soilRange, (v) => setState(() => _soilRange = v),
                bad: (v) => v < 30, axisMax: 100, axisTitle: tr('Влажность, %', 'Humidity, %')),
            _chartCard(
                tr('Температура воздуха', 'Air temperature'), all, (p) => p.airTemp,
                '°', _tempRange, (v) => setState(() => _tempRange = v),
                bad: (v) => v > 30 || v < 16, axisMax: 30),
            Banner2(
              title: tr('Замечено за неделю', 'Noticed this week'),
              text: tr('Заштрихованные дни — влажность почвы отклонялась от нормы.',
                  'Hatched days — soil moisture was out of range.'),
              bg: kWarningBg,
              titleColor: kWarning,
            ),
          ],
        );
      },
    );
  }

  Widget _stat(IconData i, Color ic, String big, String label, String delta, Color dc) =>
      Appear(
        index: 1,
        child: Container(
          padding: const EdgeInsets.all(18),
          constraints: const BoxConstraints(minHeight: 140),
          decoration: BoxDecoration(
            color: kCard,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: kBorder),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(i, color: ic, size: 20),
            const SizedBox(height: 14),
            Text(big, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w600)),
            Text(label, style: const TextStyle(color: kMuted, fontSize: 14)),
            const SizedBox(height: 4),
            Text(delta,
                style: TextStyle(color: dc, fontWeight: FontWeight.w700, fontSize: 13)),
          ]),
        ),
      );

  static const _wd = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Нд'];
  static const _wdKk = ['Дс', 'Сс', 'Ср', 'Бс', 'Жм', 'Сб', 'Жс'];
  static const _wdEn = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const double _h = 120; // chart height

  Widget _chartCard(String title, List<HistoryPoint> all, double Function(HistoryPoint) f,
      String unit, int range, ValueChanged<int> onRange,
      {required bool Function(double) bad, required double axisMax, String? axisTitle}) {
    final labels = <String>[];
    final values = <double>[];
    if (all.isNotEmpty) {
      final last = all.last.ts;
      if (range == 0) {
        // last 24 h, averaged into six 4-hour buckets by hour of day
        final since = last.subtract(const Duration(hours: 24));
        final pts = all.where((p) => p.ts.isAfter(since)).toList();
        for (var b = 0; b < 6; b++) {
          final inB = pts.where((p) => p.ts.hour ~/ 4 == b).toList();
          labels.add('${two(b * 4)}:00');
          values.add(inB.isEmpty ? 0 : inB.map(f).reduce((a, c) => a + c) / inB.length);
        }
      } else if (range == 2) {
        for (var i = 0; i < 4; i++) {
          final to = last.subtract(Duration(days: 7 * (3 - i)));
          final from = to.subtract(const Duration(days: 7));
          final pts = all.where((p) => p.ts.isAfter(from) && !p.ts.isAfter(to)).toList();
          labels.add(tr('${i + 1} нед.', 'Wk ${i + 1}', '${i + 1}-апта'));
          values.add(pts.isEmpty ? 0 : pts.map(f).reduce((a, c) => a + c) / pts.length);
        }
      } else {
        for (var d = 6; d >= 0; d--) {
          final day = DateTime(last.year, last.month, last.day).subtract(Duration(days: d));
          final pts = all
              .where((p) =>
                  p.ts.year == day.year && p.ts.month == day.month && p.ts.day == day.day)
              .toList();
          if (pts.isEmpty) continue;
          values.add(pts.map(f).reduce((a, c) => a + c) / pts.length);
          labels.add(tr(_wd[day.weekday - 1], _wdEn[day.weekday - 1], _wdKk[day.weekday - 1]));
        }
      }
    }
    final double avg = values.isEmpty ? 0.0 : values.reduce((a, b) => a + b) / values.length;
    final axis = range != 1;
    final top = values.isEmpty ? 1.0 : values.reduce((a, b) => a > b ? a : b);
    final scale = axis ? axisMax : top;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
              child: Text(title,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700))),
          const SizedBox(width: 8),
          _seg(range, onRange),
        ]),
        const SizedBox(height: 10),
        Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('${avg.toStringAsFixed(0)}$unit',
                  style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w600)),
              const SizedBox(width: 8),
              Text(tr('в среднем', 'average'),
                  style: const TextStyle(color: kLime, fontWeight: FontWeight.w700)),
            ]),
        const SizedBox(height: 14),
        if (axis && axisTitle != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(axisTitle, style: const TextStyle(color: kMuted, fontSize: 12)),
          ),
        SizedBox(
          height: _h + 26,
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (axis)
              SizedBox(
                width: 32,
                height: _h,
                child: Stack(children: [
                  for (final k in [0, 1, 2])
                    Positioned(
                      top: k * _h / 2 - 7,
                      left: 0,
                      child: Text(
                          (axisMax * (2 - k) / 2).toStringAsFixed(0),
                          style: const TextStyle(color: kMuted, fontSize: 12)),
                    ),
                ]),
              ),
            Expanded(
              child: Stack(children: [
                if (axis)
                  for (final k in [0, 1, 2])
                    Positioned(
                      top: k * _h / 2,
                      left: 0,
                      right: 0,
                      child: Container(height: 1, color: const Color(0xFF333333)),
                    ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: _h,
                  child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    for (var i = 0; i < values.length; i++)
                      Expanded(
                        child: Center(
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(
                                begin: 0,
                                end: (values[i] / scale).clamp(0.04, 1.0).toDouble()),
                            duration: const Duration(milliseconds: 600),
                            curve: Curves.easeOutCubic,
                            builder: (_, v, __) => SizedBox(
                              width: axis ? 36 : 28,
                              height: _h * v,
                              child: CustomPaint(
                                  painter: _BarPainter(
                                      !axis && bad(values[i]),
                                      Color.lerp(const Color(0xFF9CD02E), kLime,
                                          values.length < 2 ? 1 : i / (values.length - 1))!)),
                            ),
                          ),
                        ),
                      ),
                  ]),
                ),
                Positioned(
                  top: _h + 6,
                  left: 0,
                  right: 0,
                  child: Row(children: [
                    for (final l in labels)
                      Expanded(
                          child: Center(
                              child: Text(l,
                                  style: const TextStyle(color: kMuted, fontSize: 11)))),
                  ]),
                ),
              ]),
            ),
          ]),
        ),
        if (axis)
          Center(
            child: Text(
                range == 0
                    ? tr('Время суток', 'Time of day')
                    : tr('Недели месяца', 'Weeks of month'),
                style: const TextStyle(color: kMuted, fontSize: 11)),
          ),
      ]),
    );
  }

  Widget _seg(int cur, ValueChanged<int> on) {
    final l = [tr('День', 'Day'), tr('Неделя', 'Week'), tr('Месяц', 'Month')];
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
          color: const Color(0xFF282828), borderRadius: BorderRadius.circular(999)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 0; i < 3; i++)
          GestureDetector(
            onTap: () => on(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                  color: cur == i ? kLime : Colors.transparent,
                  borderRadius: BorderRadius.circular(999)),
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 250),
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: cur == i ? Colors.black : Colors.white),
                child: Text(l[i]),
              ),
            ),
          ),
      ]),
    );
  }
}

/// Solid lime bar, or hatched (diagonal lines) when the value is out of range.
class _BarPainter extends CustomPainter {
  final bool hatched;
  final Color color;
  _BarPainter(this.hatched, this.color);
  @override
  void paint(Canvas c, Size s) {
    final r = RRect.fromRectAndRadius(Offset.zero & s, const Radius.circular(8));
    if (!hatched) {
      c.drawRRect(r, Paint()..color = color);
      return;
    }
    c.drawRRect(r, Paint()..color = const Color(0xFF262626));
    c.save();
    c.clipRRect(r);
    final p = Paint()
      ..color = const Color(0xFF5A5A5A)
      ..strokeWidth = 1.5;
    for (double x = -s.height; x < s.width; x += 6) {
      c.drawLine(Offset(x, s.height), Offset(x + s.height, 0), p);
    }
    c.restore();
    c.drawRRect(
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = const Color(0xFF4A4A4A));
  }

  @override
  bool shouldRepaint(_BarPainter o) => o.hatched != hatched || o.color != color;
}
