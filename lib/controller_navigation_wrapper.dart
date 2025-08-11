import 'package:flutter/material.dart';
import 'controller_navigation.dart';

/// A wrapper widget that makes any screen controller compatible.
/// 
/// This widget wraps any screen with the ControllerNavigation widget,
/// providing consistent controller navigation behavior across the app.
class ControllerNavigationWrapper extends StatelessWidget {
  final Widget child;
  final VoidCallback? onBack;
  final VoidCallback? onNext;
  final void Function(int dx, int dy)? onNavigate;
  final bool handleBackButton;

  const ControllerNavigationWrapper({
    Key? key,
    required this.child,
    this.onBack,
    this.onNext,
    this.onNavigate,
    this.handleBackButton = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ControllerNavigation(
      onBack: handleBackButton 
          ? (onBack ?? () {
              try {
                if (Navigator.of(context).canPop()) {
                  Navigator.of(context).pop();
                }
              } catch (e) {
                print('Error in back navigation: $e');
              }
            })
          : onBack,
      onNext: onNext != null ? () {
        try {
          onNext!();
        } catch (e) {
          print('Error in next action: $e');
        }
      } : null,
      onNavigate: onNavigate != null ? (dx, dy) {
        try {
          onNavigate!(dx, dy);
        } catch (e) {
          print('Error in navigation: $e');
        }
      } : null,
      child: child,
    );
  }
}