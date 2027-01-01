import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../models/ocean_models.dart';

/// Animated Virtual Aquarium tank using AnimationController and CustomPainter.
/// Unlocked marine animals visibly swim across the underwater backdrop.
class AnimatedAquariumTank extends StatefulWidget {
  final int points;
  final double height;
  final bool interactive;
  final ValueChanged<AquariumCreature>? onTapCreature;

  const AnimatedAquariumTank({
    super.key,
    required this.points,
    this.height = 350,
    this.interactive = true,
    this.onTapCreature,
  });

  @override
  State<AnimatedAquariumTank> createState() => _AnimatedAquariumTankState();
}

class _AnimatedAquariumTankState extends State<AnimatedAquariumTank>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 18),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final unlocked = AquariumCreature.unlockedFor(widget.points);

    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;

            return AnimatedBuilder(
              animation: _controller,
              builder: (_, __) {
                final t = _controller.value;
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      AppAssets.aquariumBg,
                      fit: BoxFit.cover,
                      errorBuilder:
                          (_, __, ___) => const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: AppColors.aquariumGradient,
                            ),
                          ),
                    ),
                    CustomPaint(
                      painter: _EnvironmentPainter(
                        progress: t,
                        showCoral: unlocked.any((c) => c.type == 'coral'),
                      ),
                    ),
                    for (int i = 0; i < unlocked.length; i++)
                      if (unlocked[i].type != 'coral')
                        _buildCreature(
                          creature: unlocked[i],
                          index: i,
                          progress: t,
                          width: width,
                          height: height,
                        ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildCreature({
    required AquariumCreature creature,
    required int index,
    required double progress,
    required double width,
    required double height,
  }) {
    final size = creature.size * (widget.interactive ? 1.0 : 0.62);
    final cycle = (progress * creature.speed + index * 0.27) % 1.0;
    final goingRight = index.isEven;

    final x =
        goingRight
            ? -size + cycle * (width + size * 2)
            : width - cycle * (width + size * 2);
    final y =
        height * creature.depthRatio +
        math.sin(progress * 2 * math.pi * creature.speed + index) *
            (widget.interactive ? 12 : 6) -
        size / 2;

    final graphic = Transform(
      alignment: Alignment.center,
      transform:
          Matrix4.identity()
            ..scaleByDouble(goingRight ? 1.0 : -1.0, 1.0, 1.0, 1.0),
      child: CustomPaint(
        size: Size(size, size * 0.65),
        painter: CreaturePainter(creature: creature, wavePhase: progress * 12),
      ),
    );

    return Positioned(
      left: x,
      top: y.clamp(8.0, math.max(8.0, height - size)),
      child:
          widget.interactive
              ? GestureDetector(
                onTap: () => widget.onTapCreature?.call(creature),
                child: graphic,
              )
              : graphic,
    );
  }
}

class _EnvironmentPainter extends CustomPainter {
  final double progress;
  final bool showCoral;

  _EnvironmentPainter({required this.progress, required this.showCoral});

