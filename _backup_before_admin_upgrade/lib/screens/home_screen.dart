import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../core/sample_data.dart';
import '../models/ocean_models.dart';
import '../providers/auth_provider.dart';
import '../providers/content_provider.dart';
import '../providers/progress_provider.dart';
import '../widgets/aquarium_canvas.dart';
import '../widgets/ocean_widgets.dart';
import 'lesson_detail_screen.dart';
import 'progress_screen.dart';
import 'quiz_screen.dart';
import 'species_screen.dart';

/// Clean, attractive Home Dashboard with greeting, points, hero banner,
/// Continue Learning, Virtual Aquarium preview, quick actions, and Ocean Fact.
class HomeScreen extends StatelessWidget {
  final ValueChanged<int> onNavigateTab;

  const HomeScreen({super.key, required this.onNavigateTab});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final content = context.watch<ContentProvider>();
    final progress = context.watch<ProgressProvider>();

    final lessons = content.lessons;
    final lastLesson =
        progress.lastLessonId.isNotEmpty
            ? content.findLessonById(progress.lastLessonId)
            : null;
    final continueLesson =
        lastLesson ??
        lessons.firstWhere(
          (l) => !progress.completedLessons.contains(l.id),
          orElse: () => lessons.first,
        );
    final totalLessons = lessons.isEmpty ? 1 : lessons.length;
    final learningPercent = progress.completedLessons.length / totalLessons;
    final nextCreature = progress.nextCreature;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
              children: [
                // Greeting Header
                Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: AppColors.oceanBlue,
                      child: Text(
                        auth.firstName.isNotEmpty
                            ? auth.firstName[0].toUpperCase()
                            : 'O',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hello, ${auth.firstName}!',
                            style: Theme.of(
                              context,
                            ).textTheme.titleLarge?.copyWith(fontSize: 21),
                          ),
                          Text(
                            progress.userLevel,
                            style: const TextStyle(
                              color: AppColors.turquoise,
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Points pill
                    GestureDetector(
                      onTap:
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ProgressScreen(),
                            ),
                          ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.coralOrange.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.stars_rounded,
                              color: AppColors.coralOrange,
                              size: 18,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '${progress.totalPoints} pts',
                              style: const TextStyle(
                                color: AppColors.coralOrange,
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Hero Card with Bundled Ocean Photo
                ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: SizedBox(
                    height: 195,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        const OceanImage(imageUrl: AppAssets.heroOcean),
                        Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xDD032B43), Color(0x550077B6)],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.turquoise.withValues(
                                    alpha: 0.25,
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Text(
                                  AppConstants.sdgLabel,
                                  style: TextStyle(
                                    color: AppColors.lightMint,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Discover the wonders\nbeneath the waves.',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  height: 1.2,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                'Learning progress: ${(learningPercent * 100).round()}%',
                                style: const TextStyle(
                                  color: AppColors.lightMint,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: LinearProgressIndicator(
                                  minHeight: 7,
                                  value: getLevelProgress(progress.totalPoints),
                                  backgroundColor: Colors.white.withValues(
                                    alpha: 0.24,
                                  ),
                                  valueColor: const AlwaysStoppedAnimation(
                                    AppColors.turquoise,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Quick Navigation Tiles
                Row(
                  children: [
                    _QuickTile(
                      icon: Icons.pets_rounded,
                      label: 'Species',
                      color: AppColors.oceanBlue,
                      onTap:
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SpeciesScreen(),
                            ),
                          ),
                    ),
                    const SizedBox(width: 10),
                    _QuickTile(
                      icon: Icons.bolt_rounded,
                      label: 'Quiz',
                      color: AppColors.coralOrange,
                      onTap:
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const QuizScreen(),
                            ),
                          ),
                    ),
                    const SizedBox(width: 10),
                    _QuickTile(
                      icon: Icons.eco_rounded,
                      label: 'Challenges',
                      color: AppColors.turquoise,
                      onTap: () => onNavigateTab(3),
                    ),
                    const SizedBox(width: 10),
                    _QuickTile(
                      icon: Icons.emoji_events_rounded,
                      label: 'Progress',
                      color: AppColors.successGreen,
                      onTap:
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ProgressScreen(),
                            ),
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                // Continue Learning Section
                SectionHeader(
                  title: 'Continue Learning',
                  actionLabel: 'All Lessons',
                  onAction: () => onNavigateTab(1),
                ),
                const SizedBox(height: 8),
                OceanCard(
                  onTap:
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (_) => LessonDetailScreen(lesson: continueLesson),
                        ),
                      ),
                  child: Row(
                    children: [
                      OceanImage(
                        imageUrl: continueLesson.imageUrl,
                        width: 76,
                        height: 76,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              continueLesson.category,
                              style: const TextStyle(
                                color: AppColors.oceanBlue,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              continueLesson.title,
                              style: Theme.of(context).textTheme.titleMedium,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 5),
                            Text(
                              '${progress.completedLessons.length}/${lessons.length} completed • ${continueLesson.duration}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      const CircleAvatar(
                        backgroundColor: AppColors.coralOrange,
                        child: Icon(
                          Icons.play_arrow_rounded,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // Virtual Aquarium Preview
                SectionHeader(
                  title: 'Virtual Aquarium',
                  actionLabel: 'Open',
                  onAction: () => onNavigateTab(2),
                ),
                const SizedBox(height: 8),
                OceanCard(
                  padding: const EdgeInsets.all(12),
                  onTap: () => onNavigateTab(2),
                  child: Column(
                    children: [
                      AnimatedAquariumTank(
                        points: progress.totalPoints,
                        height: 155,
                        interactive: false,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${progress.unlockedCreatures.length} / ${AquariumCreature.all.length} unlocked',
                                  style:
                                      Theme.of(context).textTheme.titleMedium,
                                ),
                                Text(
                                  nextCreature != null
                                      ? 'Next: ${nextCreature.name} at ${nextCreature.requiredPoints} pts'
                                      : 'All marine animals unlocked!',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 16,
                            color: AppColors.oceanBlue,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // Ocean Fact of the Day
                OceanCard(
                  color: AppColors.deepOceanNavy,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.brightAqua.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.lightbulb_rounded,
                          color: AppColors.lightMint,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'OCEAN FACT OF THE DAY',
                              style: TextStyle(
                                color: AppColors.turquoise,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              getDailyOceanFact(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: OceanCard(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
        onTap: onTap,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
