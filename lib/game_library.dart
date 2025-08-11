import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// import 'package:installed_apps/app_info.dart' show AppInfo, BuiltWith;
import 'package:installed_apps/installed_apps.dart';
import 'package:flutter/services.dart';
// import 'package:video_player/video_player.dart';
// import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'services/playstore_service.dart'; // Updated import path
import 'game_detail_page.dart';
import 'controller_navigation.dart';
import 'controller_navigation_wrapper.dart';
import 'providers/theme_provider.dart';

class GameLibrary extends StatefulWidget {
  @override
  _GameLibraryState createState() => _GameLibraryState();
}

class _GameLibraryState extends State<GameLibrary> {
  static const platform = MethodChannel('com.example.gameplay/games');

  List<AppInfo> installedGames = [];
  List<String> launcherGames = [];

  final Set<String> knownGamePackages = {
    'com.king.candycrushsaga',
    'com.supercell.clashofclans',
    'com.mojang.minecraftpe',
    'com.innersloth.spacemafia',
    'com.tencent.ig',
    'com.activision.callofduty.shooter',
    'com.supercell.brawlstars',
    'com.nintendo.zara',
  };

  // Per-category scroll controllers and selected index
  final Map<String, ScrollController> _scrollControllers = {};
  final Map<String, int> _selectedIndexes = {};
  // final Map<String, VideoPlayerController?> _videoControllers = {};

  final PlayStoreService _playStoreService = PlayStoreService();

  Map<String, List<dynamic>> gameCategories = {};
  String? _focusedCategory;

  final ScrollController _mainScrollController = ScrollController();
  DateTime _lastNav = DateTime.now();

  @override
  void initState() {
    super.initState();
    loadAllGameCategories().then((_) {
      _addScrollListeners();
      // Set initial focus to first category
      if (gameCategories.isNotEmpty) {
        setState(() {
          _focusedCategory = gameCategories.keys.first;
        });
      }
    });
  }

