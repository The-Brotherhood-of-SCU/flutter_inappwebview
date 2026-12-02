// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'permission_request.dart';

// **************************************************************************
// ExchangeableObjectGenerator
// **************************************************************************

///Class that represents the response used by the [PlatformWebViewCreationParams.onPermissionRequest] event.
class PermissionRequest {
  ///The frame that initiates the request in the web view.
  FrameInfo? frame;

  ///The origin of web content which attempt to access the restricted resources.
  WebUri origin;

  ///List of resources the web content wants to access.
  ///
  ///Unrecognized resource values are omitted during deserialization.
  ///
  ///On iOS, macOS and Windows, the native request carries one resource, to
  ///which [PermissionResponse.action] applies.
  List<PermissionResourceType> resources;
  PermissionRequest({
    this.frame,
    required this.origin,
    this.resources = const [],
  });

  ///Gets a possible [PermissionRequest] instance from a [Map] value.
  static PermissionRequest? fromMap(
    Map<String, dynamic>? map, {
    EnumMethod? enumMethod,
  }) {
    if (map == null) {
      return null;
    }
    final instance = PermissionRequest(
      frame: FrameInfo.fromMap(
        map['frame']?.cast<String, dynamic>(),
        enumMethod: enumMethod,
      ),
      origin: WebUri(map['origin']),
    );
    if (map['resources'] != null) {
      instance.resources = _deserializePermissionResources(
        map['resources'],
        enumMethod: enumMethod,
      );
    }
    return instance;
  }

  ///Converts instance to a map.
  Map<String, dynamic> toMap({EnumMethod? enumMethod}) {
    return {
      "frame": frame?.toMap(enumMethod: enumMethod),
      "origin": origin.toString(),
      "resources": resources
          .map(
            (e) => switch (enumMethod ?? EnumMethod.nativeValue) {
              EnumMethod.nativeValue => e.toNativeValue(),
              EnumMethod.value => e.toValue(),
              EnumMethod.name => e.name(),
            },
          )
          .toList(),
    };
  }

  ///Converts instance to a map.
  Map<String, dynamic> toJson() {
    return toMap();
  }

  @override
  String toString() {
    return 'PermissionRequest{frame: $frame, origin: $origin, resources: $resources}';
  }
}
