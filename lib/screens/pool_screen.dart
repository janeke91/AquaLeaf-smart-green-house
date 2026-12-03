import 'package:flutter/material.dart';

import '../data/device_repository.dart';
import '../data/models.dart';
import '../data/settings_repository.dart';
import '../data/state_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'app_shell.dart';

class PoolScreen extends StatelessWidget {
  const PoolScreen({super.key});

  @override
  Widget build(BuildContext context) => StreamView<Readings>(
        stream: StateRepository().watch(),
        builder: (context, r) => StreamView<Thresholds>(
          stream: SettingsRepository().watchThresholds(),
          builder: (context, t) {
            final phOk = r.poolPh >= t.poolPhMin && r.poolPh <= t.poolPhMax;
            final clOk = r.poolChlorine >= 1.0 && r.poolChlorine <= 1.5;
            return ListView(
              padding: EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                ScreenHeader(tr('Бассейн', 'Pool'), onBack: () => AppShell.goTo(context, 0)),
                Padding(
                  padding: EdgeInsets.only(bottom: 16),
                  child: Text(
                    tr('Наша отличительная функция: бассейн встроен в теплицу, поэтому его качество воды и влажность связаны с климатом растений.', 'Our key feature: the pool is built into the greenhouse, so its water quality and humidity are linked to the plants’ climate.'),
                    style: TextStyle(color: kMuted, fontSize: 15, height: 1.35),
                  ),
                ),
                Row(children: [
                  Expanded(
                      child: _metric(tr('pH воды', 'Water pH'), r.poolPh.toStringAsFixed(1),
                          tr('норма ${t.poolPhMin}–${t.poolPhMax}', 'normal ${t.poolPhMin}–${t.poolPhMax}', 'қалыпты ${t.poolPhMin}–${t.poolPhMax}'), phOk)),
                  SizedBox(width: 12),
                  Expanded(
                      child: _metric(tr('Хлор', 'Chlorine'), tr('${r.poolChlorine.toStringAsFixed(1)} мг/л', '${r.poolChlorine.toStringAsFixed(1)} mg/L', '${r.poolChlorine.toStringAsFixed(1)} мг/л'),
                          tr('норма 1.0–1.5', 'normal 1.0–1.5'), clOk)),
                ]),
                SizedBox(height: 12),
                StreamView<List<Device>>(
                  stream: DeviceRepository().watchAll(),
                  builder: (context, ds) {
                    final h = ds.where((d) => d.id == 'poolHeater');
                    final on = h.isNotEmpty && h.first.isOn;
                    return AppCard(
                      child: Row(children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(tr('Температура воды', 'Water temperature'),
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                              SizedBox(height: 4),
                              Text(
                                  tr('${r.poolWaterTemp.toStringAsFixed(0)}°C · нагреватель включается автоматически', '${r.poolWaterTemp.toStringAsFixed(0)}°C · heater turns on automatically', '${r.poolWaterTemp.toStringAsFixed(0)}°C · жылытқыш автоматты түрде қосылады'),
                                  style: TextStyle(color: kMuted, fontSize: 14)),
                            ],
                          ),
                        ),
                        SizedBox(width: 12),
                        LimeSwitch(
                            value: on,
                            onChanged: (v) =>
                                DeviceRepository().setDevice('poolHeater', v)),
                      ]),
                    );
                  },
                ),
                Banner2(
                  title: tr('Баланс влажности', 'Humidity balance'),
                  text:
                      tr('Испарение бассейна подняло влажность теплицы. Вентиляция автоматически увеличена на 15%, чтобы растения не пострадали от плесени.', 'Pool evaporation raised the greenhouse humidity. Ventilation was automatically increased by 15% so the plants do not get mold.'),
                  bg: kBlueBg,
                  titleColor: kBlue,
                ),
                AppCard(
                  padding: EdgeInsets.fromLTRB(20, 18, 20, 18),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(tr('Экономия ресурсов за неделю', 'Resource savings this week'),
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    SizedBox(height: 16),
                    _bar(tr('Вода', 'Water'), tr('1 240 л', '1,240 L'), 0.70, kBlue),
                    SizedBox(height: 14),
                    _bar(tr('Энергия', 'Energy'), '340 ₸', 0.42, kLime),
                    SizedBox(height: 14),
                    Text(tr('По сравнению с ручным режимом без автоматизации', 'Compared with manual mode without automation'),
                        style: TextStyle(color: kMuted, fontSize: 13)),
                  ]),
                ),
              ],
            );
          },
        ),
      );

  Widget _metric(String label, String value, String note, bool ok) => Container(
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: kCard,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: kBorder),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(label, style: TextStyle(color: kMuted, fontSize: 15))),
            OkChip(ok ? tr('норма', 'normal') : tr('вне нормы', 'out of range'), ok: ok),
          ]),
          SizedBox(height: 10),
          Text(value, style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700)),
          SizedBox(height: 10),
          Text(note, style: TextStyle(color: kMuted, fontSize: 13)),
        ]),
      );

  Widget _bar(String l, String v, double f, Color c) => Column(children: [
        Row(children: [
          Expanded(child: Text(l, style: TextStyle(color: kMuted, fontSize: 16))),
          Text(v, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        ]),
        SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: Stack(children: [
            Container(height: 8, color: Color(0xFF333333)),
            FractionallySizedBox(
                widthFactor: f, child: Container(height: 8, color: c)),
          ]),
        ),
      ]);
}
