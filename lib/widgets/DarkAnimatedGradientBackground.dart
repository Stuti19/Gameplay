import 'package:flutter/material.dart';
import 'dart:math';

class DarkAnimatedGradientBackground extends StatefulWidget {
  final Widget child;

  const DarkAnimatedGradientBackground({Key? key, required this.child}) : super(key: key);

  @override
  _DarkAnimatedGradientBackgroundState createState() => _DarkAnimatedGradientBackgroundState();
}

class _DarkAnimatedGradientBackgroundState extends State<DarkAnimatedGradientBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  late Color _color1Begin;
  late Color _color1End;
  late Color _color2Begin;
  late Color _color2End;

  final Random _random = Random();

  @override
  void initState() {
    super.initState();

    _color1Begin = _randomDarkColor();
    _color1End = _randomDarkColor();
    _color2Begin = _randomDarkColor();
    _color2End = _randomDarkColor();

    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: 5),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _color1Begin = _color1End;
        _color1End = _randomDarkColor();
        _color2Begin = _color2End;
        _color2End = _randomDarkColor();

        _controller.forward(from: 0);
      }
    });

    _controller.forward();
  }

  Color _randomDarkColor() {
    return Color.fromARGB(
      255,
      10 + _random.nextInt(80), // Dark range: 10-89
      10 + _random.nextInt(80),
      10 + _random.nextInt(80),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final color1 = Color.lerp(_color1Begin, _color1End, _controller.value)!;
        final color2 = Color.lerp(_color2Begin, _color2End, _controller.value)!;

        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [color1, color2],
            ),
          ),
          child: widget.child,
        );
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}