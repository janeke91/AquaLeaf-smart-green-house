import 'dart:async';
import 'package:flutter/material.dart';

import '../data/device_repository.dart';
import '../theme/app_theme.dart';

String two(int n) => n.toString().padLeft(2, '0');
String hm(DateTime d) => '${two(d.hour)}:${two(d.minute)}';

String ago(DateTime d) {
  final m = DateTime.now().difference(d).inMinutes;
  if (m < 1) return tr('только что', 'just now');
  if (m < 60) return tr('$m мин назад', '$m min ago', '$m мин бұрын');
  if (m < 60 * 24) return tr('${m ~/ 60} ч назад', '${m ~/ 60} h ago', '${m ~/ 60} сағ бұрын');
  if (m < 60 * 48) return tr('вчера, ${hm(d)}', 'yesterday, ${hm(d)}', 'кеше, ${hm(d)}');
  return tr('${m ~/ (60 * 24)} дн назад', '${m ~/ (60 * 24)} d ago', '${m ~/ (60 * 24)} күн бұрын');
}

/// Rounded dark card (radius 24, 1px border) used everywhere.
class AppCard extends StatelessWidget {
  final Widget child;
  final Color? color;
  final Color? border;
  final EdgeInsets padding;
  final double bottom;
  const AppCard({
    super.key,
    required this.child,
    this.color,
    this.border,
    this.padding = const EdgeInsets.all(20),
    this.bottom = 12,
  });

  @override
  Widget build(BuildContext context) => Appear(child: _box());

  Widget _box() => Container(
        width: double.infinity,
        margin: EdgeInsets.only(bottom: bottom),
        padding: padding,
        decoration: BoxDecoration(
          color: color ?? kCard,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: border ?? kBorder),
        ),
        child: child,
      );
}

class Banner2 extends StatelessWidget {
  final String title;
  final String text;
  final Color bg;
  final Color titleColor;
  const Banner2(
      {super.key,
      required this.title,
      required this.text,
      required this.bg,
      required this.titleColor});
  @override
  Widget build(BuildContext context) => Appear(child: _banner());

  Widget _banner() => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(20),
        decoration:
            BoxDecoration(color: bg, borderRadius: BorderRadius.circular(24)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: TextStyle(
                    fontSize: 17, fontWeight: FontWeight.w700, color: titleColor)),
            const SizedBox(height: 6),
            Text(text,
                style: const TextStyle(
                    fontSize: 15, height: 1.35, color: Color(0xFFB5B5B5))),
          ],
        ),
      );
}

class SectionLabel extends StatelessWidget {
  final String text;
  const SectionLabel(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(2, 16, 2, 10),
        child: Text(text.toUpperCase(),
            style: const TextStyle(
                fontSize: 13,
                letterSpacing: 1.0,
                fontWeight: FontWeight.w700,
                color: kMuted)),
      );
}

class OkChip extends StatelessWidget {
  final String text;
  final bool ok;
  const OkChip(this.text, {super.key, this.ok = true});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
        decoration: BoxDecoration(
            color: ok ? kOkBg : kWarningBg,
            borderRadius: BorderRadius.circular(999)),
        child: Text(text,
            style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: ok ? kLime : kWarning)),
      );
}

class LimeSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  const LimeSwitch({super.key, required this.value, this.onChanged});
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onChanged == null ? null : () => onChanged!(!value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          width: 56,
          height: 32,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: value ? kLime : const Color(0xFF3A3A3A),
            borderRadius: BorderRadius.circular(999),
          ),
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutBack,
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                  color: value ? const Color(0xFF111111) : Colors.white,
                  shape: BoxShape.circle),
            ),
          ),
        ),
      );
}

/// Round dark button 44x44 (bell, profile, back, menu).
class RoundIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final bool dot;
  const RoundIcon(this.icon, {super.key, this.onTap, this.dot = false});
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Stack(children: [
          Container(
            width: 46,
            height: 46,
            decoration: const BoxDecoration(
                color: Color(0xFF222222), shape: BoxShape.circle),
            child: Icon(icon, size: 22),
          ),
          if (dot)
            Positioned(
              top: 11,
              right: 12,
              child: Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                      color: kDanger, shape: BoxShape.circle)),
            ),
        ]),
      );
}

