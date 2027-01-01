import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../models/aquarium_model.dart';

/// Interactive animated underwater aquarium canvas used in both the full
/// Virtual Aquarium tab and the mini Home Dashboard preview.
class AnimatedAquariumTank extends StatefulWidget {
  final int points;
  final double height;
  final bool interactive;
  final ValueChanged<AquariumCreature>? onTapCreature;

  const AnimatedAquariumTank({
    super.key,
    required this.points,
    this.height = 360,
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
                    // Bundled underwater seabed & sunbeam backdrop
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
                    // Subtle animated sunlight shimmer + sea plants + rising bubbles
                    CustomPaint(
                      painter: _AquariumEnvironmentPainter(
                        progress: t,
                        showCoralDecoration: unlocked.any(
                          (c) => c.type == 'coral',
                        ),
                      ),
                    ),

                    // Animated swimming creatures (tap any unlocked creature for info)
                    for (int i = 0; i < unlocked.length; i++)
                      if (unlocked[i].type != 'coral')
                        _buildSwimmingCreature(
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

  Widget _buildSwimmingCreature({
    required AquariumCreature creature,
    required int index,
    required double progress,
    required double width,
    required double height,
  }) {
    final scaleFactor = widget.interactive ? 1.0 : 0.62;
    final drawSize = creature.size * scaleFactor;
    final cycle = (progress * creature.speed + index * 0.27) % 1.0;
    final goingRight = index.isEven;

    double x;
    double y;

    if (creature.type == 'badge') {
      x = width * 0.80 - drawSize / 2;
      y = height * 0.14 + math.sin(progress * 4 * math.pi) * 6;
    } else {
      final rawX =
          goingRight
              ? -drawSize + cycle * (width + drawSize * 2)
              : width - cycle * (width + drawSize * 2);
      x = rawX;
      y =
          height * creature.depthRatio +
          math.sin(progress * 2 * math.pi * (creature.speed * 1.4) + index) *
              (widget.interactive ? 12 : 6) -
          drawSize / 2;
    }

    final widgetGraphic = Transform(
      alignment: Alignment.center,
      transform:
          Matrix4.identity()..scaleByDouble(
            goingRight || creature.type == 'badge' ? 1.0 : -1.0,
            1.0,
            1.0,
            1.0,
          ),
      child: CustomPaint(
        size: Size(drawSize, drawSize * 0.65),
        painter: CreatureVectorPainter(
          creature: creature,
          wavePhase: progress * 12,
        ),
      ),
    );

    return Positioned(
      left: x,
      top: y.clamp(8.0, math.max(8.0, height - drawSize)),
      child:
          widget.interactive
              ? GestureDetector(
                onTap: () => widget.onTapCreature?.call(creature),
                child: widgetGraphic,
              )
              : widgetGraphic,
    );
  }
}

/// Paints drifting sunbeams, swaying sea plants, optional coral reef cluster, and bubbles.
class _AquariumEnvironmentPainter extends CustomPainter {
  final double progress;
  final bool showCoralDecoration;

  _AquariumEnvironmentPainter({
    required this.progress,
    required this.showCoralDecoration,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Subtle diagonal sunlight rays
    final rayPaint = Paint()..color = Colors.white.withValues(alpha: 0.06);
    for (int i = 0; i < 4; i++) {
      final shift = math.sin(progress * 2 * math.pi + i) * 18;
      final startX = size.width * (0.15 + i * 0.23) + shift;
      final path =
          Path()
            ..moveTo(startX, 0)
            ..lineTo(startX + 46, 0)
            ..lineTo(startX - 18, size.height)
            ..lineTo(startX - 78, size.height)
            ..close();
      canvas.drawPath(path, rayPaint);
    }

    // 2. Swaying kelp / sea plants
    final kelpPaint =
        Paint()
          ..color = const Color(0xFF00A896).withValues(alpha: 0.65)
          ..strokeWidth = 6
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke;

    for (final xRatio in [0.06, 0.11, 0.88, 0.93]) {
      final baseX = size.width * xRatio;
      final sway = math.sin(progress * 4 * math.pi + xRatio * 10) * 10;
      final h = size.height * (xRatio < 0.2 ? 0.26 : 0.22);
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

    // 3. Unlocked Coral Reef Decoration (50 pts)
    if (showCoralDecoration) {
      _drawCoralCluster(
        canvas,
        Offset(size.width * 0.22, size.height * 0.95),
        const Color(0xFFFF6B81),
        1.0,
      );
      _drawCoralCluster(
        canvas,
        Offset(size.width * 0.74, size.height * 0.96),
        const Color(0xFF00C2A8),
        0.9,
      );
      _drawCoralCluster(
        canvas,
        Offset(size.width * 0.48, size.height * 0.97),
        const Color(0xFFFF9F68),
        0.75,
      );
    }

    // 4. Floating air bubbles
    final bubbleFill = Paint()..color = Colors.white.withValues(alpha: 0.22);
    final bubbleStroke =
        Paint()
          ..color = Colors.white.withValues(alpha: 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1;

    for (int i = 0; i < 12; i++) {
      final xRatio = (i * 0.087 + 0.05) % 1.0;
      final yCycle = ((i * 0.19) - progress * (1.2 + (i % 3) * 0.35)) % 1.0;
      final x = size.width * xRatio + math.sin(progress * 6 * math.pi + i) * 7;
      final y = yCycle * size.height;
      final r = 2.5 + (i % 4) * 1.4;
      canvas.drawCircle(Offset(x, y), r, bubbleFill);
      canvas.drawCircle(Offset(x, y), r, bubbleStroke);
    }
  }

  void _drawCoralCluster(
    Canvas canvas,
    Offset base,
    Color color,
    double scale,
  ) {
    final paint =
        Paint()
          ..color = color
          ..strokeWidth = 7 * scale
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke;

    canvas.drawLine(base, base + Offset(-18 * scale, -32 * scale), paint);
    canvas.drawLine(base, base + Offset(0, -42 * scale), paint);
    canvas.drawLine(base, base + Offset(18 * scale, -28 * scale), paint);
    canvas.drawLine(
      base + Offset(-9 * scale, -18 * scale),
      base + Offset(-22 * scale, -20 * scale),
      paint,
    );
    canvas.drawLine(
      base + Offset(10 * scale, -15 * scale),
      base + Offset(22 * scale, -18 * scale),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _AquariumEnvironmentPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.showCoralDecoration != showCoralDecoration;
}

/// Vector silhouette renderer for every creature in the Virtual Aquarium.
/// Also used in greyed-out silhouette mode for locked collection previews.
class CreatureVectorPainter extends CustomPainter {
  final AquariumCreature creature;
  final double wavePhase;
  final bool silhouette;

  CreatureVectorPainter({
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
    final tailWag = math.sin(wavePhase) * (h * 0.08);
    final fill = Paint()..color = primary;
    final accentPaint = Paint()..color = accent;

    if (creature.type == 'badge') {
      final center = Offset(w / 2, h / 2);
      final r = math.min(w, h) * 0.44;
      canvas.drawCircle(
        center,
        r + 4,
        Paint()..color = primary.withValues(alpha: 0.35),
      );
      canvas.drawCircle(center, r, fill);
      canvas.drawCircle(center, r * 0.72, accentPaint);
      canvas.drawCircle(center, r * 0.42, fill);
      return;
    }

    if (creature.type == 'coral') {
      final paint =
          Paint()
            ..color = primary
            ..strokeWidth = w * 0.1
            ..strokeCap = StrokeCap.round;
      canvas.drawLine(Offset(w * 0.5, h), Offset(w * 0.28, h * 0.28), paint);
      canvas.drawLine(Offset(w * 0.5, h), Offset(w * 0.5, h * 0.12), paint);
      canvas.drawLine(Offset(w * 0.5, h), Offset(w * 0.74, h * 0.32), paint);
      return;
    }

    if (creature.type == 'turtle') {
      // Flippers
      final finPaint = Paint()..color = accent;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.62, h * 0.2 + tailWag * 0.4),
          width: w * 0.24,
          height: h * 0.22,
        ),
        finPaint,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.58, h * 0.8 - tailWag * 0.4),
          width: w * 0.26,
          height: h * 0.22,
        ),
        finPaint,
      );
      // Head
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.86, h * 0.5),
          width: w * 0.2,
          height: h * 0.26,
        ),
        finPaint,
      );
      // Shell
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.46, h * 0.5),
          width: w * 0.62,
          height: h * 0.56,
        ),
        fill,
      );
      if (!silhouette) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(w * 0.46, h * 0.5),
            width: w * 0.42,
            height: h * 0.34,
          ),
          Paint()
            ..color = accent.withValues(alpha: 0.45)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
      }
      return;
    }

    if (creature.type == 'manta') {
      final path =
          Path()
            ..moveTo(w * 0.92, h * 0.5)
            ..quadraticBezierTo(
              w * 0.56,
              h * 0.02 + tailWag * 0.5,
              w * 0.34,
              h * 0.44,
            )
            ..lineTo(w * 0.02, h * 0.5 + tailWag * 0.8)
            ..lineTo(w * 0.34, h * 0.56)
            ..quadraticBezierTo(
              w * 0.56,
              h * 0.98 - tailWag * 0.5,
              w * 0.92,
              h * 0.5,
            )
            ..close();
      canvas.drawPath(path, fill);
      if (!silhouette) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(w * 0.62, h * 0.5),
            width: w * 0.26,
            height: h * 0.2,
          ),
          accentPaint..color = accent.withValues(alpha: 0.65),
        );
      }
      return;
    }

    // Default streamlined fish / clownfish / dolphin / shark / whale shark
    final tail =
        Path()
          ..moveTo(w * 0.22, h * 0.5)
          ..lineTo(w * 0.02, h * 0.18 + tailWag)
          ..lineTo(w * 0.08, h * 0.5)
          ..lineTo(w * 0.02, h * 0.82 + tailWag)
          ..close();
    canvas.drawPath(tail, fill);

    // Dorsal fin
    final dorsal =
        Path()
          ..moveTo(w * 0.42, h * 0.26)
          ..lineTo(w * 0.56, h * 0.04)
          ..lineTo(w * 0.68, h * 0.3)
          ..close();
    canvas.drawPath(dorsal, fill);

    // Body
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
        for (final p in [
          Offset(w * 0.35, h * 0.42),
          Offset(w * 0.45, h * 0.38),
          Offset(w * 0.48, h * 0.54),
          Offset(w * 0.58, h * 0.44),
          Offset(w * 0.64, h * 0.55),
          Offset(w * 0.70, h * 0.42),
        ]) {
          canvas.drawCircle(p, w * 0.022, spot);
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

      // Eye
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
  bool shouldRepaint(covariant CreatureVectorPainter oldDelegate) =>
      oldDelegate.wavePhase != wavePhase ||
      oldDelegate.silhouette != silhouette ||
      oldDelegate.creature.id != creature.id;
}
