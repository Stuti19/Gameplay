import 'dart:async';
import 'package:flutter/material.dart';
import 'controller_channel.dart';

class GamepadTestScreen extends StatefulWidget {
  @override
  _GamepadTestScreenState createState() => _GamepadTestScreenState();
}

class _GamepadTestScreenState extends State<GamepadTestScreen> {
  String _log = '';
  StreamSubscription<ControllerEvent>? _subscription;

  @override
  void initState() {
    super.initState();
    _subscription = ControllerChannel.events.listen((event) {
      setState(() {
        _log = '[${event.type}] ${event.name}: ${event.value} @ \\${DateTime.now()}\\n' + _log;
      });
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Gamepad Test')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Text(
            _log.isEmpty ? 'Connect and press buttons or move sticks on your controller.' : _log,
            style: TextStyle(fontFamily: 'monospace'),
          ),
        ),
      ),
    );
  }
} 