import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Exact Flutter port of the `ldrs` Quantum CSS loader
/// (`size: 45`, `speed: 1.75s`, `color: black`).
class QuantumLoader extends StatefulWidget {
  const QuantumLoader({
    super.key,
    this.size = 45,
    this.speed = const Duration(milliseconds: 1750),
    this.color = Colors.black,
  });

  final double size;
  final Duration speed;
  final Color color;

  @override
  State<QuantumLoader> createState() => _QuantumLoaderState();
}

class _QuantumLoaderState extends State<QuantumLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    // Container completes 1 full 360° rotation in `speed * 4` while each
    // particle completes 4 orbit cycles.
    _controller = AnimationController(
      vsync: this,
      duration: widget.speed * 4,
    )..repeat();
  }

  @override
  void didUpdateWidget(covariant QuantumLoader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.speed != widget.speed) {
      _controller.duration = widget.speed * 4;
      if (_controller.isAnimating) {
        _controller.repeat();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => CustomPaint(
          painter: _QuantumPainter(
            cycle4: _controller.value,
            color: widget.color,
          ),
        ),
      ),
    );
  }
}

class _ParticleSpec {
  const _ParticleSpec(this.angleDeg, this.delay);
  final double angleDeg;
  final double delay;
}

class _QuantumPainter extends CustomPainter {
  const _QuantumPainter({
    required this.cycle4,
    required this.color,
  });

  /// 0..1 over `speed * 4` (1 full container rotation = 4 particle orbits).
  final double cycle4;
  final Color color;

  static const List<_ParticleSpec> _particles = [
    _ParticleSpec(8, 0.0),
    _ParticleSpec(36, -0.4),
    _ParticleSpec(72, -0.9),
    _ParticleSpec(90, -0.5),
    _ParticleSpec(144, -0.3),
    _ParticleSpec(180, -0.2),
    _ParticleSpec(216, -0.6),
    _ParticleSpec(252, -0.7),
    _ParticleSpec(300, -0.1),
    _ParticleSpec(324, -0.8),
    _ParticleSpec(335, -1.2),
    _ParticleSpec(290, -0.5),
    _ParticleSpec(240, -0.2),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final center = Offset(size.width / 2, size.height / 2);
    final baseDotRadius = s * 0.175 / 2;
    final containerAngle = cycle4 * 2 * math.pi;
    final paint = Paint()..style = PaintingStyle.fill;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(containerAngle);

    for (final p in _particles) {
      // Negative CSS animation-delay advances the particle phase forward.
      final raw = (cycle4 * 4.0 - p.delay) % 1.0;
      final t = raw < 0 ? raw + 1.0 : raw;

      final double tx;
      final double scale;
      final double opacity;

      if (t < 0.25) {
        final u = t / 0.25;
        tx = _lerp(0.5, 0.0, u) * s;
        scale = _lerp(0.73684, 0.47368, u);
        opacity = _lerp(0.65, 0.30, u);
      } else if (t < 0.50) {
        final u = (t - 0.25) / 0.25;
        tx = _lerp(0.0, -0.5, u) * s;
        scale = _lerp(0.47368, 0.73684, u);
        opacity = _lerp(0.30, 0.65, u);
      } else if (t < 0.75) {
        final u = (t - 0.50) / 0.25;
        tx = _lerp(-0.5, 0.0, u) * s;
        scale = _lerp(0.73684, 1.0, u);
        opacity = _lerp(0.65, 1.0, u);
      } else {
        final u = (t - 0.75) / 0.25;
        tx = _lerp(0.0, 0.5, u) * s;
        scale = _lerp(1.0, 0.73684, u);
        opacity = _lerp(1.0, 0.65, u);
      }

      final rad = p.angleDeg * math.pi / 180.0;
      final dx = math.cos(rad) * tx;
      final dy = math.sin(rad) * tx;

      paint.color = color.withValues(alpha: opacity.clamp(0.0, 1.0));
      canvas.drawCircle(Offset(dx, dy), baseDotRadius * scale, paint);
    }

    canvas.restore();
  }

  static double _lerp(double a, double b, double t) => a + (b - a) * t;

  @override
  bool shouldRepaint(covariant _QuantumPainter oldDelegate) =>
      oldDelegate.cycle4 != cycle4 || oldDelegate.color != color;
}
