import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../models/ocean_models.dart';

/// Displays a bundled asset or network image using built-in Flutter widgets.
class OceanImage extends StatelessWidget {
  final String imageUrl;
  final BoxFit fit;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;

  const OceanImage({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    Widget img;
    if (imageUrl.startsWith('assets/')) {
      img = Image.asset(
        imageUrl,
        fit: fit,
        width: width,
        height: height,
        errorBuilder: (_, __, ___) => _fallback(),
      );
    } else if (imageUrl.startsWith('data:image/')) {
      try {
        final base64String = imageUrl.split(',').last;
        final cleaned =
            base64String
                .replaceAll('\n', '')
                .replaceAll('\r', '')
                .replaceAll(' ', '');
        final bytes = base64Decode(cleaned);
        img = Image.memory(
          bytes,
          fit: fit,
          width: width,
          height: height,
          errorBuilder: (_, __, ___) => _fallback(),
        );
      } catch (_) {
        img = _fallback();
      }
    } else if (imageUrl.isEmpty) {
      img = _fallback();
    } else {
      img = Image.network(
        imageUrl,
        fit: fit,
        width: width,
        height: height,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            width: width,
            height: height,
            decoration: const BoxDecoration(gradient: AppColors.heroGradient),
            child: const Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.lightMint,
                ),
              ),
            ),
          );
        },
        errorBuilder: (_, __, ___) => _fallback(),
      );
    }

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: img);
    }
    return img;
  }

  Widget _fallback() {
    return Container(
      width: width,
      height: height,
      decoration: const BoxDecoration(gradient: AppColors.heroGradient),
      child: const Center(
        child: Icon(Icons.waves_rounded, color: AppColors.lightMint, size: 42),
      ),
    );
  }
}

/// OceanLearn circular wave logo badge.
class OceanLogo extends StatelessWidget {
  final double size;
  final bool darkBg;

  const OceanLogo({super.key, this.size = 84, this.darkBg = true});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient:
            darkBg
                ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.brightAqua, AppColors.turquoise],
                )
                : AppColors.heroGradient,
        boxShadow: [
          BoxShadow(
            color: AppColors.brightAqua.withValues(alpha: 0.35),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.water_drop_rounded,
            size: size * 0.56,
            color: AppColors.pureWhite.withValues(alpha: 0.25),
          ),
          Icon(
            Icons.waves_rounded,
            size: size * 0.52,
            color: AppColors.pureWhite,
          ),
        ],
      ),
    );
  }
}

/// Rounded white (or dark surface) card with soft ocean shadow.
class OceanCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final VoidCallback? onTap;

  const OceanCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = color ?? (isDark ? AppColors.darkSurface : AppColors.pureWhite);
    final border = isDark ? AppColors.darkBorder : AppColors.subtleBorder;

    final box = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: border),
        boxShadow:
            isDark
                ? null
                : [
                  BoxShadow(
                    color: AppColors.deepOceanNavy.withValues(alpha: 0.05),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
      ),
      child: child,
    );

    if (onTap == null) return box;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: box,
      ),
    );
  }
}

/// Section header with optional trailing link.
class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  actionLabel!,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.oceanBlue,
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: AppColors.oceanBlue,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Colour-coded conservation status badge (IUCN label).
class ConservationBadge extends StatelessWidget {
  final String status;
  final bool compact;

  const ConservationBadge({
    super.key,
    required this.status,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppColors.statusColor(status);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 12,
        vertical: compact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(
        status,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: color,
          fontSize: compact ? 10.5 : 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Friendly empty state panel.
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.lightMint.withValues(alpha: 0.45),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 40, color: AppColors.oceanBlue),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

/// Animated wave silhouette used on the Splash Screen.
class WavePainter extends CustomPainter {
  final double phase;
  final Color color;
  final double amplitude;

  WavePainter({required this.phase, required this.color, this.amplitude = 14});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path()..moveTo(0, size.height);
    for (double x = 0; x <= size.width; x += 4) {
      final y =
          size.height * 0.45 +
          math.sin((x / size.width * 2 * math.pi) + phase) * amplitude;
      path.lineTo(x, y);
    }
    path.lineTo(size.width, size.height);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant WavePainter oldDelegate) =>
      oldDelegate.phase != phase;
}

/// Shows a simple celebration dialog when a new aquarium creature unlocks.
Future<void> showUnlockDialog(BuildContext context, AquariumCreature creature) {
  return showDialog<void>(
    context: context,
    builder:
        (ctx) => AlertDialog(
          title: const Text('New Aquarium Reward!'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: creature.primaryColor.withValues(alpha: 0.18),
                ),
                child: Icon(
                  Icons.water_rounded,
                  size: 48,
                  color: creature.primaryColor,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                creature.name,
                style: Theme.of(ctx).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(creature.info, textAlign: TextAlign.center),
            ],
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Awesome!'),
            ),
          ],
        ),
  );
}

/// Helper to show a clean floating SnackBar message.
void showSnack(BuildContext context, String message, {bool isError = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.errorRed : AppColors.deepOceanNavy,
      ),
    );
}
