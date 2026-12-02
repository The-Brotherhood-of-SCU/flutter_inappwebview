import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview_platform_interface/flutter_inappwebview_platform_interface.dart';
import 'package:flutter_inappwebview_windows/flutter_inappwebview_windows.dart';
import 'package:flutter_test/flutter_test.dart';

const _origin = 'https://example.test';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
  });

  test('deserializes known resources in every enum representation', () {
    for (final method in EnumMethod.values) {
      final original = PermissionRequest(
        origin: WebUri(_origin),
        resources: [PermissionResourceType.CAMERA],
      );
      final map = original.toMap(enumMethod: method);
      final values = map['resources'] as List<dynamic>;
      map['resources'] = [...values, 13, 'FUTURE_PERMISSION', null];
      final request = PermissionRequest.fromMap(map, enumMethod: method)!;
      expect(request.resources, [PermissionResourceType.CAMERA]);
      expect(request.toMap(enumMethod: method)['resources'], values);
    }
  });

  test('only dispatches requests for recognized Windows permissions', () async {
    final requests = <PermissionRequest>[];
    final controller = WindowsInAppWebViewController(
      WindowsInAppWebViewControllerCreationParams(
        id: 1,
        webviewParams: PlatformWebViewCreationParams(
          onPermissionRequest: (_, request) async {
            requests.add(request);
            return PermissionResponse(action: PermissionResponseAction.GRANT);
          },
        ),
      ),
    );
    addTearDown(controller.dispose);

    Future<dynamic> request(List<int> resources) async {
      const codec = StandardMethodCodec();
      final response = await binding.defaultBinaryMessenger
          .handlePlatformMessage(
            'com.pichillilorenzo/flutter_inappwebview_1',
            codec.encodeMethodCall(
              MethodCall('onPermissionRequest', {
                'origin': _origin,
                'resources': resources,
              }),
            ),
            null,
          );
      return codec.decodeEnvelope(response!);
    }

    expect(await request([13]), isNull);
    expect(await request([0]), isNull);
    expect(await request([2, 13]), isNull);
    expect(requests, isEmpty);

    expect(
      await request([2]),
      PermissionResponse(action: PermissionResponseAction.GRANT).toMap(),
    );
    expect(requests.single.resources, [PermissionResourceType.CAMERA]);
  });
}
