import 'dart:math';
import 'package:flutter/material.dart';

class WaveformVisualizer extends StatefulWidget {
  final double amplitude; // 0..1
  final bool isActive;
  final int barCount;

  const WaveformVisualizer({
    super.key,
    required this.amplitude,
    required this.isActive,
    this.barCount = 32,
  });

  @override
  State<WaveformVisualizer> createState() => _WaveformVisualizerState();
}

class _WaveformVisualizerState extends State<WaveformVisualizer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final Random _random = Random();
  late List<double> _bars;

  @override
  void initState() {
    super.initState();
    _bars = List.filled(widget.barCount, 0.1);
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    )..addListener(_updateBars);

    if (widget.isActive) _controller.repeat();
  }

  @override
  void didUpdateWidget(WaveformVisualizer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.isActive && _controller.isAnimating) {
      _controller.stop();
      setState(() {
        _bars = List.filled(widget.barCount, 0.05);
      });
    }
  }

  void _updateBars() {
    if (!widget.isActive) return;
    setState(() {
      _bars = List.generate(widget.barCount, (i) {
        final base = widget.amplitude.clamp(0.05, 1.0);
        final noise = (_random.nextDouble() - 0.5) * 0.4;
        return (base + noise).clamp(0.05, 1.0);
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return LayoutBuilder(
      builder: (context, constraints) {
        final barWidth = (constraints.maxWidth / widget.barCount) * 0.55;
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: List.generate(
            widget.barCount,
            (i) => Padding(
              padding: EdgeInsets.symmetric(
                  horizontal: (constraints.maxWidth / widget.barCount) * 0.225),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 80),
                width: barWidth,
                height: constraints.maxHeight * _bars[i],
                decoration: BoxDecoration(
                  color: color
                      .withAlpha((0.5 + _bars[i] * 0.5 * 205).round()),
                  borderRadius: BorderRadius.circular(barWidth / 2),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