/// Screen header: optional back button, centered or left title, optional menu.
class ScreenHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onBack;
  final bool center;
  final bool menu;
  const ScreenHeader(this.title,
      {super.key, this.onBack, this.center = false, this.menu = false});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Row(children: [
          if (onBack != null) RoundIcon(Icons.chevron_left, onTap: onBack),
          if (onBack != null && !center) const SizedBox(width: 14),
          Expanded(
            child: Text(title,
                textAlign: center ? TextAlign.center : TextAlign.left,
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
          ),
          if (menu) const RoundIcon(Icons.more_vert),
        ]),
      );
}

class NoConnection extends StatelessWidget {
  const NoConnection({super.key});
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.cloud_off, size: 48, color: kMuted),
            const SizedBox(height: 12),
            Text(tr('Нет связи с теплицей', 'No connection to the greenhouse'), style: TextStyle(fontSize: 20)),
            SizedBox(height: 6),
            Text(tr('Данные появятся, когда соединение восстановится.', 'Data will appear when the connection is restored.'),
                textAlign: TextAlign.center, style: TextStyle(color: kMuted)),
          ]),
        ),
      );
}

class StreamView<T> extends StatelessWidget {
  final Stream<T> stream;
  final Widget Function(BuildContext context, T data) builder;
  const StreamView({super.key, required this.stream, required this.builder});
  @override
  Widget build(BuildContext context) => StreamBuilder<T>(
        stream: stream,
        builder: (context, snap) {
          if (snap.hasError) return const NoConnection();
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return builder(context, snap.data as T);
        },
      );
}

/// Dark gradient "photo" used for zone cards and the Control hero.
class ZoneArt extends StatelessWidget {
  final bool water;
  final double height;
  const ZoneArt({super.key, this.water = false, this.height = 160});
  @override
  Widget build(BuildContext context) => SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(painter: _ZonePainter(water)),
      );
}

class _ZonePainter extends CustomPainter {
  final bool water;
  _ZonePainter(this.water);
  @override
  void paint(Canvas c, Size s) {
    final rect = Offset.zero & s;
    c.drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: water
                ? [const Color(0xFF16384A), const Color(0xFF102530)]
                : [const Color(0xFF223A1C), const Color(0xFF151F13)],
          ).createShader(rect));
    if (water) {
      final p = Paint()
        ..color = const Color(0x3358A6C4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14;
      for (var i = 0; i < 3; i++) {
        final y = s.height * (0.35 + i * 0.16);
        final path = Path()..moveTo(0, y);
        for (var x = 0.0; x <= s.width; x += 4) {
          path.lineTo(x, y + 8 * (i.isEven ? 1 : -1) * (0.5 - ((x / 60) % 1)).abs());
        }
        c.drawPath(path, p);
      }
    } else {
      final tri = Path()
        ..moveTo(s.width / 2, s.height * 0.04)
        ..lineTo(s.width * 0.88, s.height)
        ..lineTo(s.width * 0.12, s.height)
        ..close();
      c.drawPath(tri, Paint()..color = const Color(0x1AFFFFFF));
    }
    c.drawRect(
        rect,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x00000000), Color(0x99000000)],
          ).createShader(rect));
  }

  @override
  bool shouldRepaint(_) => false;
}

/// true = the "Нет связи" state of the Home screen (M8).
final ValueNotifier<bool> offlineMode = ValueNotifier<bool>(false);

/// Interface language: 'ru', 'en' or 'kk'. isRu is the change signal for rebuilds.
String langCode = 'ru';
final ValueNotifier<bool> isRu = ValueNotifier<bool>(true);

void setLang(String code) {
  langCode = code;
  final r = code == 'ru';
  if (isRu.value == r) {
    // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
    isRu.notifyListeners();
  } else {
    isRu.value = r;
  }
}

String tr(String ru, String en, [String? kk]) {
  if (langCode == 'ru') return ru;
  if (langCode == 'en') return en;
  return kk ?? _kk[ru] ?? en;
}

