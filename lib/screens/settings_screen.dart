import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/settings_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const _repo = SettingsRepository();

  String _n(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : '$v';

  Future<void> _editNumber(String title, String field, double cur) async {
    final c = TextEditingController(text: _n(cur));
    final v = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kCard,
        title: Text(title),
        content: TextField(
          controller: c,
          autofocus: true,
          keyboardType: TextInputType.numberWithOptions(decimal: true),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr('Отмена', 'Cancel'))),
          TextButton(
            onPressed: () =>
                Navigator.pop(ctx, double.tryParse(c.text.replaceAll(',', '.'))),
            child: Text(tr('Сохранить', 'Save'), style: TextStyle(color: kLime)),
          ),
        ],
      ),
    );
    if (v != null) await _repo.setThreshold(field, v);
  }

  Future<void> _editTime(List<String> sch, int i) async {
    final cur = i < sch.length ? sch[i] : (i == 0 ? '07:00' : '19:00');
    final parts = cur.split(':');
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
          hour: int.tryParse(parts[0]) ?? 7,
          minute: int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0),
      builder: (ctx, child) => MediaQuery(
        data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (t == null) return;
    final list = [...sch];
    while (list.length < 2) {
      list.add(list.isEmpty ? '07:00' : '19:00');
    }
    list[i] = '${two(t.hour)}:${two(t.minute)}';
    await _repo.setSchedule(list);
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
        valueListenable: isRu,
        builder: (context, _, __) => StreamView<Thresholds>(
        stream: _repo.watchThresholds(),
        builder: (context, t) {
          final sch = t.schedule;
          return ListView(
            padding: EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              Padding(
                padding: EdgeInsets.only(bottom: 4, top: 4),
                child: Text(tr('Настройки', 'Settings'),
                    style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800)),
              ),
              SectionLabel(tr('Пороговые значения', 'Thresholds')),
              _group([
                _Row(tr('Темп. воздуха, мин', 'Air temp min'), _n(t.airTempMin),
                    () => _editNumber(tr('Темп. воздуха, мин', 'Air temp min'), 'airTempMin', t.airTempMin)),
                _Row(tr('Темп. воздуха, макс', 'Air temp max'), _n(t.airTempMax),
                    () => _editNumber(tr('Темп. воздуха, макс', 'Air temp max'), 'airTempMax', t.airTempMax)),
                _Row(tr('Влажность почвы, мин', 'Soil moisture min'), _n(t.soilMoistureMin),
                    () => _editNumber(tr('Влажность почвы, мин', 'Soil moisture min'), 'soilMoistureMin', t.soilMoistureMin)),
                _Row(tr('Влажность воздуха, макс', 'Air humidity max'), _n(t.airHumidityMax),
                    () => _editNumber(tr('Влажность воздуха, макс', 'Air humidity max'), 'airHumidityMax', t.airHumidityMax)),
                _Row(tr('pH бассейна, мин', 'Pool pH min'), _n(t.poolPhMin),
                    () => _editNumber(tr('pH бассейна, мин', 'Pool pH min'), 'poolPhMin', t.poolPhMin)),
                _Row(tr('pH бассейна, макс', 'Pool pH max'), _n(t.poolPhMax),
                    () => _editNumber(tr('pH бассейна, макс', 'Pool pH max'), 'poolPhMax', t.poolPhMax)),
              ]),
              SectionLabel(tr('Расписание полива', 'Watering schedule')),
              _group([
                _Row(tr('Утро', 'Morning'), sch.isNotEmpty ? sch[0] : '07:00', () => _editTime(sch, 0)),
                _Row(tr('Вечер', 'Evening'), sch.length > 1 ? sch[1] : '19:00', () => _editTime(sch, 1)),
              ]),
              SectionLabel(tr('Тарифы', 'Tariffs', 'Тарифтер')),
              _group([
                _Row(tr('Вода, ₸/м³', 'Water, ₸/m³', 'Су, ₸/м³'), _n(t.waterTariff),
                    () => _editNumber(tr('Вода, ₸/м³', 'Water, ₸/m³', 'Су, ₸/м³'), 'waterTariff', t.waterTariff)),
                _Row(tr('Электричество, ₸/кВт·ч', 'Electricity, ₸/kWh', 'Электр, ₸/кВт·сағ'), _n(t.energyTariff),
                    () => _editNumber(tr('Электричество, ₸/кВт·ч', 'Electricity, ₸/kWh', 'Электр, ₸/кВт·сағ'), 'energyTariff', t.energyTariff)),
              ]),
              SectionLabel(tr('Язык интерфейса', 'Interface language')),
              AppCard(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Column(children: [
                  _langRow('Русский', langCode == 'ru', () => setLang('ru')),
                  Divider(height: 1, color: Color(0xFF2E2E2E)),
                  _langRow('English', langCode == 'en', () => setLang('en')),
                  Divider(height: 1, color: Color(0xFF2E2E2E)),
                  _langRow('Қазақша', langCode == 'kk', () => setLang('kk')),
                ]),
              ),
            ],
          );
        },
      ));

  Widget _group(List<_Row> rows) => AppCard(
        padding: EdgeInsets.symmetric(horizontal: 20),
        child: Column(children: [
          for (var i = 0; i < rows.length; i++) ...[
            SizedBox(
              height: 76,
              child: Row(children: [
                Expanded(child: Text(rows[i].label, style: TextStyle(fontSize: 17))),
                GestureDetector(
                  onTap: rows[i].onTap,
                  child: Container(
                    width: 92,
                    height: 42,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Color(0xFF262626),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Color(0xFF383838)),
                    ),
                    child: Text(rows[i].value,
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  ),
                ),
              ]),
            ),
            if (i < rows.length - 1) Divider(height: 1, color: Color(0xFF2E2E2E)),
          ],
        ]),
      );

  Widget _langRow(String l, bool on, VoidCallback tap) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: tap,
        child: SizedBox(
          height: 76,
          child: Row(children: [
            Expanded(child: Text(l, style: const TextStyle(fontSize: 17))),
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              width: 82,
              height: 42,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: on ? kLime : const Color(0xFF262626),
                borderRadius: BorderRadius.circular(12),
              ),
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 250),
                style: TextStyle(
                    fontWeight: FontWeight.w700, color: on ? Colors.black : kMuted),
                child: Text(tr('Вкл', 'On')),
              ),
            ),
          ]),
        ),
      );
}

class _Row {
  final String label;
  final String value;
  final VoidCallback onTap;
  const _Row(this.label, this.value, this.onTap);
}
