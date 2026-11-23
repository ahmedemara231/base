import 'package:flutter/services.dart';

/// Pixels remain native. Events carry bounded telemetry or committed file refs.
class PropertyCapture {
  static const channel = MethodChannel('sokoun/property_capture');
  static const events = EventChannel('sokoun/property_capture/events');
  static const viewType = 'sokoun/property_capture/preview';

  Future<Map<String, dynamic>> capabilities() async =>
      Map<String, dynamic>.from(
        await channel.invokeMapMethod<String, dynamic>('getCapabilities') ?? {},
      );
  Stream<Map<String, dynamic>> get stream => events
      .receiveBroadcastStream()
      .map((value) => Map<String, dynamic>.from(value as Map));
  Future<T?> call<T>(String method, [Map<String, dynamic>? args]) =>
      channel.invokeMethod<T>(method, args);
}
