import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class ConfettiOverlay extends StatefulWidget {
  final Widget child;
  final bool show;

  const ConfettiOverlay({super.key, required this.child, this.show = false});

  @override
  State<ConfettiOverlay> createState() => _ConfettiOverlayState();
}

class _ConfettiOverlayState extends State<ConfettiOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  final List<_Particle> _particles = [];
  final _rand = Random();

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );
    if (widget.show) _startConfetti();
  }

  @override
  void didUpdateWidget(ConfettiOverlay old) {
    super.didUpdateWidget(old);
    if (widget.show && !old.show) _startConfetti();
  }

  void _startConfetti() {
    _particles.clear();
    for (int i = 0; i < 80; i++) {
      _particles.add(
        _Particle(
          x: _rand.nextDouble(),
          y: -_rand.nextDouble() * 0.3,
          vx: (_rand.nextDouble() - 0.5) * 0.015,
          vy: 0.005 + _rand.nextDouble() * 0.012,
          color: _randomColor(),
          size: 6 + _rand.nextDouble() * 8,
          rotation: _rand.nextDouble() * pi * 2,
          rotationSpeed: (_rand.nextDouble() - 0.5) * 0.1,
        ),
      );
    }
    _ctrl.reset();
    _ctrl.forward();
  }

  Color _randomColor() {
    final colors = [
      AppColors.primaryCyan,
      AppColors.accentPurple,
      AppColors.warning,
      AppColors.success,
      Colors.pink,
      Colors.orange,
    ];
    return colors[_rand.nextInt(colors.length)];
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (widget.show)
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _ctrl,
                builder: (ctx, _) {
                  for (final p in _particles) {
                    p.x += p.vx;
                    p.y += p.vy;
                    p.rotation += p.rotationSpeed;
                  }
                  return CustomPaint(
                    painter: _ConfettiPainter(
                      particles: _particles,
                      progress: _ctrl.value,
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}

class _Particle {
  double x, y, vx, vy, size, rotation, rotationSpeed;
  Color color;
  _Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.color,
    required this.size,
    required this.rotation,
    required this.rotationSpeed,
  });
}

class _ConfettiPainter extends CustomPainter {
  final List<_Particle> particles;
  final double progress;

  _ConfettiPainter({required this.particles, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      if (p.y > 1.2) continue;
      final paint = Paint()
        ..color = p.color.withOpacity((1 - progress * 0.7).clamp(0.0, 1.0));
      canvas.save();
      canvas.translate(p.x * size.width, p.y * size.height);
      canvas.rotate(p.rotation);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: p.size,
            height: p.size * 0.5,
          ),
          const Radius.circular(2),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => true;
}
