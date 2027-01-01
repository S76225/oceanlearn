import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../models/ocean_models.dart';
import '../providers/progress_provider.dart';
import '../widgets/aquarium_canvas.dart';
import '../widgets/ocean_widgets.dart';

/// Signature Virtual Aquarium screen showing swimming marine animals unlocked
/// directly from the user's total points (0 to 200 points).
class AquariumScreen extends StatelessWidget {
  const AquariumScreen({super.key});

  void _showCreatureInfo(
    BuildContext context,
    AquariumCreature creature,
    bool unlocked,
  ) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder:
          (ctx) => Padding(
            padding: const EdgeInsets.fromLTRB(24, 6, 24, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 106,
                  height: 70,
                  child: CustomPaint(
                    painter: CreaturePainter(
                      creature: creature,
                      silhouette: !unlocked,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  unlocked
                      ? 'UNLOCKED'
                      : 'LOCKED • ${creature.requiredPoints} PTS',
                  style: TextStyle(
                    color: unlocked ? AppColors.turquoise : AppColors.mutedText,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  creature.name,
                  style: Theme.of(ctx).textTheme.headlineSmall,
                ),
                Text(
                  creature.scientificName,
                  style: Theme.of(
                    ctx,
                  ).textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic),
                ),
                const SizedBox(height: 12),
                Text(creature.info, textAlign: TextAlign.center),
              ],
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressProvider>();
    final points = progress.totalPoints;
    final all = AquariumCreature.all;
    final unlocked = progress.unlockedCreatures;
    final next = progress.nextCreature;

    return Scaffold(
      appBar: AppBar(title: const Text('Virtual Aquarium')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
            children: [
              Stack(
                children: [
                  AnimatedAquariumTank(
                    points: points,
                    height: 350,
                    interactive: true,
                    onTapCreature: (c) => _showCreatureInfo(context, c, true),
                  ),
                  Positioned(
                    top: 14,
                    left: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.deepOceanNavy.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Text(
                        '$points pts • ${unlocked.length}/${all.length} unlocked',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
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
                          color: Colors.black.withValues(alpha: 0.36),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Text(
                          'Tap a swimming animal to learn about it',
                          style: TextStyle(color: Colors.white, fontSize: 11.5),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Next Reward Progress
              OceanCard(
                color: AppColors.deepOceanNavy,
                child:
                    next == null
                        ? const Row(
                          children: [
                            Icon(
                              Icons.emoji_events_rounded,
                              color: Color(0xFFFBBF24),
                              size: 36,
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Congratulations! You unlocked all marine animals!',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                ),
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
                                  child: Text(
                                    'Next Reward: ${next.name}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${next.requiredPoints - points} pts left',
                                  style: const TextStyle(
                                    color: AppColors.coralOrange,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: LinearProgressIndicator(
                                minHeight: 8,
                                value: (points / next.requiredPoints).clamp(
                                  0.0,
                                  1.0,
                                ),
                                backgroundColor: Colors.white.withValues(
                                  alpha: 0.2,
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
                title: 'Collection (${unlocked.length}/${all.length})',
              ),
              const SizedBox(height: 8),

              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 200,
                  childAspectRatio: 0.94,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: all.length,
                itemBuilder: (_, i) {
                  final c = all[i];
                  final isUnlocked = points >= c.requiredPoints;
                  return OceanCard(
                    padding: const EdgeInsets.all(12),
                    onTap: () => _showCreatureInfo(context, c, isUnlocked),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 78,
                          height: 52,
                          child: CustomPaint(
                            painter: CreaturePainter(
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
                          style: Theme.of(
                            context,
                          ).textTheme.titleMedium?.copyWith(fontSize: 13),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isUnlocked ? 'Unlocked' : '${c.requiredPoints} pts',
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
