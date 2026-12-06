import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/brand.dart';
import '../../core/brand_logo.dart';
import '../../core/theme.dart';
import '../../data/providers.dart';
import '../lock/lock_gate.dart';

/// Material 3 bottom navigation (PRD §7.2). Each tab keeps its own
/// navigation stack and scroll position via StatefulShellRoute.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  /// Branch index of the Chat Room tab (a coming-soon placeholder).
  static const chatIndex = 4;

  /// Leaves a placeholder tab for the tab the user came from.
  static void returnToPreviousTab(BuildContext context) =>
      context.findAncestorStateOfType<_AppShellState>()?._returnToPrevious();

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  /// Header titles; also the tab labels.
  static const _titles = [
    'Today',
    'Calendar',
    'Insights',
    'Learn',
    'Chat Room',
  ];

  int _previousIndex = 0;

  void _select(int i) {
    final current = widget.shell.currentIndex;
    if (i != current && current != AppShell.chatIndex) _previousIndex = current;
    widget.shell.goBranch(i, initialLocation: i == current);
  }

  void _returnToPrevious() => widget.shell.goBranch(_previousIndex);

  /// Largest text scale at which every tab label still fits on one line.
  /// Five tabs on a narrow phone with large text would otherwise wrap
  /// mid-word ("Calenda r"). NavigationBar itself caps labels at 1.3x.
  double _labelScaleLimit(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.labelMedium!.merge(
      theme.navigationBarTheme.labelTextStyle?.resolve({WidgetState.selected}),
    );
    final perTab = MediaQuery.sizeOf(context).width / _titles.length - 8;
    var widest = 0.0;
    for (final t in _titles) {
      final p = TextPainter(
        text: TextSpan(text: t, style: style),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();
      widest = math.max(widest, p.width);
      p.dispose();
    }
    return (perTab / widest).clamp(1.0, 1.3);
  }

  @override
  Widget build(BuildContext context) {
    final lockOn = ref.watch(settingsProvider.select((s) => s.appLock));
    final brand = BrandColors.of(context);
    final index = widget.shell.currentIndex;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            const BrandLogo(),
            const SizedBox(width: 10),
            Flexible(
              child: index == 0
                  // Home: logo + wordmark.
                  ? const Text(
                      appName,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2,
                      ),
                    )
                  : Text(_titles[index], overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
        actions: [
          if (lockOn)
            IconButton(
              tooltip: 'Lock now',
              icon: const Icon(Icons.lock_outline),
              onPressed: () => ref.read(lockedProvider.notifier).lock(),
            ),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: widget.shell,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: brand.border)),
        ),
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: _labelScaleLimit(context),
          child: NavigationBar(
            selectedIndex: index,
            onDestinationSelected: _select,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.today_outlined),
                selectedIcon: Icon(Icons.today),
                label: 'Today',
              ),
              NavigationDestination(
                icon: Icon(Icons.calendar_month_outlined),
                selectedIcon: Icon(Icons.calendar_month),
                label: 'Calendar',
              ),
              NavigationDestination(
                icon: Icon(Icons.insights_outlined),
                selectedIcon: Icon(Icons.insights),
                label: 'Insights',
              ),
              NavigationDestination(
                icon: Icon(Icons.menu_book_outlined),
                selectedIcon: Icon(Icons.menu_book),
                label: 'Learn',
              ),
              // A full "Coming soon" pill can't fit a 5-tab bar on a 360dp
              // phone, so the badge says "Soon" and the tooltip says the rest.
              NavigationDestination(
                icon: _SoonIcon(Icons.chat_bubble_outline),
                selectedIcon: _SoonIcon(Icons.chat_bubble),
                label: 'Chat Room',
                tooltip: 'Chat Room (coming soon)',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Icon with a compact "Soon" badge. Nudged inward from the default offset
/// and held at 1x text size so it stays inside the last tab, even on a
/// 320dp phone with large text (the tooltip still says "coming soon").
class _SoonIcon extends StatelessWidget {
  const _SoonIcon(this.icon);
  final IconData icon;

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: 1,
    child: Badge(
      label: const Text('Soon'),
      offset: const Offset(-2, -4),
      child: Icon(icon),
    ),
  );
}
