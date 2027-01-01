import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../models/achievement_model.dart';
import '../../providers/learning_provider.dart';
import '../../providers/progress_provider.dart';
import '../../widgets/ocean_widgets.dart';
import '../quiz/quiz_history_screen.dart';
import 'eco_impact_screen.dart';

/// Detailed Progress & Achievements dashboard powered by live Firestore user progress.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final progressProv = context.watch<ProgressProvider>();
    final prog = progressProv.progress;
    final totalLessons = context.watch<LearningProvider>().allLessons.length;
    final lessonPct =
        totalLessons == 0 ? 0.0 : prog.completedLessons.length / totalLessons;
    final unlockedBadges =
        AchievementModel.allBadges
            .where((b) => progressProv.isBadgeUnlocked(b))
            .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Progress'),
        actions: [
          IconButton(
            tooltip: 'Eco Impact Tracker',
            onPressed:
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const EcoImpactScreen()),
                ),
            icon: const Icon(Icons.eco_rounded),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              // Summary Hero
              OceanCard(
                color: AppColors.deepOceanNavy,
                child: Column(
                  children: [
                    Row(
                      children: [
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 82,
                              height: 82,
                              child: CircularProgressIndicator(
                                value: lessonPct,
                                strokeWidth: 8,
                                backgroundColor: Colors.white.withValues(
                                  alpha: 0.16,
                                ),
                                valueColor: const AlwaysStoppedAnimation(
                                  AppColors.turquoise,
                                ),
                              ),
                            ),
                            Text(
                              '${(lessonPct * 100).round()}%',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 18,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 18),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                progressProv.level,
                                style: const TextStyle(
                                  color: AppColors.turquoise,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                '${progressProv.totalPoints} Total Points',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Current Streak: ${prog.currentStreak} days (Best: ${prog.longestStreak})',
                                style: const TextStyle(
                                  color: AppColors.lightMint,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Metrics grid
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                childAspectRatio: 1.55,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                children: [
                  _MetricCard(
                    icon: Icons.menu_book_rounded,
                    color: AppColors.oceanBlue,
                    label: 'Lessons Done',
                    value: '${prog.completedLessons.length} / $totalLessons',
                  ),
                  _MetricCard(
                    icon: Icons.bolt_rounded,
                    color: AppColors.coralOrange,
                    label: 'Quizzes Taken',
                    value: '${prog.totalQuizzes}',
                  ),
                  _MetricCard(
                    icon: Icons.star_rounded,
                    color: AppColors.warningAmber,
                    label: 'Best Quiz Score',
                    value: '${prog.highestScore} / 10',
                  ),
                  _MetricCard(
                    icon: Icons.analytics_rounded,
                    color: AppColors.turquoise,
                    label: 'Average Quiz',
                    value: '${prog.averageQuizScore.toStringAsFixed(1)} / 10',
                  ),
                  _MetricCard(
                    icon: Icons.eco_rounded,
                    color: AppColors.successGreen,
                    label: 'Challenges Done',
                    value: '${prog.completedActivities.length} / 10',
                  ),
                  _MetricCard(
                    icon: Icons.water_rounded,
                    color: AppColors.brightAqua,
                    label: 'Aquarium Unlocked',
                    value: '${progressProv.unlockedCreatures.length} / 9',
                  ),
                ],
              ),
              const SizedBox(height: 14),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed:
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const EcoImpactScreen(),
                            ),
                          ),
                      icon: const Icon(Icons.eco_outlined),
                      label: const Text('Eco Impact'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed:
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const QuizHistoryScreen(),
                            ),
                          ),
                      icon: const Icon(Icons.history_rounded),
                      label: const Text('Quiz History'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),

              SectionHeader(
                title:
                    'Achievements ($unlockedBadges/${AchievementModel.allBadges.length})',
              ),
              const SizedBox(height: 8),

              for (final badge in AchievementModel.allBadges) ...[
                Builder(
                  builder: (_) {
                    final unlocked = progressProv.isBadgeUnlocked(badge);
                    final current = progressProv.badgeProgressValue(badge);
                    final pct = (current / badge.targetValue).clamp(0.0, 1.0);
                    return OceanCard(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: (unlocked
                                      ? badge.color
                                      : AppColors.mutedText)
                                  .withValues(alpha: 0.14),
                            ),
                            child: Icon(
                              unlocked
                                  ? badge.icon
                                  : Icons.lock_outline_rounded,
                              color:
                                  unlocked ? badge.color : AppColors.mutedText,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  badge.title,
                                  style:
                                      Theme.of(context).textTheme.titleMedium,
                                ),
                                Text(
                                  '${badge.description} (${badge.conditionLabel})',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                const SizedBox(height: 6),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: LinearProgressIndicator(
                                    minHeight: 5,
                                    value: pct,
                                    backgroundColor: AppColors.lightMint
                                        .withValues(alpha: 0.45),
                                    valueColor: AlwaysStoppedAnimation(
                                      unlocked
                                          ? AppColors.successGreen
                                          : badge.color,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            unlocked ? 'Done' : '$current/${badge.targetValue}',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                              color:
                                  unlocked
                                      ? AppColors.successGreen
                                      : AppColors.mutedText,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;

  const _MetricCard({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return OceanCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontSize: 19),
          ),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
