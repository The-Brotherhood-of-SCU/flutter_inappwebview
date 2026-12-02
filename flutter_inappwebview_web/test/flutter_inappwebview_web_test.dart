@TestOn('browser')
library;

import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter_inappwebview_platform_interface/flutter_inappwebview_platform_interface.dart';
import 'package:flutter_inappwebview_web/web/in_app_web_view_web_element.dart';
import 'package:flutter_inappwebview_web/web/in_app_webview_manager.dart';
import 'package:flutter_inappwebview_web/web/js_bridge.dart';
import 'package:flutter_inappwebview_web/web/web_platform.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_web_plugins/flutter_web_plugins.dart';

@JS('window.flutter_inappwebview_plugin')
external set _bridge(JSObject? value);

void main() {
  test('JavaScript can query user scripts for either view ID type', () {
    final previousBridge = flutterInAppWebView;
    addTearDown(() => _bridge = previousBridge);

    final bridge = JSObject()
      ..setProperty('createFlutterInAppWebView'.toJS, (() => JSObject()).toJS);
    _bridge = bridge;

    final registrar = Registrar();
    InAppWebViewFlutterPlugin.registerWith(registrar);

    const injectionTime = UserScriptInjectionTime.AT_DOCUMENT_START;
    for (final (viewId, jsId) in <(Object, JSAny)>[
      (1, 1.toJS),
      ('001', '001'.toJS),
    ]) {
      final webView = InAppWebViewWebElement(
        viewId: viewId,
        messenger: registrar,
      )..windowId = null;
      addTearDown(webView.dispose);
      InAppWebViewManager.webViews[viewId] = webView;

      final script = UserScript(
        source: 'console.log("view $viewId");',
        injectionTime: injectionTime,
      );
      webView.userContentController.addUserOnlyScript(script);

      final result = flutterInAppWebView!.nativeSyncCommunication
          .callAsFunction(
            bridge,
            'getUserOnlyScriptsAt'.toJS,
            jsId,
            [injectionTime.toNativeValue()!.toJS].toJS,
          )
          .dartify();
      expect(result, isA<String>(), reason: 'Bridge reply for view $viewId');
      expect(jsonDecode(result as String), [
        containsPair('source', script.source),
      ]);
    }
  });
}
