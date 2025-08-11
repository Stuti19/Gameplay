import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import '../models/game_info.dart';

class PlayStoreService {
  static const platform = MethodChannel('com.example.gameplay/games');

  Future<List<GameInfo>> getInstalledGames() async {
    try {
      final List<dynamic> result = await platform.invokeMethod(
        'getInstalledGames',
      );
      return result.map((app) {
        Uint8List? iconBytes;
        final String? base64Icon = app['icon'];
        if (base64Icon != null && base64Icon.isNotEmpty) {
          try {
            iconBytes = base64Decode(base64Icon);
            // print('Decoded icon for ${app['name']}: ${iconBytes.length} bytes');
          } catch (e) {
            // print('Failed to decode icon for ${app['name']}: $e');
          }
        } else {
          // print('No icon data for ${app['name']}');
        }
        return GameInfo(
          name: app['name'] ?? '',
          packageName: app['packageName'] ?? '',
          thumbnailUrl: '', // You can extend to pass icon if you want
          // category: 'My Games',
        );
      }).toList();
    } catch (e) {
      // print('Error getting installed games: $e');
      return [];
    }
  }

  Future<Map<String, List<GameInfo>>> loadGames() async {
    try {
      // Get installed games first
      final installedGames = await getInstalledGames();

      // Load Play Store games from JSON
      final String jsonString = await rootBundle.loadString(
        'assets/games.json',
      );
      final Map<String, dynamic> jsonData = json.decode(jsonString);

      // Combine both sources
      final Map<String, List<GameInfo>> allGames = {
        'My Games': installedGames,
        ...jsonData.map((category, games) {
          final gamesList = (games as List)
              .map((game) => GameInfo.fromJson(game))
              .toList();
          return MapEntry(category, gamesList);
        }),
      };

      return allGames;
    } catch (e) {
      // print('Error loading games: $e');
      return {'My Games': await getInstalledGames()};
    }
  }

  // Future<GameInfo?> fetchGameDetails(String packageId) async {
  //   try {
  //     final response = await _client.get(
  //       Uri.parse('https://play.google.com/store/apps/details?id=$packageId')
  //     );

  //     if (response.statusCode == 200) {
  //       // Parse response and create GameInfo object
  //       return null; // TODO: Implement parsing
  //     }
  //     return null;
  //   } catch (e) {
  //     print('Error fetching game details: $e');
  //     return null;
  //   }
  // }

  Future<Map<String, List<GameInfo>>> fetchAllCategories() async {
    final games = await loadGames();

    final categoryNames = {
      'POPULAR': 'Popular Now',
      'ACTION_GAMES': 'Action Games',
      'ARCADE_GAMES': 'Quick Play',
      'ROLE_PLAYING_GAMES': 'Epic RPGs',
      'SPORTS_GAMES': 'Sports & Racing',
    };

    return games.map(
      (key, value) => MapEntry(categoryNames[key] ?? key, value),
    );
  }

  // void dispose() {
  //   _client.close();
  // }
}

class AppInfo {
  final String name;
  final String packageName;
  final Uint8List? icon;
  // ... other fields

  AppInfo({
    required this.name,
    required this.packageName,
    this.icon,
    // ... other fields
  });
}

Future<List<AppInfo>> getInstalledGames() async {
  final List<dynamic> result = await PlayStoreService.platform.invokeMethod(
    'getInstalledGames',
  );
  return result.map((game) {
    Uint8List? iconBytes;
    final String? base64Icon = game['icon'];
    if (base64Icon != null && base64Icon.isNotEmpty) {
      try {
        iconBytes = base64Decode(base64Icon);
        // print('Decoded icon for ${game['name']}: ${iconBytes.length} bytes');
      } catch (e) {
        // print('Failed to decode icon for ${game['name']}: $e');
      }
    } else {
      // print('No icon data for ${game['name']}');
    }
    return AppInfo(
      name: game['name'] ?? '',
      packageName: game['packageName'] ?? '',
      icon: iconBytes,
    );
  }).toList();
}