const Map<String, String> _kk = {
  'Ресурсы': 'Ресурстар',
  'Атырау, Теплица №1': 'Атырау, №1 жылыжай',
  'Воздух в теплице': 'Жылыжайдағы ауа',
  'Вентиляция': 'Желдету',
  '2.4 м/с': '2.4 м/с',
  'Влажность': 'Ылғалдылық',
  'Переменная облачность': 'Құбылмалы бұлтты',
  ' · Пн, 24 дек · 7:30': ' · Дс, 24 желтоқсан · 7:30',
  'Влажность почвы': 'Топырақ ылғалдылығы',
  'норма 30–60%': 'қалыпты 30–60%',
  'ниже нормы': 'нормадан төмен',
  'Освещённость': 'Жарықтандыру',
  'достаточно': 'жеткілікті',
  'Быстрый доступ': 'Жылдам қолжетімділік',
  'Почва': 'Топырақ',
  'Полив': 'Суару',
  'Темп.': 'Темп.',
  'Бассейн': 'Бассейн',
  'Ещё': 'Тағы',
  'Наши зоны': 'Біздің аймақтар',
  'Теплица — Цветы': 'Жылыжай — Гүлдер',
  'Теплица — Рассада': 'Жылыжай — Көшет',
  '24°C · 70% влажности': '24°C · 70% ылғалдылық',
  'Влажность воздуха выше нормы': 'Ауа ылғалдылығы нормадан жоғары',
  'Нет связи с теплицей': 'Жылыжаймен байланыс жоқ',
  'Показаны последние данные.\nОбновлено 10 мин назад': 'Соңғы деректер көрсетілген.\n10 мин бұрын жаңартылды',
  'Повторить': 'Қайталау',
  'История и отчёты': 'Тарих және есептер',
  'Обновление данных': 'Деректерді жаңарту',
  'Данные обновляются автоматически каждые 30 секунд': 'Деректер әр 30 секунд сайын автоматты түрде жаңарады',
  'Обновить сейчас': 'Қазір жаңарту',
  'Всего зон': 'Барлық аймақ',
  '↑ 1 к прошлому сезону': '↑ өткен маусымнан 1-ге көп',
  '1 240 л': '1 240 л',
  'Расход воды сегодня': 'Бүгінгі су шығыны',
  '↓ 18% ко вчера': '↓ кешегіден 18% аз',
  'Индекс здоровья растений': 'Өсімдік денсаулығының индексі',
  '↑ 6.3% — хорошее состояние': '↑ 6.3% — жақсы жағдай',
  'Активные тревоги': 'Белсенді ескертулер',
  '↓ 25% ко вчера': '↓ кешегіден 25% аз',
  'Температура воздуха': 'Ауа температурасы',
  'Замечено за неделю': 'Апта ішінде байқалды',
  'Заштрихованные дни — влажность почвы отклонялась от нормы.': 'Штрихталған күндері топырақ ылғалдылығы нормадан ауытқыды.',
  'в среднем': 'орташа',
  'День': 'Күн',
  'Неделя': 'Апта',
  'Месяц': 'Ай',
  'Время суток': 'Тәулік уақыты',
  'Недели месяца': 'Ай апталары',
  'Влажность, %': 'Ылғалдылық, %',
  'Теплица — Цветы, секция А': 'Жылыжай — Гүлдер, А секциясы',
  'Автополив поддерживает влажность почвы в норме': 'Автосуару топырақ ылғалдылығын қалыпты ұстайды',
  'Полив каждые 3 часа': 'Әр 3 сағат сайын суару',
  'Авто': 'Авто',
  'Влажность воздуха': 'Ауа ылғалдылығы',
  'Статус: стабильно': 'Күйі: тұрақты',
  'Обогрев': 'Жылыту',
  'Включён · нагрев до 22°C': 'Қосулы · 22°C дейін жылыту',
  'Выключен': 'Өшірулі',
  'Нет связи с теплицей?': 'Жылыжаймен байланыс жоқ па?',
  'Приложение переходит в безопасный режим и покажет «нет данных» вместо старых значений — ничего не включится само.': 'Қолданба қауіпсіз режимге өтіп, ескі мәндердің орнына «деректер жоқ» деп көрсетеді — ештеңе өздігінен қосылмайды.',
  'Вкл': 'Қосулы',
  'Выкл': 'Өшірулі',
  'Длительность полива': 'Суару ұзақтығы',
  'Порог влажности почвы': 'Топырақ ылғалдылығының шегі',
  'Наша отличительная функция: бассейн встроен в теплицу, поэтому его качество воды и влажность связаны с климатом растений.': 'Біздің ерекшелігіміз: бассейн жылыжайға кіріктірілген, сондықтан оның су сапасы мен ылғалдылығы өсімдіктер климатымен байланысты.',
  'pH воды': 'Судың pH',
  'Хлор': 'Хлор',
  'норма 1.0–1.5': 'қалыпты 1.0–1.5',
  'Температура воды': 'Су температурасы',
  'Баланс влажности': 'Ылғалдылық балансы',
  'Испарение бассейна подняло влажность теплицы. Вентиляция автоматически увеличена на 15%, чтобы растения не пострадали от плесени.': 'Бассейннің булануы жылыжай ылғалдылығын көтерді. Өсімдіктерге зең тимеуі үшін желдету автоматты түрде 15%-ға күшейтілді.',
  'Экономия ресурсов за неделю': 'Апталық ресурс үнемдеу',
  'Вода': 'Су',
  'Энергия': 'Энергия',
  '340 ₸': '340 ₸',
  'По сравнению с ручным режимом без автоматизации': 'Автоматтандырусыз қолмен басқару режимімен салыстырғанда',
  'норма': 'қалыпты',
  'вне нормы': 'нормадан тыс',
  'Уведомления': 'Хабарландырулар',
  'Больше уведомлений нет': 'Басқа хабарландыру жоқ',
  'Открыть окно': 'Терезені ашу',
  'Посмотреть бассейн': 'Бассейнді қарау',
  'Теплица и бассейн — под одним контролем': 'Жылыжай мен бассейн — бір бақылауда',
  'Логин': 'Логин',
  'Пароль': 'Құпия сөз',
  'Войти': 'Кіру',
  'Забыли пароль?': 'Құпия сөзді ұмыттыңыз ба?',
  'Доступ только к своей теплице — данные видит только владелец аккаунта': 'Тек өз жылыжайыңызға қолжетімділік — деректерді тек аккаунт иесі көреді',
  'только что': 'дәл қазір',
  'Данные появятся, когда соединение восстановится.': 'Байланыс қалпына келгенде деректер пайда болады.',
  'Настройки': 'Баптаулар',
  'Пороговые значения': 'Шекті мәндер',
  'Расписание полива': 'Суару кестесі',
  'Язык интерфейса': 'Интерфейс тілі',
  'Утро': 'Таң',
  'Вечер': 'Кеш',
  'Темп. воздуха, мин': 'Ауа темп., мин',
  'Темп. воздуха, макс': 'Ауа темп., макс',
  'Влажность почвы, мин': 'Топырақ ылғалдылығы, мин',
  'Влажность воздуха, макс': 'Ауа ылғалдылығы, макс',
  'pH бассейна, мин': 'Бассейн pH, мин',
  'pH бассейна, макс': 'Бассейн pH, макс',
  'Отмена': 'Бас тарту',
  'Сохранить': 'Сақтау',
  'Главная': 'Басты бет',
  'История': 'Тарих',
  'Управление': 'Басқару',
  'Теплица': 'Жылыжай',
  'Язык': 'Тіл',
  'Выйти': 'Шығу',
  'Восстановление пароля': 'Құпия сөзді қалпына келтіру',
  'Мы отправим ссылку для сброса пароля на вашу почту.': 'Құпия сөзді қалпына келтіру сілтемесін поштаңызға жібереміз.',
  'Отправить': 'Жіберу',
  'Пользователь не найден': 'Пайдаланушы табылмады',
  'Неверный email': 'Email қате',
  'Нет связи': 'Байланыс жоқ',
};


