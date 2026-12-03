import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'control_screen.dart';
import 'dashboard_screen.dart';
import 'history_screen.dart';
import 'resources_screen.dart';
import '../widgets/account_dialogs.dart';
import 'settings_screen.dart';

/// Tabs: 0 Home, 1 History, 2 Control, 3 Pool, 4 Settings (as in Figma).
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  /// Switch tab from any child screen.
  static void goTo(BuildContext context, int i) =>
      context.findAncestorStateOfType<_AppShellState>()?.setTab(i);

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;
  bool _argRead = false;

  void setTab(int i) => setState(() => _index = i);

  static const _items = [
    (Icons.home_outlined, 'Главная', 'Home'),
    (Icons.bar_chart_rounded, 'История', 'History'),
    (Icons.tune, 'Управление', 'Control'),
    (Icons.eco_outlined, 'Ресурсы', 'Resources'),
    (Icons.wb_sunny_outlined, 'Настройки', 'Settings'),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_argRead) {
      final a = ModalRoute.of(context)?.settings.arguments;
      if (a is int && a >= 0 && a < 5) _index = a;
      if (a == 12) {
        _index = 2;
        WidgetsBinding.instance.addPostFrameCallback((_) => controlZone.value = 1);
      }
      _argRead = true;
    }
  }

  // A tab fades and slides in when selected, and rebuilds on language change.
  Widget _tab(int i, Widget Function() make) {
    final sel = i == _index;
    return Positioned.fill(
        child: IgnorePointer(
      ignoring: !sel,
      child: AnimatedOpacity(
        opacity: sel ? 1 : 0,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
        child: AnimatedSlide(
          offset: sel ? Offset.zero : const Offset(0, 0.02),
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOut,
          child: ValueListenableBuilder<bool>(
            valueListenable: isRu,
            builder: (_, __, ___) => make(),
          ),
        ),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onHorizontalDragEnd: (d) {
            final v = d.primaryVelocity ?? 0;
            if (v < -350 && _index < 4) setTab(_index + 1);
            if (v > 350 && _index > 0) setTab(_index - 1);
          },
          child: Stack(children: [
          _tab(0, () => DashboardScreen()),
          _tab(1, () => HistoryScreen()),
          _tab(2, () => ControlScreen()),
          _tab(3, () => ResourcesScreen()),
          _tab(4, () => SettingsScreen()),
          Positioned.fill(
            child: Align(
              alignment: Alignment(1, 0.55),
              child: GestureDetector(
                onTap: () => showAssistant(context),
                child: Container(
                  width: 36,
                  height: 56,
                  decoration: BoxDecoration(
                    color: kLime,
                    borderRadius: BorderRadius.horizontal(left: Radius.circular(18)),
                    boxShadow: [BoxShadow(color: Color(0x66000000), blurRadius: 12)],
                  ),
                  child: Icon(Icons.auto_awesome, color: Colors.black, size: 20),
                ),
              ),
            ),
          ),
        ])),
      ),
      bottomNavigationBar: ValueListenableBuilder<bool>(
        valueListenable: isRu,
        builder: (_, __, ___) => Container(
          decoration: const BoxDecoration(
            color: kNavBg,
            border: Border(top: BorderSide(color: Color(0xFF222222))),
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: 68,
              child: Row(children: [
                for (var i = 0; i < _items.length; i++)
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => setTab(i),
                      child: _navItem(i),
                    ),
                  ),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _navItem(int i) {
    final sel = i == _index;
    final color = sel ? kLime : kMuted;
    return TweenAnimationBuilder<Color?>(
      tween: ColorTween(end: color),
      duration: const Duration(milliseconds: 250),
      builder: (_, c, __) => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedScale(
            scale: sel ? 1.15 : 1,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutBack,
            child: Icon(_items[i].$1, size: 26, color: c),
          ),
          const SizedBox(height: 4),
          Text(tr(_items[i].$2, _items[i].$3),
              style: TextStyle(fontSize: 12, color: c)),
        ],
      ),
    );
  }
}
