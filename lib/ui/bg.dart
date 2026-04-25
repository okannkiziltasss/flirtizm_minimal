import 'package:flutter/material.dart';

class AppBg extends StatelessWidget {
  final Widget child;

  // Arkaplan görselinin opacitysi
  final double imageOpacity;

  // Genel karartma (çok düşük tut)
  final double darken;

  // Mor tint (camın saydam görünmesi için düşük tut)
  final double purpleOpacity;

  const AppBg({
    super.key,
    required this.child,
    this.imageOpacity = 1.0,
    this.darken = 0.04,        // ✅ düşük
    this.purpleOpacity = 0.12, // ✅ düşük
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // BG image
        Positioned.fill(
          child: Opacity(
            opacity: imageOpacity,
            child: Image.asset(
              "assets/bg_space.png",
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) {
                // asset yoksa siyah ekran olmasın diye fallback
                return const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment.topCenter,
                      radius: 1.3,
                      colors: [
                        Color(0xFF8B4BFF),
                        Color(0xFF5A2D82),
                        Color(0xFF2B0A4B),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),

        // ✅ Mor tint (gradient — üstte biraz daha yoğun)
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF7B2CFF).withOpacity(purpleOpacity),
                  const Color(0xFF4A148C).withOpacity(purpleOpacity * 0.70),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.55, 1.0],
              ),
            ),
          ),
        ),

        // ✅ Çok hafif karartma
        Positioned.fill(
          child: Container(
            color: Colors.black.withOpacity(darken),
          ),
        ),

        child,
      ],
    );
  }
}