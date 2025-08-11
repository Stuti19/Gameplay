import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'package:provider/provider.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'widgets/ThemeAwareBackground.dart';
import 'providers/theme_provider.dart';
import 'controller_navigation_wrapper.dart';

class GameDetailPage extends StatefulWidget {
  final Map<String, dynamic> game;
  const GameDetailPage({Key? key, required this.game}) : super(key: key);

  @override
  State<GameDetailPage> createState() => GameDetailPageState();
}

class GameDetailPageState extends State<GameDetailPage> {
  late YoutubePlayerController _controller;
  final ScrollController _scrollController = ScrollController();
  final ScrollController _screenshotController = ScrollController();

  void onNavigate(int dx, int dy) {
    // Scroll vertically by 100 pixels per D-pad press
    if (dy != 0 && _scrollController.hasClients) {
      try {
        final newOffset = (_scrollController.offset + dy * 100).clamp(
          0.0,
          _scrollController.position.maxScrollExtent,
        );
        _scrollController.animateTo(
          newOffset,
          duration: Duration(milliseconds: 200),
          curve: Curves.easeInOut,
        );
      } catch (e) {
        print('Scroll error: $e');
      }
    }
    // Handle horizontal navigation for screenshots
    if (dx != 0 && _screenshotController.hasClients) {
      try {
        final newOffset = (_screenshotController.offset + dx * 188).clamp(
          0.0,
          _screenshotController.position.maxScrollExtent,
        );
        _screenshotController.animateTo(
          newOffset,
          duration: Duration(milliseconds: 200),
          curve: Curves.easeInOut,
        );
      } catch (e) {
        print('Screenshot scroll error: $e');
      }
    }
  }

  @override
  void initState() {
    super.initState();
    final videoUrl = widget.game['videoUrl'];
    final videoId = YoutubePlayer.convertUrlToId(videoUrl ?? '');
    // print('Video URL: $videoUrl');
    // print('Video ID: $videoId');

    _controller = YoutubePlayerController(
      initialVideoId: videoId ?? '',
      flags: const YoutubePlayerFlags(
        autoPlay: true,
        mute: true,
        loop: true,
        hideControls: true,
        disableDragSeek: true,
        controlsVisibleAtStart: false,
        hideThumbnail: true,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = widget.game;
    final screenshots = (game['screenshots'] as List?)?.cast<String>() ?? [];
    String description = game['description'] ?? '';
    final features = game['features'] ?? [];
    final iconUrl = game['imageUrl'] ?? game['thumbnailUrl'];

    // Concatenate features to description for a longer Play Store-like description
    if (features is List && features.isNotEmpty) {
      description += '\n\nFeatures:\n';
      for (final f in features) {
        description += '• $f\n';
      }
    }

    return ControllerNavigationWrapper(
      onNavigate: onNavigate,
      onBack: () {
        // Clear navigation stack and go to home
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => HomeScreen()),
          (route) => false,
        );
      },
      child: ThemeAwareBackground(
        child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Consumer<ThemeProvider>(
            builder: (context, themeProvider, child) {
              return Text(
                game['name'] ?? game['title'] ?? 'Game',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: themeProvider.isDarkTheme ? Colors.white : Colors.black,
                ),
              );
            },
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: BackButton(
            onPressed: () {
              // Clear navigation stack and go to home
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => HomeScreen()),
                (route) => false,
              );
            },
          ),
        ),
        body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left: Icon (1/4 of width)
            Expanded(
              flex: 1,
              child: Column(
                children: [
                  if (iconUrl != null)
                    Image.network(
                      iconUrl,
                      width: 100,
                      height: 100,
                      fit: BoxFit.cover,
                    ),
                  const SizedBox(height: 16),
                  Consumer<ThemeProvider>(
                    builder: (context, themeProvider, child) {
                      return Text(
                        game['title'] ?? '',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 24,
                          color: themeProvider.isDarkTheme ? Colors.white : Colors.black,
                        ),
                        textAlign: TextAlign.center,
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            // Right: Video, screenshots, description (3/4 of width)
            Expanded(
              flex: 3,
              child: ScrollbarTheme(
                data: ScrollbarThemeData(
                  thumbColor: MaterialStateProperty.all(Colors.grey),
                  trackColor: MaterialStateProperty.all(Colors.grey[300]),
                  radius: Radius.zero,
                  thickness: MaterialStateProperty.all(8),
                ),
                child: Scrollbar(
                  thumbVisibility: true,
                  trackVisibility: true,
                  thickness: 8,
                  radius: Radius.zero,
                  interactive: true,
                  scrollbarOrientation: ScrollbarOrientation.right,
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Video with negative margin to hide black bars
                        Transform.translate(
                          offset: const Offset(-40, -40), // shift up and left
                          child: SizedBox(
                            height: 350, // larger than before
                            width: 720,  // larger than before
                            child: YoutubePlayerBuilder(
                              player: YoutubePlayer(
                                controller: _controller,
                                showVideoProgressIndicator: false,
                                bottomActions: const [],
                              ),
                              builder: (context, player) => player,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (screenshots.isNotEmpty)
                          SizedBox(
                            height: 120,
                            child: ListView.separated(
                              controller: _screenshotController,
                              scrollDirection: Axis.horizontal,
                              itemCount: screenshots.length,
                              separatorBuilder: (_, __) => const SizedBox(width: 8),
                              itemBuilder: (context, i) => Image.network(
                                screenshots[i],
                                width: 180,
                                height: 120,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        const SizedBox(height: 16),
                        Consumer<ThemeProvider>(
                          builder: (context, themeProvider, child) {
                            return Text(
                              "Description",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: themeProvider.isDarkTheme ? Colors.white : Colors.black,
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 4),
                        Consumer<ThemeProvider>(
                          builder: (context, themeProvider, child) {
                            return Text(
                              description,
                              style: TextStyle(
                                color: themeProvider.isDarkTheme ? Colors.white : Colors.black,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      )
      )
    );
  }
}