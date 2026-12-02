import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_inappwebview_platform_interface/flutter_inappwebview_platform_interface.dart';
import 'package:flutter_inappwebview_windows/flutter_inappwebview_windows.dart';

void main(List<String> args) {
  WidgetsFlutterBinding.ensureInitialized();
  WindowsInAppWebViewPlatform.registerWith();
  runApp(
    MaterialApp(
      home: _ProbeWindow(
        role: args.single,
        directory: Platform.environment['INAPPWEBVIEW_WINDOWS_PROBE_DIR']!,
      ),
    ),
  );
}

class _ProbeWindow extends StatefulWidget {
  const _ProbeWindow({required this.role, required this.directory});

  final String role;
  final String directory;

  @override
  State<_ProbeWindow> createState() => _ProbeWindowState();
}

class _ProbeWindowState extends State<_ProbeWindow> {
  bool _ready = false;

  File _marker(String name) =>
      File('${widget.directory}${Platform.pathSeparator}$name');

  Future<void> _checkView(PlatformInAppWebViewController controller) async {
    if (_ready) return;

    try {
      final value = await controller.evaluateJavascript(
        source: "document.getElementById('probe')?.textContent",
      );
      if (!mounted || _ready || value != widget.role) return;
      _ready = true;
      _marker('${widget.role}-ready')
          .writeAsStringSync('$value\n', flush: true);

      if (widget.role == 'primary') {
        while (mounted && !_marker('secondary-closed').existsSync()) {
          await Future<void>.delayed(const Duration(milliseconds: 100));
        }
        if (!mounted) return;

        final survived = await controller.evaluateJavascript(
          source: "document.getElementById('probe').textContent += '-survived'",
        );
        if (survived != 'primary-survived') {
          throw StateError(
            'Unexpected result after secondary close: $survived',
          );
        }
        _marker('primary-survived')
            .writeAsStringSync('$survived\n', flush: true);
      }
    } catch (error, stackTrace) {
      _marker('${widget.role}-error')
          .writeAsStringSync('$error\n$stackTrace', flush: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: WindowsInAppWebViewWidget(
        WindowsInAppWebViewWidgetCreationParams(
          initialSettings: InAppWebViewSettings(javaScriptEnabled: true),
          initialData: InAppWebViewInitialData(
            data: '<!doctype html><p id="probe">${widget.role}</p>',
          ),
          onLoadStop: (controller, _) => _checkView(controller),
        ),
      ).build(context),
    );
  }
}
