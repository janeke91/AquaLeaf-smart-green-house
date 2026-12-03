import 'package:flutter/material.dart';

import '../data/device_repository.dart';
import '../data/models.dart';
import '../data/settings_repository.dart';
import '../data/state_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'app_shell.dart';

class ControlScreen extends StatelessWidget {
  const ControlScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = DeviceRepository();
    return StreamView<List<Device>>(
      stream: repo.watchAll(),
      builder: (context, devices) => StreamView<Readings>(
       stream: StateRepository().watch(),
       builder: (context, r) => StreamView<Thresholds>(
        stream: SettingsRepository().watchThresholds(),
        builder: (context, t) {
          Device? dev(String id) {
            for (final d in devices) {
              if (d.id == id) return d;
            }
            return null;
          }

          final irr = dev('irrigation');
          final vent = dev('ventilation');
          final heat = dev('heating');
          return ListView(
            padding: EdgeInsets.zero,
            children: [
              _Hero(),
              ValueListenableBuilder<int>(
                valueListenable: controlZone,
                builder: (_, z, __) => AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  switchInCurve: Curves.easeOut,
                  child: KeyedSubtree(
                    key: ValueKey(z),
                    child: z == 0
                        ? Padding(
                padding: EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tr('Теплица — Цветы, секция А', 'Greenhouse — Flowers, section A'),
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
                    SizedBox(height: 6),
                    Text(tr('Автополив поддерживает влажность почвы в норме', 'Auto-watering keeps soil moisture normal'),
                        style: TextStyle(color: kMuted, fontSize: 15)),
                    SizedBox(height: 16),
                    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Expanded(
                        child: _stat(
                          big: '${r.soilMoisture.toStringAsFixed(0)}%',
                          icon: Icons.eco_outlined,
                          iconColor: kLime,
                          title: tr('Влажность почвы', 'Soil moisture'),
                          sub: tr('Полив каждые 3 часа', 'Watering every 3 hours'),
                          toggleLabel: tr('Авто', 'Auto'),
                          on: irr?.isOn ?? false,
                          onChanged: irr == null ? null : (v) => repo.setDevice('irrigation', v),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: _stat(
                          big: '${r.airHumidity.toStringAsFixed(0)}%',
                          icon: Icons.water_drop_outlined,
                          iconColor: kWarning,
                          title: tr('Влажность воздуха', 'Air humidity'),
                          sub: tr('Статус: стабильно', 'Status: stable'),
                          toggleLabel: tr('Вентиляция', 'Ventilation'),
                          on: vent?.isOn ?? false,
                          onChanged: vent == null ? null : (v) => repo.setDevice('ventilation', v),
                        ),
                      ),
                    ]),
                    SizedBox(height: 12),
                    _SliderCard(t: t),
                    AppCard(
                      padding: EdgeInsets.all(16),
                      child: Row(children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                              color: Color(0xFF282828),
                              borderRadius: BorderRadius.circular(16)),
                          child: Icon(Icons.water_drop_outlined, color: kLime, size: 20),
                        ),
                        SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(tr('Обогрев', 'Heating'),
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                              SizedBox(height: 2),
                              Text(
                                  (heat?.isOn ?? false)
                                      ? tr('Включён · нагрев до 22°C', 'On · heating to 22°C')
                                      : tr('Выключен', 'Off'),
                                  style: TextStyle(color: kMuted, fontSize: 14)),
                            ],
                          ),
                        ),
                        LimeSwitch(
                          value: heat?.isOn ?? false,
                          onChanged: heat == null ? null : (v) => repo.setDevice('heating', v),
                        ),
                      ]),
                    ),
                    GestureDetector(
                      onTap: () {
                        offlineMode.value = true;
                        AppShell.goTo(context, 0);
                      },
                      child: Banner2(
                      title: tr('Нет связи с теплицей?', 'No connection to the greenhouse?'),
                      text:
                          tr('Приложение переходит в безопасный режим и покажет «нет данных» вместо старых значений — ничего не включится само.', 'The app switches to safe mode and shows “no data” instead of old values — nothing will turn on by itself.'),
                      bg: Color(0xFF3E2420),
                      titleColor: kDanger,
                    )),
                  ],
                ),
              )
                        : z == 1
                            ? _poolZone(context, r, t, dev, repo)
                            : _seedZone(context, dev, repo),
                  ),
                ),
              ),
            ],
          );
        },
      )),
    );
  }

  Widget _zoneHead(String title, String sub) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
          SizedBox(height: 6),
          Text(sub, style: TextStyle(color: kMuted, fontSize: 15)),
          SizedBox(height: 16),
        ],
      );

  Widget _info(String big, IconData icon, Color c, String title, String sub, {bool? ok}) =>
      Container(
        padding: EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: kCard,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: kBorder),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(big, style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700))),
            Icon(icon, color: c, size: 20),
          ]),
          SizedBox(height: 14),
          Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          SizedBox(height: 2),
          Text(sub, style: TextStyle(color: kMuted, fontSize: 13)),
          if (ok != null) ...[
            SizedBox(height: 12),
            OkChip(ok ? tr('норма', 'normal') : tr('вне нормы', 'out of range'), ok: ok),
          ],
        ]),
      );

  Widget _deviceRow(IconData icon, Color c, String title, String sub, Device? d,
          DeviceRepository repo, String id) =>
      AppCard(
        padding: EdgeInsets.all(16),
        child: Row(children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
                color: Color(0xFF282828), borderRadius: BorderRadius.circular(16)),
            child: Icon(icon, color: c, size: 22),
          ),
          SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              SizedBox(height: 2),
              Text(sub, style: TextStyle(color: kMuted, fontSize: 14)),
            ]),
          ),
          LimeSwitch(
            value: d?.isOn ?? false,
            onChanged: d == null ? null : (v) => repo.setDevice(id, v),
          ),
        ]),
      );

  Widget _poolZone(BuildContext context, Readings r, Thresholds t,
      Device? Function(String) dev, DeviceRepository repo) {
    final phOk = r.poolPh >= t.poolPhMin && r.poolPh <= t.poolPhMax;
    final clOk = r.poolChlorine >= 1.0 && r.poolChlorine <= 1.5;
    final heater = dev('poolHeater');
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _zoneHead(tr('Бассейн', 'Pool'),
            tr('Качество воды и нагрев под автоматикой', 'Water quality and heating are automated', 'Су сапасы мен жылыту автоматтандырылған')),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
              child: _info(r.poolPh.toStringAsFixed(1), Icons.science_outlined, kBlue,
                  tr('pH воды', 'Water pH'),
                  tr('норма ${t.poolPhMin}–${t.poolPhMax}', 'normal ${t.poolPhMin}–${t.poolPhMax}', 'қалыпты ${t.poolPhMin}–${t.poolPhMax}'),
                  ok: phOk)),
          SizedBox(width: 12),
          Expanded(
              child: _info('${r.poolChlorine.toStringAsFixed(1)} ${tr('мг/л', 'mg/L')}',
                  Icons.opacity, kBlue, tr('Хлор', 'Chlorine'),
                  tr('норма 1.0–1.5', 'normal 1.0–1.5'),
                  ok: clOk)),
        ]),
        SizedBox(height: 12),
        _deviceRow(
            Icons.local_fire_department_outlined,
            kBlue,
            tr('Нагрев бассейна', 'Pool heater', 'Бассейн жылытқышы'),
            (heater?.isOn ?? false)
                ? tr('Включён · вода ${r.poolWaterTemp.toStringAsFixed(0)}°C', 'On · water ${r.poolWaterTemp.toStringAsFixed(0)}°C', 'Қосулы · су ${r.poolWaterTemp.toStringAsFixed(0)}°C')
                : tr('Выключен', 'Off'),
            heater,
            repo,
            'poolHeater'),
        GestureDetector(
          onTap: () {},
          child: Banner2(
            title: tr('Баланс влажности', 'Humidity balance'),
            text: tr('Испарение бассейна поднимает влажность теплицы — вентиляция усиливается автоматически.',
                'Pool evaporation raises greenhouse humidity — ventilation is increased automatically.',
                'Бассейн булануы жылыжай ылғалдылығын көтереді — желдету автоматты түрде күшейеді.'),
            bg: kBlueBg,
            titleColor: kBlue,
          ),
        ),
      ]),
    );
  }

  Widget _seedZone(BuildContext context, Device? Function(String) dev, DeviceRepository repo) {
    final irr = dev('seedIrrigation');
    final heat = dev('seedHeating');
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _zoneHead(tr('Теплица — Рассада', 'Greenhouse — Seedlings'),
            tr('Рассаде нужны тепло и мягкий полив', 'Seedlings need warmth and gentle watering', 'Көшетке жылу мен жұмсақ суару қажет')),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
              child: _info('24°C', Icons.thermostat, kLime,
                  tr('Температура', 'Temperature', 'Температура'),
                  tr('норма 22–26°C', 'normal 22–26°C', 'қалыпты 22–26°C'), ok: true)),
          SizedBox(width: 12),
          Expanded(
              child: _info('70%', Icons.water_drop_outlined, kBlue,
                  tr('Влажность воздуха', 'Air humidity'),
                  tr('норма 60–80%', 'normal 60–80%', 'қалыпты 60–80%'), ok: true)),
        ]),
        SizedBox(height: 12),
        _deviceRow(
            Icons.grass,
            kLime,
            tr('Полив рассады', 'Seedling watering', 'Көшетті суару'),
            (irr?.isOn ?? false)
                ? tr('Включён · мягкий полив', 'On · gentle watering', 'Қосулы · жұмсақ суару')
                : tr('Выключен', 'Off'),
            irr,
            repo,
            'seedIrrigation'),
        _deviceRow(
            Icons.local_fire_department_outlined,
            kLime,
            tr('Обогрев рассады', 'Seedling heating', 'Көшетті жылыту'),
            (heat?.isOn ?? false)
                ? tr('Включён · нагрев до 24°C', 'On · heating to 24°C', 'Қосулы · 24°C дейін жылыту')
                : tr('Выключен', 'Off'),
            heat,
            repo,
            'seedHeating'),
        Banner2(
          title: tr('Рассада растёт хорошо', 'Seedlings are growing well', 'Көшет жақсы өсіп жатыр'),
          text: tr('Мягкий полив по расписанию помогает росткам укорениться.',
              'Gentle scheduled watering helps young sprouts take root.',
              'Кесте бойынша жұмсақ суару көшеттің тамыр жаюына көмектеседі.'),
          bg: kOkBg,
          titleColor: kLime,
        ),
      ]),
    );
  }


  Widget _thumb({bool selected = false, bool water = false}) => Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: water ? Color(0xFF1D3F52) : Color(0xFF263A1E),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? kLime : kBorder, width: selected ? 2 : 1),
        ),
      );

  Widget _stat({
    required String big,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String sub,
    required String toggleLabel,
    required bool on,
    required ValueChanged<bool>? onChanged,
  }) =>
      Container(
        padding: EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: kCard,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: kBorder),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
                child: Text(big,
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.w700))),
            Icon(icon, color: iconColor, size: 20),
          ]),
          SizedBox(height: 14),
          Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          SizedBox(height: 2),
          Text(sub, style: TextStyle(color: kMuted, fontSize: 13)),
          SizedBox(height: 14),
          Row(children: [
            Expanded(
                child: Text('$toggleLabel ${on ? tr('Вкл', 'On') : tr('Выкл', 'Off')}',
                    style: TextStyle(color: kMuted, fontWeight: FontWeight.w600))),
            LimeSwitch(value: on, onChanged: onChanged),
          ]),
        ]),
      );
}

