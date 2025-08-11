import 'package:flutter/material.dart';
import 'dart:math';

class AnimatedGradientBackground extends StatefulWidget {
  final Widget child;

  const AnimatedGradientBackground({Key? key, required this.child}) : super(key: key);

  @override
  _AnimatedGradientBackgroundState createState() => _AnimatedGradientBackgroundState();
}

class _AnimatedGradientBackgroundState extends State<AnimatedGradientBackground>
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

    // Initialize first and second colors
    _color1Begin = _randomColor();
    _color1End = _randomColor();
    _color2Begin = _randomColor();
    _color2End = _randomColor();

    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: 5),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        // When animation ends, move end colors to begin colors
        // and generate new end colors for smooth looping
        _color1Begin = _color1End;
        _color1End = _randomColor();
        _color2Begin = _color2End;
        _color2End = _randomColor();

        _controller.forward(from: 0);
      }
    });

    _controller.forward();
  }

  Color _randomColor() {
    return Color.fromARGB(
      255,
      100 + _random.nextInt(156), // Avoid too dark colors
      100 + _random.nextInt(156),
      100 + _random.nextInt(156),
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
