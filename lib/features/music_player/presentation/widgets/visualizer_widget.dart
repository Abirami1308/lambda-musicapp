import 'dart:math';
import 'package:flutter/material.dart';

class VisualizerWidget extends StatefulWidget {
  final bool isPlaying;
  final Color color;

  const VisualizerWidget({super.key, required this.isPlaying, required this.color});

  @override
  State<VisualizerWidget> createState() => _VisualizerWidgetState();
}

class _VisualizerWidgetState extends State<VisualizerWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isPlaying) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(30, (index) => _buildBar(0.1)),
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: List.generate(30, (index) {
            final wave = sin((_controller.value * 2 * pi) + (index * 0.5));
            final height = 0.2 + (wave.abs() * 0.8);
            return _buildBar(height);
          }),
        );
      },
    );
  }

  Widget _buildBar(double heightFactor) {
    return Container(
      width: 4,
      height: 40 * heightFactor,
      margin: const EdgeInsets.symmetric(horizontal: 1.5),
      decoration: BoxDecoration(
        color: widget.color.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}

