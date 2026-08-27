import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_theme.dart';
import '../../research/ui/history_page.dart';
import '../../research/ui/home_page.dart';
import '../../settings/ui/settings_page.dart';

final class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

final class _AppShellState extends State<AppShell> {
  late final PageController _pageController;
  int _index = 0;

  static const _pages = [HomePage(), HistoryPage(), SettingsPage()];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _selectPage(int value) {
    if (value == _index) return;
    HapticFeedback.selectionClick();
    setState(() => _index = value);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      _pageController.jumpToPage(value);
      return;
    }
    _pageController.animateToPage(
      value,
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: PageView(
      controller: _pageController,
      physics: const NeverScrollableScrollPhysics(),
      children: _pages,
    ),
    bottomNavigationBar: AnimatedBottomNavigation(
      selectedIndex: _index,
      onSelected: _selectPage,
    ),
  );
}

final class AnimatedBottomNavigation extends StatelessWidget {
  const AnimatedBottomNavigation({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static const _items = [
    _NavigationItem(
      label: 'الرئيسية',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
    ),
    _NavigationItem(
      label: 'السجل',
      icon: Icons.history_rounded,
      selectedIcon: Icons.history_rounded,
    ),
    _NavigationItem(
      label: 'الإعدادات',
      icon: Icons.tune_rounded,
      selectedIcon: Icons.tune_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 320);
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppTheme.background,
        border: Border(top: BorderSide(color: AppTheme.line)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 72,
          child: Stack(
            children: [
              AnimatedAlign(
                duration: duration,
                curve: Curves.easeOutCubic,
                alignment: Alignment(switch (selectedIndex) {
                  0 => 1,
                  1 => 0,
                  _ => -1,
                }, -1),
                child: FractionallySizedBox(
                  widthFactor: 1 / _items.length,
                  child: const Align(
                    alignment: Alignment.topCenter,
                    child: SizedBox(
                      width: 40,
                      height: 3,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppTheme.accent,
                          borderRadius: BorderRadius.vertical(
                            bottom: Radius.circular(3),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  for (var index = 0; index < _items.length; index++)
                    Expanded(
                      child: _NavigationButton(
                        item: _items[index],
                        selected: selectedIndex == index,
                        duration: duration,
                        onPressed: () => onSelected(index),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _NavigationButton extends StatefulWidget {
  const _NavigationButton({
    required this.item,
    required this.selected,
    required this.duration,
    required this.onPressed,
  });

  final _NavigationItem item;
  final bool selected;
  final Duration duration;
  final VoidCallback onPressed;

  @override
  State<_NavigationButton> createState() => _NavigationButtonState();
}

final class _NavigationButtonState extends State<_NavigationButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: widget.selected,
    label: widget.item.label,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onPressed,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.92 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              scale: widget.selected ? 1.1 : 1,
              duration: widget.duration,
              curve: Curves.easeOutBack,
              child: AnimatedSwitcher(
                duration: widget.duration,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(scale: animation, child: child),
                ),
                child: Icon(
                  widget.selected ? widget.item.selectedIcon : widget.item.icon,
                  key: ValueKey(widget.selected),
                  size: 24,
                  color: widget.selected ? AppTheme.accent : AppTheme.muted,
                ),
              ),
            ),
            const SizedBox(height: 4),
            AnimatedDefaultTextStyle(
              duration: widget.duration,
              curve: Curves.easeOut,
              style: TextStyle(
                color: widget.selected ? AppTheme.accent : AppTheme.muted,
                fontSize: widget.selected ? 12.5 : 12,
                fontWeight: widget.selected ? FontWeight.w700 : FontWeight.w500,
              ),
              child: Text(widget.item.label),
            ),
          ],
        ),
      ),
    ),
  );
}

final class _NavigationItem {
  const _NavigationItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}