class _Dot extends StatelessWidget {
  final bool active;
  const _Dot(this.active);
  @override
  Widget build(BuildContext context) => Container(
        margin: EdgeInsets.symmetric(horizontal: 3),
        width: active ? 20 : 6,
        height: 6,
        decoration: BoxDecoration(
            color: active ? Colors.white : Colors.white38,
            borderRadius: BorderRadius.circular(3)),
      );
}

class _SliderCard extends StatefulWidget {
  final Thresholds t;
  const _SliderCard({required this.t});
  @override
  State<_SliderCard> createState() => _SliderCardState();
}

class _SliderCardState extends State<_SliderCard> {
  double? _min;
  double? _soil;

  @override
  Widget build(BuildContext context) {
    final repo = SettingsRepository();
    final min = _min ?? widget.t.irrigationMinutes;
    final soil = _soil ?? widget.t.soilMoistureMin;
    return AppCard(
      padding: EdgeInsets.fromLTRB(20, 18, 20, 12),
      child: Column(children: [
        _row(Icons.water_drop_outlined, tr('Длительность полива', 'Watering duration'), tr('${min.round()} мин', '${min.round()} min', '${min.round()} мин')),
        Slider(
          value: min.clamp(1, 10).toDouble(),
          min: 1,
          max: 10,
          divisions: 9,
          onChanged: (v) => setState(() => _min = v),
          onChangeEnd: (v) => repo.setThreshold('irrigationMinutes', v.round()),
        ),
        SizedBox(height: 4),
        _row(Icons.eco_outlined, tr('Порог влажности почвы', 'Soil moisture threshold'), '${soil.round()}%'),
        Slider(
          value: soil.clamp(10, 60).toDouble(),
          min: 10,
          max: 60,
          onChanged: (v) => setState(() => _soil = v),
          onChangeEnd: (v) => repo.setThreshold('soilMoistureMin', v.round()),
        ),
      ]),
    );
  }

