import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:provider/provider.dart';

import '../ui/bg.dart';
import '../language/language_controller.dart';
import 'category_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late final AnimationController _glowController;
  late final Animation<double> _logoGlow;
  late final Animation<double> _buttonGlow;

  @override
  void initState() {
    super.initState();

    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _logoGlow = Tween<double>(begin: 0.25, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );

    _buttonGlow = Tween<double>(begin: 0.35, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  void _openLanguageSheet(BuildContext context) {
    final lang = context.read<LanguageController>();

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF2B0A4B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (_) {
        return SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text(
                  "Türkçe",
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                ),
                onTap: () {
                  if (lang.isEnglish) lang.toggle();
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: const Text(
                  "English",
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                ),
                onTap: () {
                  if (!lang.isEnglish) lang.toggle();
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBg(
        purpleOpacity: 0.14,
        darken: 0.05,
        child: Stack(
          children: [
            // ⭐ Starfield
            Positioned.fill(
              child: _Starfield(
                starCount: 240,
                starSpeedMin: 0.020,
                starSpeedMax: 0.075,
                shooterMinGap: 2.2,
                shooterMaxGap: 4.8,
              ),
            ),

            // 🌍 Dil ikonu
            SafeArea(
              child: Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 6, top: 2),
                  child: IconButton(
                    onPressed: () => _openLanguageSheet(context),
                    icon: const Icon(Icons.language, color: Colors.white, size: 24),
                    splashRadius: 20,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                  ),
                ),
              ),
            ),

            SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // 🔥 Logo glow
                          AnimatedBuilder(
                            animation: _logoGlow,
                            builder: (context, child) {
                              final g = _logoGlow.value;
                              return Container(
                                decoration: BoxDecoration(
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFFB388FF).withOpacity(0.60 * g),
                                      blurRadius: 80 * g,
                                      spreadRadius: 12 * g,
                                    ),
                                    BoxShadow(
                                      color: const Color(0xFFD6A6FF).withOpacity(0.35 * g),
                                      blurRadius: 180 * g,
                                      spreadRadius: 34 * g,
                                    ),
                                    BoxShadow(
                                      color: const Color(0xFF7B2CFF).withOpacity(0.18 * g),
                                      blurRadius: 260 * g,
                                      spreadRadius: 48 * g,
                                    ),
                                  ],
                                ),
                                child: child,
                              );
                            },
                            child: SizedBox(
                              width: MediaQuery.of(context).size.width * 0.98,
                              child: Image.asset(
                                "assets/logo.png",
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),

                          const SizedBox(height: 56),

                          // 🔥 Play glow
                          AnimatedBuilder(
                            animation: _buttonGlow,
                            builder: (context, _) {
                              return _GlowingPlay(
                                intensity: _buttonGlow.value,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => const CategoryScreen()),
                                  );
                                },
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlowingPlay extends StatelessWidget {
  final double intensity;
  final VoidCallback onTap;

  const _GlowingPlay({
    required this.intensity,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final i = intensity;

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 460,
            height: 290,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              gradient: RadialGradient(
                colors: [
                  const Color(0xFFD6A6FF).withOpacity(0.34 * i),
                  const Color(0xFFB388FF).withOpacity(0.18 * i),
                  const Color(0xFF7B2CFF).withOpacity(0.09 * i),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.55, 0.75, 1.0],
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFD6A6FF).withOpacity(0.65 * i),
                  blurRadius: 85 * i,
                  spreadRadius: 12,
                ),
                BoxShadow(
                  color: const Color(0xFFB388FF).withOpacity(0.32 * i),
                  blurRadius: 190 * i,
                  spreadRadius: 30,
                ),
              ],
            ),
            child: const Icon(
              Icons.play_arrow_rounded,
              color: Colors.white,
              size: 98,
            ),
          ),
        ],
      ),
    );
  }
}

// Yıldızlar
class _Starfield extends StatefulWidget {
  final int starCount;
  final double starSpeedMin;
  final double starSpeedMax;
  final double shooterMinGap;
  final double shooterMaxGap;

  const _Starfield({
    this.starCount = 180,
    this.starSpeedMin = 0.015,
    this.starSpeedMax = 0.055,
    this.shooterMinGap = 3.5,
    this.shooterMaxGap = 7.5,
  });

  @override
  State<_Starfield> createState() => _StarfieldState();
}

