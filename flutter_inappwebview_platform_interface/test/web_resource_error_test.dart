import 'package:flutter/foundation.dart';
import 'package:flutter_inappwebview_platform_interface/flutter_inappwebview_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
  });

  test('preserves known errors in each serialization mode', () {
    final error = WebResourceError(
      type: WebResourceErrorType.BAD_URL,
      description: 'Bad URL',
    );

    for (final method in EnumMethod.values) {
      final restored = WebResourceError.fromMap(
        error.toMap(enumMethod: method),
        enumMethod: method,
      );
      expect(restored?.type, error.type);
      expect(restored?.description, error.description);
    }
  });

  test('preserves the description when the error type is unknown', () {
    const description = 'An unrecognized platform error';
    for (final method in EnumMethod.values) {
      final value = method == EnumMethod.nativeValue ? 9999 : 'NEW_ERROR';
      final error = WebResourceError.fromMap({
        'description': description,
        'type': value,
      }, enumMethod: method);
      expect(error?.type, WebResourceErrorType.UNKNOWN);
      expect(error?.description, description);
    }

    final error = WebResourceError.fromMap({'description': description});
    expect(error?.type, WebResourceErrorType.UNKNOWN);
    expect(WebResourceError.fromMap(null), isNull);
  });
}