  Widget _row(IconData i, String l, String v) => Row(children: [
        Icon(i, color: kLime, size: 18),
        SizedBox(width: 10),
        Expanded(child: Text(l, style: TextStyle(color: kMuted, fontSize: 16))),
        Text(v, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      ]);
}


/// Photo carousel at the top of Control: swipe or tap a thumbnail.
class _Hero extends StatefulWidget {
  const _Hero();
  @override
  State<_Hero> createState() => _HeroState();
}

class _HeroState extends State<_Hero> {
  late final PageController _c = PageController(initialPage: controlZone.value);
  int _i = controlZone.value;
  static const _imgs = [
    ('assets/images/greenhouse.jpg', false),
    ('assets/images/pool.jpg', true),
    ('assets/images/seedlings.jpg', false),
  ];

  @override
  void initState() {
    super.initState();
    controlZone.addListener(_sync);
  }

  void _sync() {
    final z = controlZone.value;
    if (z != _i && _c.hasClients) {
      _c.animateToPage(z, duration: const Duration(milliseconds: 350), curve: Curves.easeOut);
    }
  }

  @override
  void dispose() {
    controlZone.removeListener(_sync);
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 240,
        child: Stack(children: [
          PageView(
            controller: _c,
            onPageChanged: (i) {
              setState(() => _i = i);
              controlZone.value = i;
            },
            children: [
              for (final im in _imgs) PhotoArt(asset: im.$1, water: im.$2, height: 240),
            ],
          ),
          Positioned(
              left: 16,
              top: 14,
              child: RoundIcon(Icons.chevron_left, onTap: () => AppShell.goTo(context, 0))),
          Positioned(right: 16, top: 14, child: RoundIcon(Icons.more_vert)),
          Positioned(
            right: 16,
            top: 66,
            child: Column(children: [
              for (var i = 0; i < _imgs.length; i++)
                GestureDetector(
                  onTap: () => _c.animateToPage(i,
                      duration: const Duration(milliseconds: 350), curve: Curves.easeOut),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.only(bottom: 8),
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: i == _i ? kLime : kBorder, width: i == _i ? 2 : 1),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(_imgs[i].$1,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              Container(color: _imgs[i].$2 ? const Color(0xFF1D3F52) : const Color(0xFF263A1E))),
                    ),
                  ),
                ),
            ]),
          ),
          Positioned(
            bottom: 12,
            left: 0,
            right: 0,
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (var i = 0; i < _imgs.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == _i ? 20 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                      color: i == _i ? Colors.white : Colors.white38,
                      borderRadius: BorderRadius.circular(3)),
                ),
            ]),
          ),
        ]),
      );
}
