import 'package:flutter/material.dart';
import 'services/playstore_finder_scraper.dart';

class TestScraperScreen extends StatefulWidget {
  @override
  _TestScraperScreenState createState() => _TestScraperScreenState();
}

class _TestScraperScreenState extends State<TestScraperScreen> {
  List<String> scrapedGames = [];
  bool isLoading = false;
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Test Scraper')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                ElevatedButton(
                  onPressed: isLoading ? null : _testOnePage,
                  child: Text('Test One Page'),
                ),
                SizedBox(width: 10),
                ElevatedButton(
                  onPressed: isLoading ? null : _scrapeMultiplePages,
                  child: Text('Scrape 10 Pages'),
                ),
              ],
            ),
            SizedBox(height: 20),
            if (isLoading)
              CircularProgressIndicator()
            else
              Expanded(
                child: ListView.builder(
                  itemCount: scrapedGames.length,
                  itemBuilder: (context, index) {
                    return ListTile(
                      title: Text(scrapedGames[index]),
                      leading: Text('${index + 1}'),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
  
  void _testOnePage() async {
    setState(() {
      isLoading = true;
      scrapedGames.clear();
    });
    
    await PlaystoreFinderScraper.testScrapeOnePage();
    
    setState(() {
      isLoading = false;
    });
  }
  
  void _scrapeMultiplePages() async {
    setState(() {
      isLoading = true;
      scrapedGames.clear();
    });
    
    List<String> games = await PlaystoreFinderScraper.scrapeAllGamepadGames();
    
    setState(() {
      scrapedGames = games;
      isLoading = false;
    });
  }
}