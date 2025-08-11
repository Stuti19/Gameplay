# Controller Navigation System

This document explains how controller navigation works in the GamePlay app.

## Overview

The app uses a consistent controller navigation system that allows users to navigate through all screens using a game controller. The system is built around the `ControllerNavigation` widget and the `ControllerNavigationWrapper` utility class.

## How It Works

1. The `ControllerNavigation` widget listens for controller events from the `ControllerChannel`
2. When controller buttons are pressed, it calls the appropriate callbacks:
   - D-pad/Joystick: `onNavigate(dx, dy)` 
   - A Button: `onNext()`
   - B Button: `onBack()`

3. The `ControllerNavigationWrapper` provides a convenient way to wrap any screen with controller navigation capabilities

## Implementation

Every screen in the app is wrapped with the `ControllerNavigationWrapper` widget, which provides:

- Default back button behavior (B button)
- Custom navigation handling for each screen
- Action button handling (A button)

## Screen-Specific Navigation

Each screen implements controller navigation in a way that makes sense for its UI:

- **Home Screen**: Navigate between game categories and games
- **Game Library**: Navigate between categories and games
- **Game Detail**: Scroll through game details
- **Settings Screen**: Navigate between menu items
- **Controller Selection**: Choose between controller options
- **Sign In Screen**: Activate sign-in button
- **Welcome Screen**: Activate continue button
- **Help & Support**: Navigate between support options

## Adding Controller Support to New Screens

To add controller support to a new screen:

1. Import the wrapper:
```dart
import 'controller_navigation_wrapper.dart';
```

2. Wrap your screen with the `ControllerNavigationWrapper`:
```dart
@override
Widget build(BuildContext context) {
  return ControllerNavigationWrapper(
    onNavigate: (dx, dy) {
      // Handle navigation
    },
    onNext: () {
      // Handle action button
    },
    child: YourScreenWidget(),
  );
}
```

3. Implement the navigation logic appropriate for your screen's UI