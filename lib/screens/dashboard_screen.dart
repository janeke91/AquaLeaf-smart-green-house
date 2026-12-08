import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/settings_repository.dart';
import '../data/state_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/account_dialogs.dart';
import '../widgets/common.dart';
import 'app_shell.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
        valueListenable: offlineMode,
        builder: (context, _, __) => StreamView<Readings>(
          stream: StateRepository().watch(),
          builder: (context, r) => StreamView<Thresholds>(
            stream: SettingsRepository().watchThresholds(),
            builder: (context, t) => _body(context, r, t),
          ),
        ),
      );

  Widget _body(BuildContext context, Readings r, Thresholds t) {
    final humHigh = r.airHumidity > t.airHumidityMax;
    final soilOk = r.soilMoisture >= t.soilMoistureMin;
    final off = offlineMode.value;
    return ListView(
      padding: EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Row(children: [
          Expanded(
            child: Container(
              height: 46,
              padding: EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                  color: Color(0xFF222222),
                  borderRadius: BorderRadius.circular(999)),
              child: Row(children: [
                Icon(Icons.location_on, size: 18, color: kLime),
                SizedBox(width: 8),
                Text(tr('Атырау, Теплица №1', 'Atyrau, Greenhouse #1'),
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
              ]),
            ),
          ),
          SizedBox(width: 10),
          RoundIcon(Icons.notifications_none,
              dot: true, onTap: () => Navigator.pushNamed(context, '/alerts')),
          SizedBox(width: 10),
          RoundIcon(Icons.person_outline, onTap: () => showProfile(context)),
        ]),
        SizedBox(height: 16),
        // weather / air card
        if (off) _offlineCard(),
        PhotoBg(
          assets: ['assets/images/greenhouse.jpg'],
          alignment: Alignment.topCenter,
          padding: EdgeInsets.fromLTRB(22, 20, 22, 20),
          bottom: 12,
          child: IntrinsicHeight(
            child: Row(children: [
              Expanded(
                child: Stack(children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(off ? '—' : '${r.airTemp.toStringAsFixed(0)}°C',
                          style: TextStyle(
                              fontSize: 44,
                              fontFamily: 'serif',
                              fontWeight: FontWeight.w400)),
                      SizedBox(height: 18),
                      Text(tr('Воздух в теплице', 'Greenhouse air'),
                          style: TextStyle(color: kMuted, fontSize: 15)),
                    ],
                  ),
                  Positioned(
                      right: 12,
                      top: 4,
                      child: Icon(Icons.wb_cloudy, color: kWarning, size: 22)),
                ]),
              ),
              Container(width: 1, color: kBorder, margin: EdgeInsets.symmetric(horizontal: 14)),
              SizedBox(
                width: 130,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(children: [
                      Icon(Icons.air, size: 16, color: kBlue),
                      SizedBox(width: 6),
                      Text(tr('Вентиляция', 'Ventilation'), style: TextStyle(color: kMuted, fontSize: 14)),
                    ]),
                    Text(tr('2.4 м/с', '2.4 m/s'),
                        style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
                    SizedBox(height: 8),
                    Row(children: [
                      Icon(Icons.water_drop_outlined, size: 16, color: kBlue),
                      SizedBox(width: 6),
                      Text(tr('Влажность', 'Humidity'), style: TextStyle(color: kMuted, fontSize: 14)),
                    ]),
                    Text(off ? '—' : '${r.airHumidity.toStringAsFixed(0)}%',
                        style: TextStyle(
                            fontSize: 19, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ]),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(4, 4, 4, 14),
          child: Row(children: [
            Icon(Icons.cloud_outlined, size: 18, color: kMuted),
            SizedBox(width: 10),
            Text(tr('Переменная облачность', 'Partly cloudy'),
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            Flexible(
              child: Text(
                  tr(' · обновлено ${hm(r.updatedAt ?? DateTime.now())}:${two((r.updatedAt ?? DateTime.now()).second)}',
                      ' · updated ${hm(r.updatedAt ?? DateTime.now())}:${two((r.updatedAt ?? DateTime.now()).second)}',
                      ' · жаңартылды ${hm(r.updatedAt ?? DateTime.now())}:${two((r.updatedAt ?? DateTime.now()).second)}'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: kMuted, fontSize: 15)),
            ),
          ]),
        ),
        Row(children: [
          Expanded(
              child: _small(tr('Влажность почвы', 'Soil moisture'), off ? '—' : '${r.soilMoisture.toStringAsFixed(0)}%',
                  soilOk ? tr('норма 30–60%', 'normal 30–60%') : tr('ниже нормы', 'below normal'), Icons.water_drop_outlined, kBlue)),
          SizedBox(width: 12),
          Expanded(
              child: _small(tr('Освещённость', 'Light'), off ? '—' : '${r.lightLux.toStringAsFixed(0)} lx',
                  tr('достаточно', 'sufficient'), Icons.wb_sunny_outlined, kLime)),
        ]),
        SizedBox(height: 22),
        Text(tr('Быстрый доступ', 'Quick access'),
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        SizedBox(height: 14),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          _quick(context, Icons.eco_outlined, tr('Почва', 'Soil'), kLime, 2),
          _quick(context, Icons.grass, tr('Полив', 'Watering'), kLime, 2),
          _quick(context, Icons.thermostat, tr('Темп.', 'Temp.'), kLime, 1),
          _quick(context, Icons.water_drop_outlined, tr('Бассейн', 'Pool'), kBlue, 12),
          _quick(context, Icons.more_horiz, tr('Ещё', 'More'), kLime, 4),
        ]),
        SizedBox(height: 22),
        Text(tr('Наши зоны', 'Our zones'),
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        SizedBox(height: 14),
        Row(children: [
          Expanded(
              child: _zone(context, tr('Теплица — Цветы', 'Greenhouse — Flowers'),
                  tr('${r.airTemp.toStringAsFixed(0)}°C · ${r.airHumidity.toStringAsFixed(0)}% влажности', '${r.airTemp.toStringAsFixed(0)}°C · ${r.airHumidity.toStringAsFixed(0)}% humidity', '${r.airTemp.toStringAsFixed(0)}°C · ${r.airHumidity.toStringAsFixed(0)}% ылғалдылық'),
                  2, false, 170)),
          SizedBox(width: 12),
          Expanded(
              child: _zone(context, tr('Бассейн', 'Pool'),
                  '${r.poolWaterTemp.toStringAsFixed(0)}°C · pH ${r.poolPh.toStringAsFixed(1)}',
                  3, true, 170)),
        ]),
        SizedBox(height: 12),
        _zone(context, tr('Теплица — Рассада', 'Greenhouse — Seedlings'), tr('24°C · 70% влажности', '24°C · 70% humidity'), 2, false, 190),
        SizedBox(height: 16),
        if (humHigh && !off)
          Banner2(
            title: tr('Влажность воздуха выше нормы', 'Air humidity above normal'),
            text:
                tr('Испарение бассейна подняло её до ${r.airHumidity.toStringAsFixed(0)}% — вентиляция усилена автоматически.', 'Pool evaporation raised it to ${r.airHumidity.toStringAsFixed(0)}% — ventilation was increased automatically.', 'Бассейннің булануы оны ${r.airHumidity.toStringAsFixed(0)}% дейін көтерді — желдету автоматты түрде күшейтілді.'),
            bg: kWarningBg,
            titleColor: kWarning,
          ),
      ],
    );
  }

  Widget _offlineCard() => AppCard(
        padding: EdgeInsets.all(22),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(Icons.water_drop_outlined, color: kWarning, size: 20),
            SizedBox(width: 10),
            Text(tr('Нет связи с теплицей', 'No connection to the greenhouse'),
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          ]),
          SizedBox(height: 10),
          Text(tr('Показаны последние данные.\nОбновлено 10 мин назад', 'Showing the latest data.\nUpdated 10 min ago'),
              style: TextStyle(color: kMuted, fontSize: 15, height: 1.35)),
          SizedBox(height: 16),
          GestureDetector(
            onTap: () => offlineMode.value = false,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 26, vertical: 14),
              decoration: BoxDecoration(
                  color: kLime, borderRadius: BorderRadius.circular(14)),
              child: Text(tr('Повторить', 'Retry'),
                  style: TextStyle(
                      color: Colors.black, fontWeight: FontWeight.w700)),
            ),
          ),
        ]),
      );

  Widget _small0(String label, String value, String sub, IconData icon, Color c) =>
      GlowCard(
        height: 168,
        tint: icon == Icons.water_drop_outlined ? kBlue : kLime,
        mark: icon,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Align(alignment: Alignment.topRight, child: Icon(icon, color: c, size: 22)),
            Spacer(),
            Text(label, style: TextStyle(color: kMuted, fontSize: 15)),
            SizedBox(height: 4),
            Text(value,
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700)),
            SizedBox(height: 2),
            Text(sub, style: TextStyle(color: kMuted, fontSize: 13)),
          ],
        ),
      );

  Widget _quick0(BuildContext context, IconData icon, String label, Color c, int tab) =>
      GestureDetector(
        onTap: () {
          final t = tab == 12 ? 2 : tab;
          if (t == 2) controlZone.value = tab == 12 ? 1 : 0;
          AppShell.goTo(context, t);
        },
        child: Column(children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: Color(0xFF1C1C1C),
              shape: BoxShape.circle,
              border: Border.all(color: kBorder),
            ),
            child: Icon(icon, color: c),
          ),
          SizedBox(height: 8),
          Text(label, style: TextStyle(color: kMuted, fontSize: 13)),
        ]),
      );

  Widget _zone0(BuildContext context, String title, String sub, int tab,
          bool water, double h) =>
      GestureDetector(
        onTap: () {
          final t = water ? 2 : tab;
          if (t == 2) controlZone.value = water ? 1 : (h > 180 ? 2 : 0);
          AppShell.goTo(context, t);
        },
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(children: [
            PhotoArt(
                asset: water
                    ? 'assets/images/pool.jpg'
                    : (h > 180 ? 'assets/images/seedlings.jpg' : 'assets/images/greenhouse.jpg'),
                water: water,
                height: h),
            Positioned(
              top: 12,
              right: 12,
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                    color: Color(0x66000000), shape: BoxShape.circle),
                child: Icon(Icons.north_east, size: 16),
              ),
            ),
            Positioned(
              left: 14,
              right: 10,
              bottom: 14,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w700)),
                  SizedBox(height: 2),
                  Text(sub, style: TextStyle(color: kMuted, fontSize: 13)),
                ],
              ),
            ),
          ]),
        ),
      );

  Widget _small(String a, String b, String c, IconData d, Color e) =>
      Appear(index: 1, child: _small0(a, b, c, d, e));

  Widget _quick(BuildContext context, IconData icon, String label, Color c, int tab) =>
      Appear(index: 2, child: Pressable(child: _quick0(context, icon, label, c, tab)));

  Widget _zone(BuildContext context, String title, String sub, int tab, bool water,
          double h) =>
      Appear(index: 3, child: Pressable(child: _zone0(context, title, sub, tab, water, h)));
}
