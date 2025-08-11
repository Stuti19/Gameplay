import 'dart:async';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'controller_channel.dart';
import 'settings_screen.dart';
import 'game_detail_page.dart';
import 'home_screen.dart';

class ControllerNavigation extends StatefulWidget {
  final Widget child;
  final VoidCallback? onBack;
  final VoidCallback? onNext;
  final void Function(int dx, int dy)? onNavigate;

  const ControllerNavigation({
    Key? key,
    required this.child,
    this.onBack,
    this.onNext,
    this.onNavigate,
  }) : super(key: key);

  @override
  State<ControllerNavigation> createState() => _ControllerNavigationState();
}

// Global variable to track active navigation widgets
final List<_ControllerNavigationState> _activeNavigationWidgets = [];

class _ControllerNavigationState extends State<ControllerNavigation> {
  // Static vars shared by all instances
  static bool _controllerConnectedGlobal = false;
  static bool _hasShownConnectedToastGlobal = false;

  StreamSubscription<ControllerEvent>? _sub;
  DateTime _lastAxisMove = DateTime.now();
  DateTime _lastButtonPress = DateTime(2023);
  bool _settingsPressed = false;

  bool _isActive = false;

  // Debounce durations (milliseconds)
  static const int _axisDebounceDuration = 200;
  static const int _buttonDebounceDuration = 300;

  @override
  void initState() {
    super.initState();

    ControllerChannel.init();

    _activeNavigationWidgets.add(this);

    Future.microtask(() {
      for (var widget in _activeNavigationWidgets) {
        widget._isActive = widget == _activeNavigationWidgets.last;
      }
    });

    _sub = ControllerChannel.events.listen(_onControllerEvent);

    // Initial controller connection check
    Future.delayed(Duration(milliseconds: 300), _checkInitialConnection);
  }

  void _checkInitialConnection() async {
    final isConnected = await ControllerChannel.isControllerConnected();

    if (isConnected != _controllerConnectedGlobal) {
      setState(() {
        _controllerConnectedGlobal = isConnected;
      });
    }
    if (_controllerConnectedGlobal && !_hasShownConnectedToastGlobal) {
      _showControllerConnectedToast();
      _hasShownConnectedToastGlobal = true;
    }
  }