/// Fade + slide-up entrance. [index] delays it a little for a stagger effect.
class Appear extends StatelessWidget {
  final Widget child;
  final int index;
  const Appear({super.key, required this.child, this.index = 0});
  @override
  Widget build(BuildContext context) {
    final total = 380 + index * 70;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(index * 70 / total, 1, curve: Curves.easeOutCubic),
      builder: (_, v, ch) => Opacity(
        opacity: v,
        child: Transform.translate(offset: Offset(0, 18 * (1 - v)), child: ch),
      ),
      child: child,
    );
  }
}

/// Slight scale-down while the finger is on the child.
class Pressable extends StatefulWidget {
  final Widget child;
  const Pressable({super.key, required this.child});
  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;
  @override
  Widget build(BuildContext context) => Listener(
        onPointerDown: (_) => setState(() => _down = true),
        onPointerUp: (_) => setState(() => _down = false),
        onPointerCancel: (_) => setState(() => _down = false),
        child: AnimatedScale(
          scale: _down ? 0.96 : 1,
          duration: const Duration(milliseconds: 120),
          child: widget.child,
        ),
      );
}


/// Photo from assets; shows the drawn placeholder if the file is missing.
class PhotoArt extends StatelessWidget {
  final String asset;
  final bool water;
  final double height;
  const PhotoArt({super.key, required this.asset, this.water = false, this.height = 160});
  @override
  Widget build(BuildContext context) => SizedBox(
        height: height,
        width: double.infinity,
        child: Stack(fit: StackFit.expand, children: [
          Image.asset(asset,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => ZoneArt(water: water, height: height)),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x00000000), Color(0xB3000000)],
                stops: [0.45, 1],
              ),
            ),
          ),
        ]),
      );
}


