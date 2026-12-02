import 'package:flutter_inappwebview_internal_annotations/flutter_inappwebview_internal_annotations.dart';

import 'web_resource_error_type.dart';
import 'enum_method.dart';

part 'web_resource_error.g.dart';

WebResourceErrorType _deserializeErrorType(
  Object? value, {
  EnumMethod? enumMethod,
}) {
  final type = switch (enumMethod ?? EnumMethod.nativeValue) {
    EnumMethod.nativeValue when value is int =>
      WebResourceErrorType.fromNativeValue(value),
    EnumMethod.value when value is String => WebResourceErrorType.fromValue(
      value,
    ),
    EnumMethod.name when value is String => WebResourceErrorType.byName(value),
    _ => null,
  };
  return type ?? WebResourceErrorType.UNKNOWN;
}

///Encapsulates information about errors occurred during loading of web resources.
@ExchangeableObject()
class WebResourceError_ {
  ///The type of the error.
  ///
  ///Unrecognized error types are reported as [WebResourceErrorType.UNKNOWN].
  @ExchangeableObjectProperty(deserializer: _deserializeErrorType)
  WebResourceErrorType_ type;

  ///The string describing the error.
  String description;

  WebResourceError_({required this.type, required this.description});
}
