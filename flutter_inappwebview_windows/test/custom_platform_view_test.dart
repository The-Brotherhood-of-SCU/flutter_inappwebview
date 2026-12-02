import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_inappwebview_windows/src/in_app_webview/custom_platform_view.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('disposes a native view created after the widget is removed', (
    tester,
  ) async {
    const manager = MethodChannel(
      'com.pichillilorenzo/flutter_inappwebview_manager',
    );
    const view = MethodChannel('com.pichillilorenzo/custom_platform_view_1');
    const events = MethodChannel(
      'com.pichillilorenzo/custom_platform_view_1_events',
    );
    final messenger = tester.binding.defaultBinaryMessenger;
    final creation = Completer<int>();
    final managerCalls = <String>[];
    final viewCalls = <String>[];
    final eventCalls = <String>[];
    final created = <int>[];

    messenger.setMockMethodCallHandler(manager, (call) async {
      managerCalls.add(call.method);
      if (call.method == 'createInAppWebView') {
        return creation.future;
      }
      expect(call.arguments, {'id': 1});
      return null;
    });
    messenger.setMockMethodCallHandler(view, (call) async {
      viewCalls.add(call.method);
      return null;
    });
    messenger.setMockMethodCallHandler(events, (call) async {
      eventCalls.add(call.method);
      return null;
    });

    await tester.pumpWidget(
      CustomPlatformView(onPlatformViewCreated: created.add),
    );
    await tester.pumpWidget(const SizedBox());

    creation.complete(1);
    await tester.pump();
    // Flush the event stream cancellation before checking the disposal call.
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(created, isEmpty);
    expect(viewCalls, isEmpty);
    expect(eventCalls, ['listen', 'cancel']);
    expect(managerCalls, ['createInAppWebView', 'dispose']);
  });
}