  @override
  void dispose() {
    // Dispose all video controllers
    // for (var controller in _videoControllers.values) {
    //   controller?.dispose();
    // }
    // Dispose all scroll controllers
    for (var controller in _scrollControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> loadAllGameCategories() async {
    try {
      // Load installed games
      final List<dynamic> result = await platform.invokeMethod(
        'getInstalledGames',
      );
      List<AppInfo> gameApps = [];
      for (var game in result) {
        Uint8List? iconBytes;
        if (game['icon'] != null) {
          iconBytes = base64Decode(game['icon']);
        }
        final appInfo = AppInfo(
          name: game['name'],
          packageName: game['packageName'],
          icon: iconBytes,
        );
        gameApps.add(appInfo);
      }
      installedGames = gameApps;

      // Load other categories
      final categories = await _playStoreService.fetchAllCategories();
      // Remove 'My Games' from categories if present
      categories.remove('My Games');
      setState(() {
        gameCategories = {
          'My Games': installedGames,
          ...categories.map(
            (key, value) => MapEntry(
              key,
              value
                  .map(
                    (game) => {
                      'name': game.name,
                      'packageName': game.packageName,
                      'thumbnailUrl': game.thumbnailUrl,
                      'imageUrl': game.imageUrl, // add this if available
                      'videoUrl': game.videoUrl,
                      'screenshots': game.screenshots, // add this
                      'description': game.description, // add this
                      'features': game.features, // add this if available
                      'isVideo': false, // Changed to false to disable video
                    },
                  )
                  .toList(),
            ),
          ),
        };
        // Initialize scroll controllers and selected indexes
        for (var entry in gameCategories.entries) {
          if (!_scrollControllers.containsKey(entry.key)) {
            _scrollControllers[entry.key] = ScrollController();
            _selectedIndexes[entry.key] = 0;
            _scrollControllers[entry.key]!.addListener(
              () => _onScroll(entry.key),
            );
          }
        }
      });
      // Remove video initialization
      // for (var entry in gameCategories.entries) {
      //   _initializeVideoController(entry.key);
      // }
    } catch (e) {
      // print('Error loading all game categories: $e');
    }
  }

  void _onScroll(String category) {
    final controller = _scrollControllers[category];
    if (controller == null) return;
    final itemWidth = 160.0; // width of each card (adjust if needed)
    final firstVisible = (controller.offset / itemWidth).floor();
    if (_selectedIndexes[category] != firstVisible &&
        firstVisible >= 0 &&
        firstVisible < (gameCategories[category]?.length ?? 0)) {
      setState(() {
        _selectedIndexes[category] = firstVisible;
        // Remove video initialization
        // _initializeVideoController(category);
      });
    }
  }

  Future<void> loadLauncherGames() async {
    try {
      String? gamesPath;
      if (Platform.isLinux) {
        final home = Platform.environment["HOME"];
        if (home != null) {
          gamesPath = "$home/.local/share/neko-launcher/games";
        }
      } else {
        final appData = Platform.environment["APPDATA"];
        if (appData != null) {
          gamesPath = "$appData\\neko-launcher\\games";
        }
      }

      if (gamesPath != null) {
        final gamesFolder = Directory(gamesPath);
        if (await gamesFolder.exists()) {
          final folders = gamesFolder
              .listSync()
              .whereType<Directory>()
              .map((dir) => dir.path.split(Platform.pathSeparator).last)
              .toList();
          launcherGames = folders;
        }
      }
    } catch (e) {
      // print('Error loading launcher games: $e');
    }
  }

  bool _isLikelyGame(String packageName, String appName) {
    final gameIndicators = [
      'game',
      'play',
      'gaming',
      'games',
      'arcade',
      'runner',
      'run',
      'race',
      'racing',
      'puzzle',
      'card',
      'casino',
      'sport',
      'sports',
      'adventure',
      'rpg',
      'action',
      'casual',
      'strategy',
      'battle',
      'war',
      'craft',
      'king',
      'clash',
      'crush',
      'saga',
      'ville',
      'zynga',
      'studio',
      'entertainment',
      'gameloft',
      'gamestudio',
      'supercell',
      'playrix',
      'tencent',
      'nintendo',
      'ea.',
      'electronic arts',
      'ubisoft',
      'bethesda',
      'activision',
      'blizzard',
      'square enix',
      'konami',
      'capcom',
      'sega',
      'bandai',
      'namco',
      'atari',
      'chess',
      'poker',
      'sudoku',
      'mahjong',
      'solitaire',
    ];

    final searchText = '$packageName $appName'.toLowerCase();
    return gameIndicators.any((indicator) => searchText.contains(indicator)) ||
        packageName.contains('.game') ||
        packageName.contains('.games') ||
        knownGamePackages.contains(packageName);
  }

  Widget _buildAppIcon(AppInfo app) {
    if (app.icon != null) {
      return Image.memory(
        app.icon!,
        width: 80,
        height: 80,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.high,
      );
    }
    return Icon(Icons.videogame_asset, size: 48, color: Colors.grey[600]);
  }

  // Add function to launch apps using platform channel
  Future<void> _launchApp(String packageName) async {
    try {
      await platform.invokeMethod('launchApp', {'packageName': packageName});
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not open $packageName'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }
  Widget _buildGameItem(dynamic item, String category, int index) {
    final isSelected = _focusedCategory == category && _selectedIndexes[category] == index;
    final bool isMyGames = category == 'My Games';
    final double cardWidth = isMyGames ? 100 : 200;
    final EdgeInsets cardMargin = isMyGames ? EdgeInsets.only(right: 8,top: 5) : EdgeInsets.symmetric(horizontal: 8, vertical: 4);

    if (item is Map && !isMyGames) {
      return GestureDetector(
        onTap: () {
          final detailPageKey = GlobalKey<GameDetailPageState>();
          Navigator.push(context, MaterialPageRoute(builder: (detailContext) => 
            ControllerNavigationWrapper(
              onBack: () {
                // Ensure we pop back to the game library
                Navigator.of(detailContext).pop();
              },
              onNext: () {},
              onNavigate: (dx, dy) => detailPageKey.currentState?.onNavigate(dx, dy),
              child: GameDetailPage(key: detailPageKey, game: Map<String, dynamic>.from(item)),
            )
          ));
        },
        child: Transform.scale(
          scale: isSelected ? 1.1 : 1.0,
          child: Container(
            width: cardWidth,
            margin: cardMargin,
            child: Consumer<ThemeProvider>(
              builder: (context, themeProvider, child) {
                return Container(
                  decoration: isSelected ? BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: themeProvider.isDarkTheme ? Colors.white.withOpacity(0.6) : Colors.black.withOpacity(0.6),
                        blurRadius: 12,
                        spreadRadius: 2,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ) : null,
                  child: Card(
                    margin: EdgeInsets.zero,
                    clipBehavior: Clip.antiAlias,
                    elevation: 1,
                    child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        item["thumbnailUrl"] ?? item["imageUrl"] ?? '',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: Colors.grey[300],
                          child: Icon(Icons.videogame_asset, size: 48, color: Colors.grey[600]),
                        ),
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Center(child: CircularProgressIndicator());
                        },
                      ),
                    ],
                  ),
                  )
                );
              },
            ),
          ),
        ),
      );
    }

    if (item is AppInfo) {
      Widget iconWidget = item.icon != null && item.icon!.isNotEmpty
          ? Image.memory(item.icon!, width: 80, height: 80, fit: BoxFit.cover, filterQuality: FilterQuality.high, errorBuilder: (context, error, stackTrace) => Icon(Icons.android, size: 48, color: Colors.grey[600]))
          : Icon(Icons.android, size: 48, color: Colors.grey[600]);
      
      return GestureDetector(
        onTap: () => _launchApp(item.packageName),
        child: Transform.scale(
          scale: isSelected ? 1.1 : 1.0,
          child: Container(
            width: cardWidth,
            margin: cardMargin,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Consumer<ThemeProvider>(
                  builder: (context, themeProvider, child) {
                    return Container(
                      decoration: isSelected ? BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: themeProvider.isDarkTheme ? Colors.white.withOpacity(0.6) : Colors.black.withOpacity(0.6),
                            blurRadius: 12,
                            spreadRadius: 2,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ) : null,
                      child: Card(
                        elevation: 3,
                        clipBehavior: Clip.antiAlias,
                        child: SizedBox(width: 80, height: 80, child: iconWidget),
                      ),
                    );
                  },
                ),
                SizedBox(height: 4),
                Flexible(
                  child: Consumer<ThemeProvider>(
                    builder: (context, themeProvider, child) {
                      return Text(
                        item.name,
                        style: TextStyle(fontSize: 11, color: themeProvider.isDarkTheme ? Colors.white : Colors.black),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Transform.scale(
      scale: isSelected ? 1.1 : 1.0,
      child: Container(
        width: cardWidth,
        margin: cardMargin,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Consumer<ThemeProvider>(
              builder: (context, themeProvider, child) {
                return Container(
                  decoration: isSelected ? BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: themeProvider.isDarkTheme ? Colors.white.withOpacity(0.6) : Colors.black.withOpacity(0.6),
                        blurRadius: 12,
                        spreadRadius: 2,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ) : null,
                  child: Card(
                    elevation: 3,
                    clipBehavior: Clip.antiAlias,
                    child: SizedBox(width: 80, height: 80, child: Icon(Icons.videogame_asset, size: 48)),
                  ),
                );
              },
            ),
            SizedBox(height: 4),
            Flexible(
              child: Consumer<ThemeProvider>(
                builder: (context, themeProvider, child) {
                  return Text(
                    item.toString(),
                    style: TextStyle(fontSize: 11, color: themeProvider.isDarkTheme ? Colors.white : Colors.black),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _activateSelected() {
    if (_focusedCategory == null) return;
    final items = gameCategories[_focusedCategory];
    if (items == null || items.isEmpty) return;
    final idx = _selectedIndexes[_focusedCategory] ?? 0;
    final item = items[idx];
    if (item is AppInfo) {
      _launchApp(item.packageName);
    } else if (item is Map) {
      final detailPageKey = GlobalKey<GameDetailPageState>();
      Navigator.push(context, MaterialPageRoute(builder: (detailContext) => 
        ControllerNavigationWrapper(
          onBack: () {
            Navigator.of(detailContext).pop();
            // Reset state when returning
            _resetSelectionState();
          },
          onNext: () {},
          onNavigate: (dx, dy) => detailPageKey.currentState?.onNavigate(dx, dy),
          child: GameDetailPage(key: detailPageKey, game: Map<String, dynamic>.from(item)),
        )
      )).then((_) {
        // Reset state when navigation completes
        _resetSelectionState();
      });
    }
  }

  void _resetSelectionState() {
    setState(() {
      for (var category in gameCategories.keys) {
        _selectedIndexes[category] = 0;
        _scrollControllers[category]?.animateTo(0, duration: Duration(milliseconds: 100), curve: Curves.easeOut);
      }
    });
  }

  void _moveSelection(int delta) {
    final now = DateTime.now();
    if (now.difference(_lastNav).inMilliseconds < 200) return; // Reduced debounce
    _lastNav = now;
    if (_focusedCategory == null) return;
    final items = gameCategories[_focusedCategory];
    if (items == null || items.isEmpty) return;
    final current = _selectedIndexes[_focusedCategory] ?? 0;
    final next = (current + delta).clamp(0, items.length - 1);
    if (next != current) {
      setState(() {
        _selectedIndexes[_focusedCategory!] = next;
        _scrollControllers[_focusedCategory!]?.animateTo(next * 160.0, duration: Duration(milliseconds: 200), curve: Curves.easeInOut);
      });
    }
  }

  void _moveCategory(int delta) {
    final now = DateTime.now();
    if (now.difference(_lastNav).inMilliseconds < 350) return;
    _lastNav = now;
    final keys = gameCategories.keys.toList();
    if (keys.isEmpty) return;
    int currentIdx = 0;
    if (_focusedCategory != null) {
      currentIdx = keys.indexOf(_focusedCategory!);
      if (currentIdx == -1) currentIdx = 0;
    }
    final nextIdx = (currentIdx + delta).clamp(0, keys.length - 1);
    if (nextIdx != currentIdx) {
      setState(() {
        _focusedCategory = keys[nextIdx];
        final category = keys[nextIdx];
        final controller = _scrollControllers[category];
        final itemWidth = 160.0;
        int firstVisible = 0;
        if (controller != null) {
          firstVisible = (controller.offset / itemWidth).round();
        }
        _selectedIndexes[category] = firstVisible;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToCategory(nextIdx));
    }
  }

  void _scrollToCategory(int categoryIdx) {
    final double rowHeight = 170.0;
    _mainScrollController.animateTo(categoryIdx * rowHeight, duration: Duration(milliseconds: 300), curve: Curves.easeInOut);
  }

  void _addScrollListeners() {
    for (var entry in gameCategories.entries) {
      final category = entry.key;
      if (_scrollControllers[category] != null && !_scrollControllers[category]!.hasListeners) {
        _scrollControllers[category]!.addListener(() {
          final controller = _scrollControllers[category]!;
          final itemWidth = 160.0;
          final firstVisible = (controller.offset / itemWidth).round();
          if (_selectedIndexes[category] != firstVisible && firstVisible >= 0 && firstVisible < (gameCategories[category]?.length ?? 0)) {
            setState(() => _selectedIndexes[category] = firstVisible);
          }
        });
      }
    }
  }

  @override
  void didUpdateWidget(covariant GameLibrary oldWidget) {
    super.didUpdateWidget(oldWidget);
    _addScrollListeners();
  }

  @override
  Widget build(BuildContext context) {
    return ControllerNavigationWrapper(
      onBack: () {
        if (Navigator.of(context).canPop()) Navigator.of(context).pop();
      },
      onNext: () => _activateSelected(),
      onNavigate: (dx, dy) {
        if (dx != 0) _moveSelection(dx);
        if (dy != 0) _moveCategory(dy);
      },
      child: ListView(
        controller: _mainScrollController,
        scrollDirection: Axis.vertical,
        padding: EdgeInsets.zero,
        children: gameCategories.entries.map((entry) {
          final category = entry.key;
          final items = entry.value;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 16, top: 16),
                child: Consumer<ThemeProvider>(
                  builder: (context, themeProvider, child) {
                    return Text(
                      category,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: themeProvider.isDarkTheme ? Colors.white : Colors.black,
                      ),
                    );
                  },
                ),
              ),
              SizedBox(height: 8),
              SizedBox(
                height: category == "Popular Now" ? 140 : 130,
                child: ListView.builder(
                  controller: _scrollControllers[category],
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  itemCount: items.length,
                  itemBuilder: (context, index) => _buildGameItem(items[index], category, index),
                ),
              ),
              SizedBox(height: 8),
            ],
          );
        }).toList(),
      ),
    );
  }
}