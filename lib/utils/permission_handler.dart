import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

class PermissionManager {
  static final List<Permission> _permissions = [
    Permission.storage,
    Permission.manageExternalStorage,
    Permission.mediaLibrary,
  ];

  static Future<bool> checkAndRequestPermissions(BuildContext context) async {
    Map<Permission, PermissionStatus> statuses = await _permissions.request();

    bool allGranted = true;
    for (var status in statuses.values) {
      if (!status.isGranted) {
        allGranted = false;
        break;
      }
    }

    if (!allGranted) {
      if (context.mounted) {
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            title: const Text('Permissions Required'),
            content: const Text(
              'This app needs access to storage to function properly. '
              'Please grant all permissions in settings.',
            ),
            actions: [
              TextButton(
                onPressed: () => openAppSettings(),
                child: const Text('Open Settings'),
              ),
            ],
          ),
        );
      }
      return false;
    }

    return true;
  }
}
