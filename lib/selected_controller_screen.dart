import 'package:flutter/material.dart';
import 'widgets/AnimatedGradientBackground.dart';

class SelectedControllerScreen extends StatelessWidget {
  // This would normally come from your app state/preferences
  final String selectedController = 'spinbot'; // or 'other'

  @override
  Widget build(BuildContext context) {
    return AnimatedGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text('Selected Controller'),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Text(
                'Connected Controller',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 20),
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white30, width: 2),
                ),
                child: Column(
                  children: [
                    Image.asset(
                      selectedController == 'spinbot' 
                          ? 'assets/controller.png'
                          : 'assets/other_controller.png',
                      width: 250,
                      height: 250,
                      fit: BoxFit.contain,
                    ),
                    SizedBox(height: 15),
                    Text(
                      selectedController == 'spinbot' 
                          ? 'SpinBot Controller'
                          : 'Other Controller',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}