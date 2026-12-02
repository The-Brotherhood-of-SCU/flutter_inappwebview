import 'package:flutter/services.dart';
import 'package:flutter_inappwebview_android/flutter_inappwebview_android.dart';
import 'package:flutter_inappwebview_platform_interface/flutter_inappwebview_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'dispatches an unnamed native context menu item with an empty title',
    () async {
      final clickedItems = <ContextMenuItem>[];
      final controller = AndroidInAppWebViewController(
        AndroidInAppWebViewControllerCreationParams(
          id: 1,
          webviewParams: PlatformWebViewCreationParams(
            contextMenu: ContextMenu(
              onContextMenuActionItemClicked: clickedItems.add,
            ),
          ),
        ),
      );
      addTearDown(controller.dispose);

      const codec = StandardMethodCodec();
      final reply = await binding.defaultBinaryMessenger.handlePlatformMessage(
        'com.pichillilorenzo/flutter_inappwebview_1',
        codec.encodeMethodCall(
          const MethodCall('onContextMenuActionItemClicked', {
            'id': 42,
            'androidId': 42,
            'iosId': null,
            'title': null,
          }),
        ),
        null,
      );

      expect(codec.decodeEnvelope(reply!), isNull);
      expect(clickedItems, hasLength(1));
      expect(clickedItems.single.id, 42);
      expect(clickedItems.single.title, isEmpty);
    },
  );
}