  void _showControllerConnectedToast() {
    if (mounted) {
      Fluttertoast.showToast(
        msg: "Controller connected",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.black87,
        textColor: Colors.white,
      );
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    _activeNavigationWidgets.remove(this);

    Future.microtask(() {
      for (var widget in _activeNavigationWidgets) {
        widget._isActive = _activeNavigationWidgets.isNotEmpty &&
            widget == _activeNavigationWidgets.last;
      }
    });

    super.dispose();
  }

  void _onControllerEvent(ControllerEvent event) {
    try {
      if (!_isActive) return;

      if (event.type == 'connection') {
        bool isConnected = event.value == true;

        if (isConnected != _controllerConnectedGlobal) {
          setState(() {
            _controllerConnectedGlobal = isConnected;
          });

          if (isConnected) {
            if (!_hasShownConnectedToastGlobal) {
              _showControllerConnectedToast();
              _hasShownConnectedToastGlobal = true;
            }
          } else {
            // Reset toast flag on disconnect globally
            _hasShownConnectedToastGlobal = false;
          }
        }
      }

      if (event.type == 'button' && event.value == true) {
        final now = DateTime.now();
        if (now.isBefore(_lastButtonPress) ||
            now.difference(_lastButtonPress).inMilliseconds < _buttonDebounceDuration)
          return;
        _lastButtonPress = now;

        if (event.name == 'KEYCODE_BUTTON_START') {
          _lastButtonPress = DateTime.now().add(Duration(milliseconds: 1000));
          setState(() => _settingsPressed = true);
          Future.delayed(const Duration(milliseconds: 300), () {
            if (mounted) {
              setState(() => _settingsPressed = false);
              try {
                Navigator.of(context).push(MaterialPageRoute(
                  builder: (context) => SettingsScreen(),
                ));
              } catch (e) {
                print('Error navigating to settings: $e');
              }
            }
          });
        }

        switch (event.name) {
          case 'KEYCODE_BUTTON_B':
            if (widget.onBack != null) {
              try {
                bool isInGameDetailPage = false;
                bool isInHomeScreen = false;
                
                try {
                  context.findAncestorWidgetOfExactType<GameDetailPage>();
                  isInGameDetailPage = true;
                } catch (_) {
                  isInGameDetailPage = false;
                }
                
                try {
                  context.findAncestorWidgetOfExactType<HomeScreen>();
                  isInHomeScreen = true;
                } catch (_) {
                  isInHomeScreen = false;
                }

                if (isInGameDetailPage) {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (context) => HomeScreen()),
                    (route) => false,
                  );
                } else {
                  widget.onBack!();
                }

                _lastButtonPress = DateTime.now().add(Duration(milliseconds: 500));
              } catch (e) {
                print('Error in onBack: $e');
              }
            }
            break;
          case 'KEYCODE_BUTTON_A':
            if (widget.onNext != null) {
              try {
                bool isInSettingsScreen = false;
                try {
                  context.findAncestorWidgetOfExactType<SettingsScreen>();
                  isInSettingsScreen = true;
                } catch (_) {
                  isInSettingsScreen = false;
                }

                widget.onNext!();
              } catch (e) {
                print('Error in onNext: $e');
              }
            }
            break;
          case 'KEYCODE_DPAD_LEFT':
            if (widget.onNavigate != null) {
              try {
                widget.onNavigate!(-1, 0);
              } catch (e) {
                print('Error in onNavigate: $e');
              }
            }
            break;
          case 'KEYCODE_DPAD_RIGHT':
            if (widget.onNavigate != null) {
              try {
                widget.onNavigate!(1, 0);
              } catch (e) {
                print('Error in onNavigate: $e');
              }
            }
            break;
          case 'KEYCODE_DPAD_UP':
            if (widget.onNavigate != null) {
              try {
                widget.onNavigate!(0, -1);
              } catch (e) {
                print('Error in onNavigate: $e');
              }
            }
            break;
          case 'KEYCODE_DPAD_DOWN':
            if (widget.onNavigate != null) {
              try {
                widget.onNavigate!(0, 1);
              } catch (e) {
                print('Error in onNavigate: $e');
              }
            }
            break;
        }
      }

      if (event.type == 'axis') {
        final now = DateTime.now();
        if (now.difference(_lastAxisMove).inMilliseconds < _axisDebounceDuration) return;

        final isHorizontal = event.name == 'AXIS_X' || event.name == 'AXIS_HAT_X';
        final isVertical = event.name == 'AXIS_Y' || event.name == 'AXIS_HAT_Y';

        if (isHorizontal) {
          if (event.value > 0.5) {
            if (widget.onNavigate != null) {
              try {
                widget.onNavigate!(1, 0);
              } catch (e) {
                print('Error in onNavigate: $e');
              }
            }
            _lastAxisMove = now;
          } else if (event.value < -0.5) {
            if (widget.onNavigate != null) {
              try {
                widget.onNavigate!(-1, 0);
              } catch (e) {
                print('Error in onNavigate: $e');
              }
            }
            _lastAxisMove = now;
          }
        } else if (isVertical) {
          if (event.value > 0.5) {
            if (widget.onNavigate != null) {
              try {
                widget.onNavigate!(0, 1);
              } catch (e) {
                print('Error in onNavigate: $e');
              }
            }
            _lastAxisMove = now;
          } else if (event.value < -0.5) {
            if (widget.onNavigate != null) {
              try {
                widget.onNavigate!(0, -1);
              } catch (e) {
                print('Error in onNavigate: $e');
              }
            }
            _lastAxisMove = now;
          }
        }
      }
    } catch (e) {
      print('Error processing controller event: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
