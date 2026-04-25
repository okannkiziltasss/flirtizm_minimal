import 'package:flutter/material.dart';

class GlowPulseButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTap;
  final double iconSize;

  const GlowPulseButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.iconSize = 72,
  });

  @override
  State<GlowPulseButton> createState() => _GlowPulseButtonState();
}

class _GlowPulseButtonState extends State<GlowPulseButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<double> _blur;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _scale = Tween(begin: 0.96, end: 1.06).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _blur = Tween(begin: 18.0, end: 34.0).animate(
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
    return ScaleTransition(
      scale: _scale,
      child: AnimatedBuilder(
        animation: _blur,
        builder: (_, child) {
          return Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFB388FF).withOpacity(0.70),
                  blurRadius: _blur.value,
                  spreadRadius: 3,
                ),
              ],
            ),
            child: child,
          );
        },
        child: IconButton(
          icon: Icon(widget.icon),
          iconSize: widget.iconSize,
          color: Colors.white,
          onPressed: widget.onTap,
        ),
      ),
    );
  }
}