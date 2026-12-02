import 'package:flutter_inappwebview_internal_annotations/flutter_inappwebview_internal_annotations.dart';

import '../in_app_webview/platform_webview.dart';
import '../web_uri.dart';
import 'permission_resource_type.dart';
import 'permission_response.dart';
import 'frame_info.dart';
import 'enum_method.dart';

part 'permission_request.g.dart';

List<PermissionResourceType> _deserializePermissionResources(
  List<dynamic> resources, {
  EnumMethod? enumMethod,
}) {
  return resources
      .map(
        (resource) => switch (enumMethod ?? EnumMethod.nativeValue) {
          EnumMethod.nativeValue => PermissionResourceType.fromNativeValue(
            resource,
          ),
          EnumMethod.value => PermissionResourceType.fromValue(
            resource is String ? resource : null,
          ),
          EnumMethod.name => PermissionResourceType.byName(
            resource is String ? resource : null,
          ),
        },
      )
      .whereType<PermissionResourceType>()
      .toList();
}

///Class that represents the response used by the [PlatformWebViewCreationParams.onPermissionRequest] event.
@ExchangeableObject()
class PermissionRequest_ {
  ///The origin of web content which attempt to access the restricted resources.
  WebUri origin;

  ///List of resources the web content wants to access.
  ///
  ///Unrecognized resource values are omitted during deserialization.
  ///
  ///On iOS, macOS and Windows, the native request carries one resource, to
  ///which [PermissionResponse.action] applies.
  @ExchangeableObjectProperty(deserializer: _deserializePermissionResources)
  List<PermissionResourceType_> resources;

  ///The frame that initiates the request in the web view.
  FrameInfo_? frame;

  PermissionRequest_({
    required this.origin,
    this.resources = const [],
    this.frame,
  });
}
