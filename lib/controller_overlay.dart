import 'package:flutter/material.dart';

class ControllerOverlay extends StatelessWidget {
  final bool controllerConnected;
  final bool settingsPressed;

  const ControllerOverlay({
    Key? key,
    required this.controllerConnected,
    this.settingsPressed = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (!controllerConnected) return SizedBox.shrink();
    return Positioned(
      right: 16,
      bottom: 32,
      child: IgnorePointer(
        child: AnimatedOpacity(
          opacity: 0.18,
          duration: const Duration(milliseconds: 300),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _controllerButtonHint('B', 'Back'),
                const SizedBox(width: 10),
                _controllerButtonHint('A', 'Next'),
                const SizedBox(width: 10),
                _controllerButtonHint('Start', 'Settings', highlight: settingsPressed),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _controllerButtonHint(String button, String action, {bool highlight = false}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: highlight ? Colors.orange : Colors.white,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            button,
            style: TextStyle(
              color: highlight ? Colors.white : Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          action,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
          ),
        ),
      ],
    );
  }
} 