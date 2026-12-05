import 'dart:math';
import 'package:flutter/material.dart';

class FloatingHeartsBackground extends StatefulWidget {
  final Color heartColor;
  final Widget child;

  const FloatingHeartsBackground({
    super.key,
    required this.heartColor,
    required this.child,
  });

  @override
  State<FloatingHeartsBackground> createState() =>
      _FloatingHeartsBackgroundState();
}

class _FloatingHeartsBackgroundState extends State<FloatingHeartsBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_HeartParticle> _particles;

  @override
  void initState() {
    super.initState();
    final rng = Random(42);
    _particles = List.generate(14, (index) {
      return _HeartParticle(
        xFraction: rng.nextDouble(),
        yOffset: rng.nextDouble(),
        size: 12 + rng.nextDouble() * 14,
        speed: 0.35 + rng.nextDouble() * 0.5,
        opacity: 0.08 + rng.nextDouble() * 0.12,
        swayPhase: rng.nextDouble() * pi * 2,
      );
    });

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                return CustomPaint(
                  painter: _FloatingHeartsPainter(
                    progress: _controller.value,
                    particles: _particles,
                    color: widget.heartColor,
                  ),
                );
              },
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _HeartParticle {
  final double xFraction;
  final double yOffset;
  final double size;
  final double speed;
  final double opacity;
  final double swayPhase;

  const _HeartParticle({
    required this.xFraction,
    required this.yOffset,
    required this.size,
    required this.speed,
    required this.opacity,
    required this.swayPhase,
  });
}

class _FloatingHeartsPainter extends CustomPainter {
  final double progress;
  final List<_HeartParticle> particles;
  final Color color;

  const _FloatingHeartsPainter({
    required this.progress,
    required this.particles,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      final yProgress = (p.yOffset + progress * p.speed) % 1.0;
      final y = size.height * (1.0 - yProgress);
      final sway = sin(yProgress * pi * 4 + p.swayPhase) * 14;
      final x = size.width * p.xFraction + sway;

      final paint = Paint()
        ..color = color.withValues(alpha: p.opacity)
        ..style = PaintingStyle.fill;

      _drawHeart(canvas, Offset(x, y), p.size, paint);
    }
  }

  void _drawHeart(Canvas canvas, Offset center, double size, Paint paint) {
    final path = Path();
    final w = size;
    final h = size;
    path.moveTo(center.dx, center.dy + h * 0.35);
    path.cubicTo(
      center.dx - w * 0.65,
      center.dy - h * 0.1,
      center.dx - w * 0.35,
      center.dy - h * 0.65,
      center.dx,
      center.dy - h * 0.2,
    );
    path.cubicTo(
      center.dx + w * 0.35,
      center.dy - h * 0.65,
      center.dx + w * 0.65,
      center.dy - h * 0.1,
      center.dx,
      center.dy + h * 0.35,
    );
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _FloatingHeartsPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}

class HeartBurstOverlay extends StatefulWidget {
  final Color color;
  final int triggerCount;

  const HeartBurstOverlay({
    super.key,
    required this.color,
    required this.triggerCount,
  });

  @override
  State<HeartBurstOverlay> createState() => _HeartBurstOverlayState();
}

class _HeartBurstOverlayState extends State<HeartBurstOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  final List<_BurstHeart> _bursts = [];
  final Random _rng = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );
  }

  @override
  void didUpdateWidget(covariant HeartBurstOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.triggerCount != oldWidget.triggerCount &&
        widget.triggerCount > 0) {
      _spawnBurst();
    }
  }

  void _spawnBurst() {
    _bursts
      ..clear()
      ..addAll(
        List.generate(16, (i) {
          final angle = -pi / 2 + (_rng.nextDouble() - 0.5) * 1.9;
          final distance = 70 + _rng.nextDouble() * 140;
          return _BurstHeart(
            dx: cos(angle) * distance,
            dy: sin(angle) * distance,
            size: 14 + _rng.nextDouble() * 12,
          );
        }),
      );
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          if (!_controller.isAnimating || _bursts.isEmpty) {
            return const SizedBox.shrink();
          }
          final t = Curves.easeOutCubic.transform(_controller.value);
          final opacity = (1.0 - _controller.value).clamp(0.0, 1.0);
          return Stack(
            alignment: Alignment.center,
            children: _bursts.map((b) {
              return Transform.translate(
                offset: Offset(b.dx * t, b.dy * t),
                child: Opacity(
                  opacity: opacity,
                  child: Icon(
                    Icons.favorite,
                    color: widget.color,
                    size: b.size,
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}

class _BurstHeart {
  final double dx;
  final double dy;
  final double size;

  const _BurstHeart({
    required this.dx,
    required this.dy,
    required this.size,
  });
}
