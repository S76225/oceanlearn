import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../models/aquarium_model.dart';
import '../../providers/progress_provider.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/ocean_widgets.dart';
import 'aquarium_canvas.dart';

/// Signature Virtual Aquarium screen visualizing learning achievements as
/// animated marine creatures with educational tap-to-inspect cards and silhouettes.
class AquariumScreen extends StatelessWidget {
  const AquariumScreen({super.key});

  void _showCreatureInfo(
    BuildContext context,
    AquariumCreature c,
    bool unlocked,
  ) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder:
          (ctx) => Padding(
            padding: const EdgeInsets.fromLTRB(24, 6, 24, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 110,
                  height: 76,
                  child: CustomPaint(
                    painter: CreatureVectorPainter(
                      creature: c,
                      silhouette: !unlocked,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: (unlocked
                            ? AppColors.turquoise
                            : AppColors.mutedText)
                        .withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    unlocked ? 'UNLOCKED' : 'LOCKED • ${c.requiredPoints} PTS',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color:
                          unlocked ? AppColors.turquoise : AppColors.mutedText,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(c.name, style: Theme.of(ctx).textTheme.headlineSmall),
                Text(
                  c.scientificName,
                  style: Theme.of(
                    ctx,
                  ).textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic),
                ),
                const SizedBox(height: 14),
                OceanCard(
                  color: AppColors.lightMint.withValues(alpha: 0.35),
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Discovery Fact',
                        style: TextStyle(
                          color: AppColors.oceanBlue,
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(c.funFact),
                      const SizedBox(height: 10),
                      const Text(
                        'Conservation Note',
                        style: TextStyle(
                          color: AppColors.successGreen,
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(c.conservationNote),
                    ],
                  ),
                ),
              ],
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressProvider>();
    final themeProv = context.watch<ThemeProvider>();
    final points = progress.totalPoints;
    final catalog = AquariumCreature.catalog;
    final unlocked = progress.unlockedCreatures;
    final next = progress.nextCreature;
    final pct = (unlocked.length / catalog.length * 100).round();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Virtual Aquarium'),
        actions: [
          IconButton(
            tooltip:
                themeProv.aquariumSoundEnabled
                    ? 'Mute sound cues'
                    : 'Enable sound cues',
            onPressed: themeProv.toggleAquariumSound,
            icon: Icon(
              themeProv.aquariumSoundEnabled
                  ? Icons.volume_up_rounded
                  : Icons.volume_off_rounded,
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
            children: [
              // Animated interactive tank
              Stack(
                children: [
                  AnimatedAquariumTank(
                    points: points,
                    height: 360,
                    interactive: true,
                    onTapCreature: (c) => _showCreatureInfo(context, c, true),
                  ),
                  Positioned(
                    top: 14,
                    left: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.deepOceanNavy.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.stars_rounded,
                            color: AppColors.coralOrange,
                            size: 16,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '$points pts • $pct% complete',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 12,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.38),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Text(
                          'Tap any swimming animal to learn about it',
                          style: TextStyle(color: Colors.white, fontSize: 11.5),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Next Reward Progress Card
              OceanCard(
                color: AppColors.deepOceanNavy,
                child:
                    next == null
                        ? const Row(
                          children: [
                            Icon(
                              Icons.emoji_events_rounded,
                              color: Color(0xFFFBBF24),
                              size: 40,
                            ),
                            SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Aquarium Masterpiece Complete!',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 16,
                                    ),
                                  ),
                                  Text(
                                    'You unlocked every creature and earned the Golden Ocean Guardian Badge.',
                                    style: TextStyle(
                                      color: AppColors.lightMint,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        )
                        : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'NEXT REWARD',
                                        style: TextStyle(
                                          color: AppColors.turquoise,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 1.0,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        next.name,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 18,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  '${next.requiredPoints - points} pts to go',
                                  style: const TextStyle(
                                    color: AppColors.coralOrange,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: LinearProgressIndicator(
                                minHeight: 8,
                                value: (points / next.requiredPoints).clamp(
                                  0.0,
                                  1.0,
                                ),
                                backgroundColor: Colors.white.withValues(
                                  alpha: 0.16,
                                ),
                                valueColor: const AlwaysStoppedAnimation(
                                  AppColors.turquoise,
                                ),
                              ),
                            ),
                          ],
                        ),
              ),
              const SizedBox(height: 20),

              SectionHeader(
                title: 'Collection (${unlocked.length}/${catalog.length})',
              ),
              const SizedBox(height: 8),

              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 200,
                  childAspectRatio: 0.92,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: catalog.length,
                itemBuilder: (_, i) {
                  final c = catalog[i];
                  final isUnlocked = points >= c.requiredPoints;
                  return OceanCard(
                    padding: const EdgeInsets.all(12),
                    onTap: () => _showCreatureInfo(context, c, isUnlocked),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 78,
                          height: 54,
                          child: CustomPaint(
                            painter: CreatureVectorPainter(
                              creature: c,
                              silhouette: !isUnlocked,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          c.name,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(
                            context,
                          ).textTheme.titleMedium?.copyWith(fontSize: 13),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              isUnlocked
                                  ? Icons.check_circle_rounded
                                  : Icons.lock_outline_rounded,
                              size: 14,
                              color:
                                  isUnlocked
                                      ? AppColors.successGreen
                                      : AppColors.mutedText,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              isUnlocked
                                  ? 'Unlocked'
                                  : '${c.requiredPoints} pts',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color:
                                    isUnlocked
                                        ? AppColors.successGreen
                                        : AppColors.mutedText,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
