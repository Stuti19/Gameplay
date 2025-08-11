import 'package:flutter/material.dart';

class ControllerProvider extends ChangeNotifier {
  String _selectedController = 'spinbot';

  String get selectedController => _selectedController;

  void setController(String controller) {
    _selectedController = controller;
    notifyListeners();
  }
}