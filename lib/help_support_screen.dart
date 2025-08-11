import 'package:flutter/material.dart';
import 'widgets/AnimatedGradientBackground.dart';
import 'controller_navigation_wrapper.dart';

class HelpSupportScreen extends StatefulWidget {
  @override
  _HelpSupportScreenState createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  int _selectedIndex = 0;
  final List<String> _supportOptions = ['Contact Us', 'Give Feedback', 'FAQ', 'About Us'];
  void _onOptionTapped(String option) {
    // Handle different support options
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$option clicked'),
        backgroundColor: Colors.black87,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ControllerNavigationWrapper(
      onNavigate: (dx, dy) {
        if (dy != 0) {
          int newIndex = _selectedIndex + dy;
          if (newIndex >= 0 && newIndex < _supportOptions.length) {
            setState(() {
              _selectedIndex = newIndex;
            });
          }
        }
      },
      onNext: () => _onOptionTapped(_supportOptions[_selectedIndex]),
      child: AnimatedGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text('Help & Support'),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height - kToolbarHeight - MediaQuery.of(context).padding.top - MediaQuery.of(context).padding.bottom,
              ),
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Text(
                      'How can we help you?',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 15),
                    _buildSupportOption(
                      'Contact Us',
                      Icons.email,
                      'Get in touch with our support team',
                      0,
                    ),
                    _buildSupportOption(
                      'Give Feedback',
                      Icons.feedback,
                      'Share your thoughts and suggestions',
                      1,
                    ),
                    _buildSupportOption(
                      'FAQ',
                      Icons.help,
                      'Frequently asked questions',
                      2,
                    ),
                    _buildSupportOption(
                      'About Us',
                      Icons.info,
                      'Learn more about SpinBot',
                      3,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
    );
  }

  Widget _buildSupportOption(
    String title,
    IconData icon,
    String subtitle,
    int index,
  ) {
    return Container(
      margin: EdgeInsets.only(bottom: 15),
      child: ListTile(
        leading: Icon(
          icon,
          color: Colors.white,
          size: 30,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            color: Colors.white70,
            fontSize: 14,
          ),
        ),
        onTap: () => _onOptionTapped(title),
        selected: _selectedIndex == index,
        selectedTileColor: Colors.white.withOpacity(0.3),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        tileColor: Colors.white.withOpacity(0.1),
      ),
    );
  }
}