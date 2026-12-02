import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:flutter/foundation.dart';
import 'package:flutter_inappwebview_platform_interface/flutter_inappwebview_platform_interface.dart';
import 'package:flutter_web_plugins/flutter_web_plugins.dart';

import '../src/inappwebview_platform.dart';
import 'headless_inappwebview_manager.dart';
import 'in_app_web_view_web_element.dart';
import 'in_app_webview_manager.dart';
import 'js_bridge.dart';
import 'platform_util.dart';

/// Builds an iframe based WebView.
///
/// This is used as the default implementation for `WebView` on web.
class InAppWebViewFlutterPlugin {
  /// Constructs a new instance of [InAppWebViewFlutterPlugin].
  InAppWebViewFlutterPlugin(Registrar registrar) {
    ui_web.platformViewRegistry.registerViewFactory(
      'com.pichillilorenzo/flutter_inappwebview',
      (int viewId) {
        var webView = InAppWebViewWebElement(
          viewId: viewId,
          messenger: registrar,
        );
        InAppWebViewManager.webViews.putIfAbsent(viewId, () => webView);
        return webView.iframeContainer;
      },
    );
  }

  static void registerWith(Registrar registrar) {
    WebPlatformInAppWebViewPlatform.registerWith();
    // ignore: unused_local_variable
    final pluginInstance = InAppWebViewFlutterPlugin(registrar);
    // ignore: unused_local_variable
    final platformUtil = PlatformUtil(messenger: registrar);
    // ignore: unused_local_variable
    final inAppWebViewManager = InAppWebViewManager(messenger: registrar);
    // ignore: unused_local_variable
    final headlessManager = HeadlessInAppWebViewManager(messenger: registrar);
    if (flutterInAppWebView != null) {
      if (!Object_isFrozen(flutterInAppWebView!).toDart) {
        // Convert the ID and array elements to Dart values before dispatching.
        // JSArray.toDart alone leaves the elements as JS values on Wasm.
        flutterInAppWebView!.nativeAsyncCommunication =
            ((JSString method, JSAny viewId, [JSArray? args]) {
              return _dartNativeAsyncCommunication(
                method.toDart,
                viewId.dartify(),
                args?.dartify() as List<Object?>?,
              ).then((value) => value?.toJS).toJS;
            }).toJS;
        flutterInAppWebView!.nativeSyncCommunication =
            ((JSString method, JSAny viewId, [JSArray? args]) =>
                    _dartNativeSyncCommunication(
                      method.toDart,
                      viewId.dartify(),
                      args?.dartify() as List<Object?>?,
                    )?.toJS)
                .toJS;
        Object_freeze(flutterInAppWebView!);
      }
    } else {
      if (kDebugMode) {
        print("Error: window.flutter_inappwebview_plugin is not available!");
      }
    }
  }
}

Future<String?> _dartNativeAsyncCommunication(
  String method,
  Object? viewId, [
  List<Object?>? args,
]) async {
  if (InAppWebViewManager.webViews.containsKey(viewId)) {
    var webViewHtmlElement =
        InAppWebViewManager.webViews[viewId] as InAppWebViewWebElement;
    var result = null;
    try {
      switch (method) {
        case 'onCreateWindow':
          final url = (args![0] as String?) ?? 'about:blank';
          final target = args[1] as String?;
          final windowFeatures = args[2] as String?;
          result = await webViewHtmlElement.onCreateWindow(
            url,
            target,
            windowFeatures,
          );
          break;
        case 'onCallJsHandler':
          final handlerName = args![0] as String;
          final data = jsonDecode(args[1] as String) as Map<String, dynamic>;
          result = await webViewHtmlElement.onCallJsHandler(handlerName, data);
          break;
        default:
          throw UnimplementedError("Method '$method' not implemented");
      }
      return result != null ? jsonEncode(result) : null;
    } catch (e, stacktrace) {
      if (!(e is UnimplementedError) && kDebugMode) {
        print("$e\n$stacktrace");
      }
      throw e;
    }
  }
  return null;
}

String? _dartNativeSyncCommunication(
  String method,
  Object? viewId, [
  List<Object?>? args,
]) {
  if (InAppWebViewManager.webViews.containsKey(viewId)) {
    var webViewHtmlElement =
        InAppWebViewManager.webViews[viewId] as InAppWebViewWebElement;
    var result = null;

    try {
      switch (method) {
        case 'onLoadStart':
          final url = args![0] as String;
          webViewHtmlElement.onLoadStart(url);
          break;
        case 'onLoadStop':
          final url = args![0] as String;
          webViewHtmlElement.onLoadStop(url);
          break;
        case 'onUpdateVisitedHistory':
          final url = args![0] as String;
          webViewHtmlElement.onUpdateVisitedHistory(url);
          break;
        case 'onScrollChanged':
          final x = (args![0] as num).toInt();
          final y = (args[1] as num).toInt();
          webViewHtmlElement.onScrollChanged(x, y);
          break;
        case 'onConsoleMessage':
          final type = args![0] as String;
          final message = args[1] as String?;
          webViewHtmlElement.onConsoleMessage(type, message);
          break;
        case 'onWindowFocus':
          webViewHtmlElement.onWindowFocus();
          break;
        case 'onWindowBlur':
          webViewHtmlElement.onWindowBlur();
          break;
        case 'onPrintRequest':
          final url = args![0] as String?;
          webViewHtmlElement.onPrintRequest(url);
          break;
        case 'onEnterFullscreen':
          webViewHtmlElement.onEnterFullscreen();
          break;
        case 'onExitFullscreen':
          webViewHtmlElement.onExitFullscreen();
          break;
        case 'onTitleChanged':
          final title = args![0] as String?;
          webViewHtmlElement.onTitleChanged(title);
          break;
        case 'onZoomScaleChanged':
          final oldScale = (args![0] as num).toDouble();
          final newScale = (args[1] as num).toDouble();
          webViewHtmlElement.onZoomScaleChanged(oldScale, newScale);
          break;
        case 'onInjectedScriptLoaded':
          final id = args![0] as String;
          webViewHtmlElement.onInjectedScriptLoaded(id);
          break;
        case 'onInjectedScriptError':
          final id = args![0] as String;
          webViewHtmlElement.onInjectedScriptError(id);
          break;
        case 'onCloseWindow':
          webViewHtmlElement.onCloseWindow();
          break;
        case 'getUserOnlyScriptsAt':
          final injectionTime = UserScriptInjectionTime.fromNativeValue(
            (args![0] as num).toInt(),
          );
          result = webViewHtmlElement.userContentController
              .getUserOnlyScriptsAt(injectionTime!);
          break;
        case 'getJavaScriptBridgeName':
          result = InAppWebViewManager.javaScriptBridgeName;
          break;
        default:
          throw UnimplementedError("Method '$method' not implemented");
      }
    } catch (e, stacktrace) {
      if (!(e is UnimplementedError) && kDebugMode) {
        print("$e\n$stacktrace");
      }
      throw e;
    }

    return result != null ? jsonEncode(result) : null;
  }
  return null;
}
