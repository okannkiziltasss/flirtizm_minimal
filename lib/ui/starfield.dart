import 'dart:math';
import 'package:flutter/material.dart';

class Starfield extends StatelessWidget {
  final int starCount;
  final double opacity;

  const Starfield({
    super.key,
    this.starCount = 110,
    this.opacity = 0.55,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: _StarfieldAnim(
        starCount: starCount,
        opacity: opacity,
      ),
    );
  }
}

class _StarfieldAnim extends StatefulWidget {
  final int starCount;
  final double opacity;

  const _StarfieldAnim({
    required this.starCount,
    required this.opacity,
  });

  @override
  State<_StarfieldAnim> createState() => _StarfieldAnimState();
}

class _StarfieldAnimState extends State<_StarfieldAnim>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(seconds: 6))
      ..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) {
        return CustomPaint(
          painter: _StarPainter(
            t: _c.value,
            starCount: widget.starCount,
            opacity: widget.opacity,
          ),
          size: Size.infinite,
        );
      },
    );
  }
}

class _StarPainter extends CustomPainter {
  final double t;
  final int starCount;
  final double opacity;

  _StarPainter({
    required this.t,
    required this.starCount,
    required this.opacity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = Random(42);
    final paint = Paint()..style = PaintingStyle.fill;

    for (int i = 0; i < starCount; i++) {
      final x = rnd.nextDouble() * size.width;
      final y = rnd.nextDouble() * size.height;

      final base = 0.20 + rnd.nextDouble() * 0.60;
      final phase = rnd.nextDouble() * pi * 2;
      final tw = (sin((t * 2 * pi) + phase) + 1) / 2; // 0..1

      final a = (base * (0.55 + tw * 0.75) * opacity).clamp(0.0, 1.0);
      final r = 0.6 + rnd.nextDouble() * 1.6;

      paint.color = Colors.white.withOpacity(a);
      canvas.drawCircle(Offset(x, y), r, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _StarPainter oldDelegate) {
    return oldDelegate.t != t ||
        oldDelegate.starCount != starCount ||
        oldDelegate.opacity != opacity;
  }
}