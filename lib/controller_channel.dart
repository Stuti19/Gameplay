import 'dart:async';
import 'package:flutter/services.dart';

class ControllerEvent {
  final String type; // 'button', 'axis', or 'connection'
  final String name;
  final dynamic value;

  ControllerEvent({
    required this.type,
    required this.name,
    required this.value,
  });
}

class ControllerChannel {
  static const MethodChannel _channel = MethodChannel('game_controller_channel');
  static final StreamController<ControllerEvent> _eventController = StreamController.broadcast();

  static Stream<ControllerEvent> get events => _eventController.stream;

  static void init() {
    _channel.setMethodCallHandler((call) async {
      try {
        if (call.method == 'onControllerEvent') {
          final Map<dynamic, dynamic> args = call.arguments;
          _eventController.add(
            ControllerEvent(
              type: args['type'] as String,
              name: args['name'] as String,
              value: args['value'],
            ),
          );
        }
      } catch (e) {
        print('Error handling controller event: $e');
      }
    });
  }

  /// Check if controller is currently connected (initial state)
  static Future<bool> isControllerConnected() async {
    try {
      final result = await _channel.invokeMethod<bool>('isControllerConnected');
      return result ?? false;
    } catch (e) {
      return false;
    }
  }
}
