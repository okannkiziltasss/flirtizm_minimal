import 'package:flutter/material.dart';

class NeonText extends StatelessWidget {
  final String text;
  final double fontSize;
  final FontWeight fontWeight;

  const NeonText(
      this.text, {
        super.key,
        this.fontSize = 18,
        this.fontWeight = FontWeight.w800,
      });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        color: Colors.white,
        fontSize: fontSize,
        fontWeight: fontWeight,
        shadows: [
          Shadow(
            color: const Color(0xFFB388FF).withOpacity(0.65),
            blurRadius: 18,
          ),
          Shadow(
            color: const Color(0xFFB388FF).withOpacity(0.30),
            blurRadius: 34,
          ),
        ],
      ),
    );
  }
}

class NeonIcon extends StatelessWidget {
  final IconData icon;
  final double size;

  const NeonIcon(this.icon, {super.key, this.size = 24});

  @override
  Widget build(BuildContext context) {
    return Icon(
      icon,
      size: size,
      color: Colors.white,
      shadows: [
        Shadow(
          color: const Color(0xFFB388FF).withOpacity(0.60),
          blurRadius: 18,
        ),
      ],
    );
  }
}