import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:auto_route/src/router/widgets/eager_page_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leak_tracker_flutter_testing/leak_tracker_flutter_testing.dart';
import 'package:material_ui/material_ui.dart';

import 'router_test_utils.dart';

/// Regression tests for objects `auto_route` creates and used to leave behind.
///
/// Leak tracking fails the test if a new leak appears, and the explicit
/// `addListener` assertions fail deterministically when an object was not
/// disposed.
void main() {
  // Flutter's page transitions create `CurvedAnimation`s that outlive the
  // widget in tests; they are not created by auto_route.
  final leakSettings = LeakTesting.settings
      .withTrackedAll()
      .withIgnored(notDisposed: {'CurvedAnimation': 1});

  testWidgets(
    'AutoTabView disposes its PageController',
    (tester) async {
      final router = _TabsRouter();
      addTearDown(router.dispose);

      await pumpRouterApp(tester, router);
      final pageController = tester
          .widget<EagerPageView>(find.byType(EagerPageView))
          .controller;

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();

      expect(() => pageController.addListener(() {}), throwsFlutterError);
    },
    experimentalLeakTesting: leakSettings,
  );

  testWidgets(
    'disposing the router disposes the objects it creates',
    (tester) async {
      final router = _TabsRouter();
      final reevaluateListenable = ReevaluateListenable.stream(
        const Stream<void>.empty(),
      );
      final config = router.config(
        reevaluateListenable: reevaluateListenable,
      );
      final delegate = config.routerDelegate as AutoRouterDelegate;
      final provider = config.routeInformationProvider!;
      final history = router.navigationHistory;
      final guardObserver = router.activeGuardObserver;

      await pumpRouterConfigApp(tester, config);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      router.dispose();

      expect(() => delegate.addListener(() {}), throwsFlutterError);
      expect(() => provider.addListener(() {}), throwsFlutterError);
      expect(() => history.addListener(() {}), throwsFlutterError);
      expect(() => guardObserver.addListener(() {}), throwsFlutterError);
      expect(() => reevaluateListenable.addListener(() {}), throwsFlutterError);
    },
    experimentalLeakTesting: leakSettings,
  );

  testWidgets(
    'config replaces and disposes the previous reevaluate listenable',
    (tester) async {
      final router = _TabsRouter();
      addTearDown(router.dispose);
      final first = ReevaluateListenable.stream(const Stream<void>.empty());
      final second = ReevaluateListenable.stream(const Stream<void>.empty());

      await pumpRouterConfigApp(
        tester,
        router.config(reevaluateListenable: first),
      );
      await pumpRouterConfigApp(
        tester,
        router.config(reevaluateListenable: second),
      );

      expect(() => first.addListener(() {}), throwsFlutterError);
      expect(() => second.addListener(() {}), returnsNormally);
    },
    experimentalLeakTesting: leakSettings,
  );
}

class _TabsRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
        AutoRoute(
          initial: true,
          page: _TabsRoute.page,
          children: [
            AutoRoute(page: PageInfo('TabOne', builder: _buildFirstTab)),
            AutoRoute(page: PageInfo('TabTwo', builder: _buildSecondTab)),
          ],
        ),
      ];
}

class _TabsRoute extends PageRouteInfo<void> {
  const _TabsRoute() : super('TabsRoute');

  static const String name = 'TabsRoute';

  static final PageInfo page = PageInfo(
    name,
    builder: (_) => AutoTabsRouter.tabBar(
      routes: const [
        PageRouteInfo('TabOne'),
        PageRouteInfo('TabTwo'),
      ],
      builder: (_, child, __) => child,
    ),
  );
}

Widget _buildFirstTab(RouteData data) => const Text('TabOne');
Widget _buildSecondTab(RouteData data) => const Text('TabTwo');
