import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../router_test_utils.dart';

Future<void> _pumpTabs(WidgetTester tester, Widget host) async {
  final router = RootStackRouter.build(routes: [
    AutoRoute(
      path: '/',
      page: PageInfo('HostRoute', builder: (_) => host),
      children: [
        for (var i = 0; i < 3; i++)
          AutoRoute(
            path: i == 0 ? '' : 'tab$i',
            page: PageInfo('Tab$i', builder: (_) => Text('Page $i')),
          ),
      ],
    ),
  ]);
  addTearDown(router.dispose);
  await pumpRouterApp(tester, router);
}

void main() {
  for (final (name, host, enabledHost) in [
    ('pageView', const AutoTabsRouter.pageView(), const AutoTabsRouter.pageView(allowImplicitScrolling: true)),
    ('tabBar', const AutoTabsRouter.tabBar(), const AutoTabsRouter.tabBar(allowImplicitScrolling: true)),
  ]) {
    testWidgets('$name exposes the first tab to accessibility after returning from the last tab', (tester) async {
      await _pumpTabs(tester, host);
      final tabs = AutoTabsRouter.of(tester.element(find.text('Page 0')));
      for (final index in [2, 0]) {
        tabs.setActiveIndex(index);
        await tester.pumpAndSettle();
        expect(find.bySemanticsLabel('Page $index'), findsOneWidget);
      }
      expect(tester.widget<Scrollable>(find.byType(Scrollable)).physics?.allowImplicitScrolling, isFalse);
      expect(tester.widget<Viewport>(find.byType(Viewport)).scrollCacheExtent, const ScrollCacheExtent.viewport(0));
    });

    testWidgets('$name caches one viewport per side when implicit scrolling is enabled', (tester) async {
      await _pumpTabs(tester, enabledHost);
      expect(tester.widget<Scrollable>(find.byType(Scrollable)).physics?.allowImplicitScrolling, isTrue);
      expect(tester.widget<Viewport>(find.byType(Viewport)).scrollCacheExtent, const ScrollCacheExtent.viewport(1));
    });
  }
}