  @override
  void paint(Canvas canvas, Size size) {
    // Soft sunbeams
    final rayPaint = Paint()..color = Colors.white.withValues(alpha: 0.06);
    for (int i = 0; i < 4; i++) {
      final shift = math.sin(progress * 2 * math.pi + i) * 16;
      final sx = size.width * (0.15 + i * 0.23) + shift;
      final path =
          Path()
            ..moveTo(sx, 0)
            ..lineTo(sx + 44, 0)
            ..lineTo(sx - 18, size.height)
            ..lineTo(sx - 72, size.height)
            ..close();
      canvas.drawPath(path, rayPaint);
    }

    // Swaying sea plants
    final kelpPaint =
        Paint()
          ..color = const Color(0xFF00A896).withValues(alpha: 0.65)
          ..strokeWidth = 6
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke;

    for (final xRatio in [0.06, 0.11, 0.88, 0.93]) {
      final baseX = size.width * xRatio;
      final sway = math.sin(progress * 4 * math.pi + xRatio * 10) * 10;
      final h = size.height * 0.24;
      final path =
          Path()
            ..moveTo(baseX, size.height)
            ..quadraticBezierTo(
              baseX + sway,
              size.height - h * 0.5,
              baseX - sway * 0.6,
              size.height - h,
            );
      canvas.drawPath(path, kelpPaint);
    }

    // Coral decoration unlocked at 50 points
    if (showCoral) {
      _drawCoral(
        canvas,
        Offset(size.width * 0.22, size.height * 0.96),
        const Color(0xFFFF6B81),
      );
      _drawCoral(
        canvas,
        Offset(size.width * 0.74, size.height * 0.96),
        const Color(0xFF00C2A8),
      );
    }

    // Floating air bubbles
    final fill = Paint()..color = Colors.white.withValues(alpha: 0.22);
    final stroke =
        Paint()
          ..color = Colors.white.withValues(alpha: 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1;
    for (int i = 0; i < 10; i++) {
      final xRatio = (i * 0.095 + 0.05) % 1.0;
      final yCycle = ((i * 0.21) - progress * (1.2 + (i % 3) * 0.3)) % 1.0;
      final x = size.width * xRatio + math.sin(progress * 6 * math.pi + i) * 6;
      final y = yCycle * size.height;
      final r = 2.5 + (i % 4) * 1.3;
      canvas.drawCircle(Offset(x, y), r, fill);
      canvas.drawCircle(Offset(x, y), r, stroke);
    }
  }

  void _drawCoral(Canvas canvas, Offset base, Color color) {
    final p =
        Paint()
          ..color = color
          ..strokeWidth = 7
          ..strokeCap = StrokeCap.round;
    canvas.drawLine(base, base + const Offset(-18, -32), p);
    canvas.drawLine(base, base + const Offset(0, -42), p);
    canvas.drawLine(base, base + const Offset(18, -28), p);
  }

  @override
  bool shouldRepaint(covariant _EnvironmentPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.showCoral != showCoral;
}

/// Draws each marine animal vector (or a dark silhouette when locked).
class CreaturePainter extends CustomPainter {
  final AquariumCreature creature;
  final double wavePhase;
  final bool silhouette;

  CreaturePainter({
    required this.creature,
    this.wavePhase = 0,
    this.silhouette = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final primary =
        silhouette ? const Color(0xFF334E68) : creature.primaryColor;
    final accent = silhouette ? const Color(0xFF486581) : creature.accentColor;
    final wag = math.sin(wavePhase) * (h * 0.08);
    final fill = Paint()..color = primary;
    final accentPaint = Paint()..color = accent;

    if (creature.type == 'coral') {
      final p =
          Paint()
            ..color = primary
            ..strokeWidth = w * 0.1
            ..strokeCap = StrokeCap.round;
      canvas.drawLine(Offset(w * 0.5, h), Offset(w * 0.28, h * 0.28), p);
      canvas.drawLine(Offset(w * 0.5, h), Offset(w * 0.5, h * 0.12), p);
      canvas.drawLine(Offset(w * 0.5, h), Offset(w * 0.74, h * 0.32), p);
      return;
    }

    if (creature.type == 'turtle') {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.62, h * 0.2 + wag * 0.4),
          width: w * 0.24,
          height: h * 0.22,
        ),
        accentPaint,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.58, h * 0.8 - wag * 0.4),
          width: w * 0.26,
          height: h * 0.22,
        ),
        accentPaint,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.86, h * 0.5),
          width: w * 0.2,
          height: h * 0.26,
        ),
        accentPaint,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.46, h * 0.5),
          width: w * 0.62,
          height: h * 0.56,
        ),
        fill,
      );
      return;
    }

    // Fish, Clownfish, Dolphin, Shark, Whale Shark
    final tail =
        Path()
          ..moveTo(w * 0.22, h * 0.5)
          ..lineTo(w * 0.02, h * 0.18 + wag)
          ..lineTo(w * 0.08, h * 0.5)
          ..lineTo(w * 0.02, h * 0.82 + wag)
          ..close();
    canvas.drawPath(tail, fill);

    final dorsal =
        Path()
          ..moveTo(w * 0.42, h * 0.26)
          ..lineTo(w * 0.56, h * 0.04)
          ..lineTo(w * 0.68, h * 0.3)
          ..close();
    canvas.drawPath(dorsal, fill);

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.54, h * 0.5),
        width: w * 0.72,
        height:
            creature.type == 'shark' || creature.type == 'whale_shark'
                ? h * 0.46
                : h * 0.56,
      ),
      fill,
    );

    if (!silhouette) {
      if (creature.type == 'clownfish') {
        final stripe = Paint()..color = Colors.white;
        canvas.drawRect(
          Rect.fromLTWH(w * 0.42, h * 0.24, w * 0.07, h * 0.52),
          stripe,
        );
        canvas.drawRect(
          Rect.fromLTWH(w * 0.60, h * 0.25, w * 0.07, h * 0.50),
          stripe,
        );
      } else if (creature.type == 'whale_shark') {
        final spot = Paint()..color = accent.withValues(alpha: 0.8);
        for (final pt in [
          Offset(w * 0.36, h * 0.42),
          Offset(w * 0.46, h * 0.38),
          Offset(w * 0.56, h * 0.44),
          Offset(w * 0.66, h * 0.50),
        ]) {
          canvas.drawCircle(pt, w * 0.022, spot);
        }
      } else if (creature.type == 'dolphin') {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(w * 0.54, h * 0.60),
            width: w * 0.56,
            height: h * 0.2,
          ),
          accentPaint,
        );
      } else if (creature.type == 'shark') {
        canvas.drawCircle(
          Offset(w * 0.56, h * 0.09),
          w * 0.032,
          Paint()..color = Colors.black,
        );
      }

      canvas.drawCircle(
        Offset(w * 0.77, h * 0.44),
        math.max(2.2, w * 0.032),
        Paint()..color = Colors.white,
      );
      canvas.drawCircle(
        Offset(w * 0.78, h * 0.44),
        math.max(1.2, w * 0.017),
        Paint()..color = AppColors.deepOceanNavy,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CreaturePainter oldDelegate) =>
      oldDelegate.wavePhase != wavePhase ||
      oldDelegate.silhouette != silhouette ||
      oldDelegate.creature.id != creature.id;
}
