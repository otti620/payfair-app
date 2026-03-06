import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class WavyBackground extends StatefulWidget {
  final Widget child;
  final List<Color>? colors;
  final bool animate;

  const WavyBackground({
    super.key,
    required this.child,
    this.colors,
    this.animate = true,
  });

  @override
  State<WavyBackground> createState() => _WavyBackgroundState();
}

class _WavyBackgroundState extends State<WavyBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors =
        widget.colors ??
        [
          AppColors.background,
          const Color(0xFF0D1929),
          const Color(0xFF120A2E),
        ];
    return Stack(
      children: [
        AnimatedBuilder(
          animation: _controller,
          builder: (ctx, _) {
            return CustomPaint(
              painter: _WavePainter(
                animation: _controller.value,
                colors: colors,
              ),
              child: const SizedBox.expand(),
            );
          },
        ),
        widget.child,
      ],
    );
  }
}

class _WavePainter extends CustomPainter {
  final double animation;
  final List<Color> colors;

  _WavePainter({required this.animation, required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    // Background fill
    final bgPaint = Paint()..color = AppColors.background;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    _drawWave(
      canvas,
      size,
      animation,
      0.55,
      0.08,
      AppColors.primaryCyan.withOpacity(0.07),
    );
    _drawWave(
      canvas,
      size,
      animation + 0.3,
      0.65,
      0.06,
      AppColors.accentPurple.withOpacity(0.08),
    );
    _drawWave(
      canvas,
      size,
      animation + 0.6,
      0.75,
      0.05,
      AppColors.primaryDark.withOpacity(0.07),
    );
    _drawWave(
      canvas,
      size,
      animation + 0.15,
      0.4,
      0.09,
      AppColors.accentPurple.withOpacity(0.05),
    );
  }

  void _drawWave(
    Canvas canvas,
    Size size,
    double anim,
    double yFraction,
    double amplitude,
    Color color,
  ) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    final yCenter = size.height * yFraction;
    final waveAmplitude = size.height * amplitude;

    path.moveTo(0, yCenter);
    for (double x = 0; x <= size.width; x++) {
      final y =
          yCenter +
          waveAmplitude * sin((x / size.width * 2 * pi) + (anim * 2 * pi));
      path.lineTo(x, y);
    }
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_WavePainter old) => old.animation != animation;
}
