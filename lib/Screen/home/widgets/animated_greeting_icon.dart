import 'package:flutter/material.dart';

class AnimatedGreetingIcon extends StatefulWidget {
  const AnimatedGreetingIcon({super.key, required this.isMorning});

  final bool isMorning;

  @override
  State<AnimatedGreetingIcon> createState() => _AnimatedGreetingIconState();
}

class _AnimatedGreetingIconState extends State<AnimatedGreetingIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<double> _rotation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);

    _scale = Tween<double>(begin: 0.9, end: 1.1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _rotation = Tween<double>(begin: -0.12, end: 0.12).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMorning = widget.isMorning;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: _scale.value,
          child: Transform.rotate(
            angle: isMorning ? _rotation.value : _rotation.value * 0.4,
            child: Container(
              width: 35,
              height: 35,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isMorning
                    ? const Color(0xFFFFF3D6)
                    : const Color(0xFFE8EDF7),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isMorning ? Icons.wb_sunny_rounded : Icons.nights_stay_rounded,
                color: isMorning
                    ? const Color(0xFFF5A623)
                    : const Color(0xFF5B6B8C),
                size: 24,
              ),
            ),
          ),
        );
      },
    );
  }
}
