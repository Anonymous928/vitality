import 'package:afterglow/core/brand.dart';
import 'package:afterglow/core/theme.dart';
import 'package:afterglow/data/app_settings.dart';
import 'package:afterglow/data/providers.dart';
import 'package:afterglow/features/coming_soon/coming_soon.dart';
import 'package:afterglow/features/learn/learn_screen.dart';
import 'package:afterglow/features/shell/app_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

/// Mirrors the shell and coming-soon routes in app.dart, minus the
/// platform side effects of routerProvider.
GoRouter _router(String initial) => GoRouter(
  initialLocation: initial,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (_, _, shell) => AppShell(shell: shell),
      branches: [
        for (final p in ['/today', '/calendar', '/insights'])
          StatefulShellBranch(
            routes: [GoRoute(path: p, builder: (_, _) => Text('page $p'))],
          ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/learn', builder: (_, _) => const LearnScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/chat',
              builder: (context, _) => ComingSoonView(
                featureTitle: UpcomingFeature.chatRoom.title,
                description: UpcomingFeature.chatRoom.description,
                icon: UpcomingFeature.chatRoom.icon,
                onBack: () => AppShell.returnToPreviousTab(context),
              ),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/coming-soon/:feature',
      builder: (_, state) => ComingSoonScreen(
        feature: UpcomingFeature.values.byName(
          state.pathParameters['feature']!,
        ),
      ),
    ),
  ],
);

Future<void> _pumpApp(WidgetTester tester, String initial) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        initialSettingsProvider.overrideWithValue(const AppSettings()),
      ],
      child: MaterialApp.router(
        theme: buildTheme(Brightness.light),
        routerConfig: _router(initial),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return (la > lb ? la + 0.05 : lb + 0.05) / (la > lb ? lb + 0.05 : la + 0.05);
}

void main() {
  // Real Roboto metrics (the test default, Ahem, draws every glyph as a
  // square), so label-fit checks match a phone.
  setUpAll(() async {
    final roboto = FontLoader('Roboto')
      ..addFont(rootBundle.load('assets/fonts/Roboto-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Roboto-Bold.ttf'));
    await roboto.load();
  });

  testWidgets('header shows the logo with the wordmark on Today', (
    tester,
  ) async {
    await _pumpApp(tester, '/today');
    final logo = find.byWidgetPredicate(
      (w) => w is Image && w.image is ResizeImage,
    );
    expect(logo, findsOneWidget);
    expect(tester.getSize(logo).height, 30);
    expect(find.text(appName), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('5 tab labels stay on one line on a 320dp phone, large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(840, 1400);
    tester.view.devicePixelRatio = 2.625;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _pumpApp(tester, '/today');

    Size label(String l) => tester.getSize(
      find.descendant(of: find.byType(NavigationBar), matching: find.text(l)),
    );
    final oneLine = label('Today').height;
    for (final l in ['Calendar', 'Insights', 'Learn', 'Chat Room']) {
      expect(label(l).height, oneLine, reason: '"$l" wrapped');
    }
    // The badge stays on screen.
    expect(tester.getRect(find.text('Soon')).right, lessThanOrEqualTo(320));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Chat Room tab shows coming soon and goes back', (tester) async {
    await _pumpApp(tester, '/today');
    expect(find.text('Soon'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu_book_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.chat_bubble_outline));
    await tester.pumpAndSettle();

    expect(find.text('Chat Room is on its way'), findsOneWidget);
    expect(find.text('Coming soon'), findsOneWidget);

    await tester.tap(find.text('Go back'));
    await tester.pumpAndSettle();
    // Back on Learn, the tab the user came from.
    expect(find.text('Evidence library'), findsOneWidget);
    expect(find.text('Chat Room is on its way'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Learn coming-soon rows are tappable and show a badge', (
    tester,
  ) async {
    await _pumpApp(tester, '/learn');
    // Badge replaces the chevron on the three unfinished sections.
    expect(find.text('Coming soon'), findsNWidgets(3));
    expect(find.byIcon(Icons.chevron_right), findsNWidgets(3));

    await tester.tap(find.text('Partner space'));
    await tester.pumpAndSettle();
    expect(find.text('Partner space is on its way'), findsOneWidget);
    expect(find.text(UpcomingFeature.partnerSpace.description), findsOneWidget);

    await tester.tap(find.text('Go back'));
    await tester.pumpAndSettle();
    expect(find.text('Evidence library'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('brand tokens meet WCAG AA contrast in both themes', () {
    for (final b in [BrandColors.light, BrandColors.dark]) {
      expect(_contrast(b.accent, b.barSurface), greaterThanOrEqualTo(4.5));
      expect(_contrast(b.muted, b.barSurface), greaterThanOrEqualTo(4.5));
      expect(_contrast(b.accent, b.activePill), greaterThanOrEqualTo(4.5));
      expect(_contrast(b.onAccent, b.accent), greaterThanOrEqualTo(4.5));
    }
  });
}