/// Card with a photo background (tries each asset in order) and a dark overlay.
class PhotoBg extends StatelessWidget {
  final List<String> assets;
  final Alignment alignment;
  final EdgeInsets padding;
  final double? height;
  final double bottom;
  final double dim;
  final Widget child;
  const PhotoBg({
    super.key,
    required this.assets,
    required this.child,
    this.alignment = Alignment.center,
    this.padding = const EdgeInsets.all(20),
    this.height,
    this.bottom = 0,
    this.dim = 0.55,
  });

  Widget _img(int i) => i >= assets.length
      ? Container(color: kCard)
      : Image.asset(assets[i],
          fit: BoxFit.cover,
          alignment: alignment,
          errorBuilder: (_, __, ___) => _img(i + 1));

  @override
  Widget build(BuildContext context) => Container(
        height: height,
        width: double.infinity,
        margin: EdgeInsets.only(bottom: bottom),
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: kBorder),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(children: [
            Positioned.fill(child: _img(0)),
            Positioned.fill(child: ColoredBox(color: Colors.black.withOpacity(dim))),
            Padding(padding: padding, child: child),
          ]),
        ),
      );
}


/// Dark card with a soft colour glow in the corner and a faint icon watermark.
class GlowCard extends StatelessWidget {
  final Color tint;
  final IconData? mark;
  final EdgeInsets padding;
  final double? height;
  final double bottom;
  final Widget child;
  const GlowCard({
    super.key,
    required this.tint,
    required this.child,
    this.mark,
    this.padding = const EdgeInsets.all(20),
    this.height,
    this.bottom = 0,
  });

  @override
  Widget build(BuildContext context) => Container(
        height: height,
        width: double.infinity,
        margin: EdgeInsets.only(bottom: bottom),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: kBorder),
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [tint.withOpacity(0.20), kCard, kCard],
            stops: const [0, 0.6, 1],
          ),
        ),
        child: Stack(children: [
          if (mark != null)
            Positioned(
              right: -16,
              bottom: -22,
              child: Icon(mark, size: 120, color: tint.withOpacity(0.07)),
            ),
          Padding(padding: padding, child: child),
        ]),
      );
}

/// Zone shown on the Control screen: 0 greenhouse, 1 pool, 2 seedlings.
final ValueNotifier<int> controlZone = ValueNotifier<int>(0);


final GlobalKey<ScaffoldMessengerState> messengerKey = GlobalKey<ScaffoldMessengerState>();

String _deviceName(String id) {
  switch (id) {
    case 'irrigation':
      return tr('Полив', 'Irrigation', 'Суару');
    case 'ventilation':
      return tr('Вентиляция', 'Ventilation', 'Желдету');
    case 'heating':
      return tr('Обогрев', 'Heating', 'Жылыту');
    case 'poolHeater':
      return tr('Нагрев бассейна', 'Pool heater', 'Бассейн жылытқышы');
    case 'seedIrrigation':
      return tr('Полив рассады', 'Seedling irrigation', 'Көшет суару');
    case 'seedHeating':
      return tr('Обогрев рассады', 'Seedling heating', 'Көшет жылыту');
    default:
      return id;
  }
}

void _say(String m, {bool error = false}) {
  final st = messengerKey.currentState;
  if (st == null) return;
  st
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(m, style: TextStyle(fontWeight: FontWeight.w600)),
      backgroundColor: error ? kDangerBg : kOkBg,
      behavior: SnackBarBehavior.floating,
      margin: EdgeInsets.fromLTRB(20, 0, 20, 96),
      duration: Duration(seconds: 2),
    ));
}

/// M3: writes the new device state to Firestore (must finish within 5 s) and
/// shows a confirmation. The switch itself follows the database.
Future<void> switchDevice(String id, bool on) async {
  final name = _deviceName(id);
  try {
    await DeviceRepository().setDevice(id, on).timeout(Duration(seconds: 5));
    _say('$name: ${on ? tr('включено', 'on', 'қосылды') : tr('выключено', 'off', 'өшірілді')}');
  } on TimeoutException {
    _say(tr('$name: нет подтверждения от сервера, изменение сохранится при появлении сети',
        '$name: no confirmation from the server, the change will sync when the network returns',
        '$name: сервер растамады, желі пайда болғанда сақталады'), error: true);
  } catch (_) {
    _say(tr('$name: не удалось изменить', '$name: could not change', '$name: өзгерту мүмкін болмады'), error: true);
  }
}