class _StarfieldState extends State<_Starfield> with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final ValueNotifier<double> _tSec = ValueNotifier<double>(0);

  final math.Random _rng = math.Random(7);
  List<_Star> _stars = [];
  Size _lastSize = Size.zero;

  final List<_ShootingStar> _shooters = [];
  double _nextShootAt = 0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) {
      _tSec.value = elapsed.inMilliseconds / 1000.0;
    })..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _tSec.dispose();
    super.dispose();
  }

  void _ensureStars(Size size) {
    if (size == Size.zero) return;
    if (_stars.isNotEmpty && _lastSize == size) return;

    _lastSize = size;

    _stars = List.generate(widget.starCount, (_) {
      return _Star(
        x: _rng.nextDouble(),
        y: _rng.nextDouble(),
        r: 0.55 + _rng.nextDouble() * 2.2,
        v: widget.starSpeedMin + _rng.nextDouble() * (widget.starSpeedMax - widget.starSpeedMin),
        tw: _rng.nextDouble() * 2 * math.pi,
      );
    });
  }

  void _maybeSpawnShooter(double tSec) {
    if (tSec < _nextShootAt) return;

    _nextShootAt =
        tSec + widget.shooterMinGap + _rng.nextDouble() * (widget.shooterMaxGap - widget.shooterMinGap);

    final x0 = _rng.nextDouble() * 0.92 + 0.04;
    final y0 = _rng.nextDouble() * 0.30 + 0.03;

    final angle = (32 + _rng.nextDouble() * 26) * math.pi / 180.0;
    final speedPx = 1050 + _rng.nextDouble() * 650;
    final lengthPx = 220 + _rng.nextDouble() * 220;
    final life = 0.75 + _rng.nextDouble() * 0.65;

    _shooters.add(
      _ShootingStar(
        startSec: tSec,
        lifeSec: life,
        x0: x0,
        y0: y0,
        angle: angle,
        speedPx: speedPx,
        lengthPx: lengthPx,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: LayoutBuilder(
        builder: (_, c) {
          final size = Size(c.maxWidth, c.maxHeight);
          _ensureStars(size);

          return ValueListenableBuilder<double>(
            valueListenable: _tSec,
            builder: (_, t, __) {
              _maybeSpawnShooter(t);
              _shooters.removeWhere((s) => (t - s.startSec) > s.lifeSec);

              return CustomPaint(
                painter: _StarPainter(stars: _stars, t: t, shooters: _shooters),
              );
            },
          );
        },
      ),
    );
  }
}

class _Star {
  final double x, y, r, v, tw;
  _Star({required this.x, required this.y, required this.r, required this.v, required this.tw});
}

class _ShootingStar {
  final double startSec, lifeSec, x0, y0, angle, speedPx, lengthPx;
  _ShootingStar({
    required this.startSec,
    required this.lifeSec,
    required this.x0,
    required this.y0,
    required this.angle,
    required this.speedPx,
    required this.lengthPx,
  });
}

class _StarPainter extends CustomPainter {
  final List<_Star> stars;
  final double t;
  final List<_ShootingStar> shooters;

  _StarPainter({required this.stars, required this.t, required this.shooters});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();

    final vignette = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.transparent,
          Colors.black.withOpacity(0.18),
        ],
        stops: const [0.55, 1.0],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, vignette);

    for (final s in stars) {
      final yy = (s.y + s.v * t) % 1.0;
      final tw = 0.18 + 0.82 * (0.5 + 0.5 * math.sin(s.tw + t * 1.7));

      final c = Color.lerp(Colors.white, const Color(0xFFE1BEE7), 0.20)!;
      paint.color = c.withOpacity(0.06 + 0.58 * tw);

      final dx = s.x * size.width;
      final dy = yy * size.height;

      canvas.drawCircle(Offset(dx, dy), s.r, paint);

      if (s.r > 1.85) {
        final glow = Paint()
          ..color = c.withOpacity(0.11 * tw)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9);
        canvas.drawCircle(Offset(dx, dy), s.r * 2.8, glow);
      }
    }

    for (final sh in shooters) {
      final age = (t - sh.startSec).clamp(0.0, sh.lifeSec);
      final p = age / sh.lifeSec;

      final pe = (p < 0.5) ? (2 * p * p) : (1 - math.pow(-2 * p + 2, 2) / 2);

      final start = Offset(sh.x0 * size.width, sh.y0 * size.height);
      final dir = Offset(math.cos(sh.angle), math.sin(sh.angle));

      final head = start + dir * (sh.speedPx * pe);
      final tail = head - dir * sh.lengthPx;

      final fade = (p < 0.18)
          ? (p / 0.18)
          : (p > 0.86)
          ? ((1 - p) / 0.14)
          : 1.0;

      final colA = const Color(0xFFFFFFFF).withOpacity(0.0);
      final colB = const Color(0xFFE1BEE7).withOpacity(0.22 * fade);
      final colC = const Color(0xFFFFFFFF).withOpacity(0.92 * fade);

      final shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [colA, colB, colC],
        stops: const [0.0, 0.60, 1.0],
      ).createShader(Rect.fromPoints(tail, head));

      final linePaint = Paint()
        ..shader = shader
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round;

      final glowPaint = Paint()
        ..color = const Color(0xFFD6A6FF).withOpacity(0.28 * fade)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12)
        ..strokeWidth = 6.2
        ..strokeCap = StrokeCap.round;

      canvas.drawLine(tail, head, glowPaint);
      canvas.drawLine(tail, head, linePaint);

      final headPaint = Paint()
        ..color = const Color(0xFFFFFFFF).withOpacity(0.86 * fade)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);
      canvas.drawCircle(head, 3.4, headPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _StarPainter oldDelegate) => true;
}