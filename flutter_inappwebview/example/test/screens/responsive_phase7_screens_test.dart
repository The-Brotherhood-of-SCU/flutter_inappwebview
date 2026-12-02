import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_inappwebview_example/providers/event_log_provider.dart';
import 'package:flutter_inappwebview_example/screens/advanced/service_controllers_screen.dart';
import 'package:flutter_inappwebview_example/screens/storage/cookie_manager_screen.dart';
import 'package:flutter_inappwebview_example/screens/support_matrix/platform_comparison_screen.dart';
import 'package:flutter_inappwebview_example/screens/support_matrix/support_matrix_screen.dart';

import '../test_helpers/mock_inappwebview_platform.dart';
import '../test_helpers/test_provider_wrapper.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    MockInAppWebViewPlatform.initialize();
  });

  Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
    MockInAppWebViewPlatform.initialize();
    await tester.pumpWidget(screen);
    await tester.pump(const Duration(milliseconds: 100));
  }

  Future<void> clearScreen(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 50));
  }

  void setViewport(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('test_all_screens_mobile_no_overflow', (tester) async {
    setViewport(tester, const Size(360, 700));
    await pumpScreen(tester, const MaterialApp(home: SupportMatrixScreen()));
    expect(tester.takeException(), isNull, reason: 'SupportMatrixScreen');
    await clearScreen(tester);

    await pumpScreen(
      tester,
      const MaterialApp(home: PlatformComparisonScreen()),
    );
    expect(tester.takeException(), isNull, reason: 'PlatformComparisonScreen');
    await clearScreen(tester);

    await pumpScreen(tester, const MaterialApp(home: CookieManagerScreen()));
    expect(tester.takeException(), isNull, reason: 'CookieManagerScreen');
    await clearScreen(tester);

    await pumpScreen(
      tester,
      MaterialApp(
        home: TestProviderWrapper(
          eventLogProvider: EventLogProvider(),
          child: const ServiceControllersScreen(),
        ),
      ),
    );
    expect(tester.takeException(), isNull, reason: 'ServiceControllersScreen');
    await clearScreen(tester);
  });

  testWidgets('test_all_screens_tablet_layout', (tester) async {
    setViewport(tester, const Size(800, 900));

    await pumpScreen(tester, const MaterialApp(home: SupportMatrixScreen()));
    expect(find.byKey(const Key('support_matrix_summary_row')), findsOneWidget);
    await clearScreen(tester);

    await pumpScreen(
      tester,
      const MaterialApp(home: PlatformComparisonScreen()),
    );
    expect(
      find.byKey(const Key('platform_comparison_selectors_row')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('platform_comparison_stats_row')),
      findsOneWidget,
    );
    await clearScreen(tester);

    await pumpScreen(tester, const MaterialApp(home: CookieManagerScreen()));
    expect(find.byKey(const Key('cookie_manager_url_row')), findsOneWidget);
    await clearScreen(tester);

    await pumpScreen(
      tester,
      MaterialApp(
        home: TestProviderWrapper(
          eventLogProvider: EventLogProvider(),
          child: const ServiceControllersScreen(),
        ),
      ),
    );
    await tester.ensureVisible(
      find.widgetWithText(ExpansionTile, 'ProxyController'),
    );
    await tester.tap(find.widgetWithText(ExpansionTile, 'ProxyController'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      find.byKey(const Key('service_controllers_proxy_row')),
      findsOneWidget,
    );
    await clearScreen(tester);
  });
}
