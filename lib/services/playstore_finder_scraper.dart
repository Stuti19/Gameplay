import 'package:http/http.dart' as http;
import 'dart:convert';

class PlaystoreFinderScraper {
  static const String _baseUrl = 'https://playstorefinder.com/game/';
  
  static Future<List<String>> scrapeAllGamepadGames() async {
    List<String> allGames = [];
    
    try {
      // Scrape first 10 pages to test (you can increase this)
      for (int page = 1; page <= 10; page++) {
        print('Scraping page $page...');
        
        String url = page == 1 
            ? '${_baseUrl}?filter_controls=gamepad'
            : '${_baseUrl}page/$page/?filter_controls=gamepad';
            
        final response = await http.get(Uri.parse(url));
        
        if (response.statusCode == 200) {
          List<String> pageGames = _parseGameNames(response.body);
          allGames.addAll(pageGames);
          print('Found ${pageGames.length} games on page $page');
          
          // Add delay to avoid overwhelming the server
          await Future.delayed(Duration(milliseconds: 500));
        } else {
          print('Failed to load page $page: ${response.statusCode}');
        }
      }
      
      print('Total games scraped: ${allGames.length}');
      return allGames;
      
    } catch (e) {
      print('Error scraping games: $e');
      return [];
    }
  }
  
  static List<String> _parseGameNames(String html) {
    List<String> gameNames = [];
    
    // Exact pattern for PlayStore Finder
    final pattern = RegExp(r'<h2 class="woocommerce-loop-product__title">([^<]+)</h2>', caseSensitive: false);
    final matches = pattern.allMatches(html);
    
    for (final match in matches) {
      String gameName = match.group(1)?.trim() ?? '';
      if (gameName.isNotEmpty && !gameNames.contains(gameName)) {
        gameNames.add(gameName);
      }
    }
    
    return gameNames;
  }
  
  // Test function to scrape just one page and see the HTML structure
  static Future<void> testScrapeOnePage() async {
    try {
      final response = await http.get(Uri.parse('${_baseUrl}?filter_controls=gamepad'));
      if (response.statusCode == 200) {
        print('Response status: ${response.statusCode}');
        print('Content length: ${response.body.length}');
        
        // Look for specific patterns in HTML
        if (response.body.contains('entry-title')) {
          print('Found entry-title in HTML');
        }
        if (response.body.contains('game/')) {
          print('Found game/ links in HTML');
        }
        
        // Show a sample of HTML around game links
        RegExp sampleRegex = RegExp(r'.{0,100}game/.{0,100}', caseSensitive: false);
        var sampleMatches = sampleRegex.allMatches(response.body);
        print('\nSample game-related HTML:');
        for (var match in sampleMatches.take(3)) {
          print('- ${match.group(0)}');
        }
        
        List<String> games = _parseGameNames(response.body);
        print('\nParsed games (${games.length} found):');
        for (String game in games.take(10)) {
          print('- $game');
        }
      }
    } catch (e) {
      print('Error: $e');
    }
  }
}