import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../models/ocean_models.dart';
import '../providers/content_provider.dart';
import '../providers/progress_provider.dart';
import '../widgets/ocean_widgets.dart';

/// My Progress Screen showing points, level, completed lessons & activities,
/// highest quiz score, simple achievements, and deletable quiz history records.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  Future<void> _confirmDeleteQuiz(BuildContext context, String id) async {
    final yes = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Delete Quiz Record?'),
            content: const Text('Remove this attempt from your quiz history?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.errorRed,
                ),
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Delete'),
              ),
            ],
          ),
    );
    if (yes == true && context.mounted) {
      await context.read<ProgressProvider>().deleteQuizResult(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressProvider>();
    final content = context.watch<ContentProvider>();
    final totalLessons = content.lessons.length;
    final totalActivities = content.activities.length;
    final overallTotal = totalLessons + totalActivities;
    final overallDone =
        progress.completedLessons.length + progress.completedActivities.length;
    final pct = overallTotal == 0 ? 0.0 : overallDone / overallTotal;

    return Scaffold(
      appBar: AppBar(title: const Text('My Progress')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              OceanCard(
                color: AppColors.deepOceanNavy,
                child: Row(
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 82,
                          height: 82,
                          child: CircularProgressIndicator(
                            value: pct,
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
                          '${(pct * 100).round()}%',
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
                            progress.userLevel,
                            style: const TextStyle(
                              color: AppColors.turquoise,
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            '${progress.totalPoints} Points',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'Best Quiz: ${progress.highestScore} / 10 (${progress.totalQuizzes} attempts)',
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
              ),
              const SizedBox(height: 16),

              OceanCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Lessons: ${progress.completedLessons.length} / $totalLessons',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(
                      value:
                          totalLessons == 0
                              ? 0
                              : progress.completedLessons.length / totalLessons,
                      color: AppColors.oceanBlue,
                      backgroundColor: AppColors.lightMint,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Activities: ${progress.completedActivities.length} / $totalActivities',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(
                      value:
                          totalActivities == 0
                              ? 0
                              : progress.completedActivities.length /
                                  totalActivities,
                      color: AppColors.turquoise,
                      backgroundColor: AppColors.lightMint,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Aquarium Animals Unlocked: ${progress.unlockedCreatures.length} / ${AquariumCreature.all.length}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              const SectionHeader(title: 'Achievements'),
              const SizedBox(height: 8),
              for (final badge in Achievement.all) ...[
                Builder(
                  builder: (_) {
                    final unlocked =
                        progress.totalPoints >= badge.requiredPoints;
                    return OceanCard(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(11),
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
                                  badge.description,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          Text(
                            unlocked
                                ? 'Unlocked'
                                : '${badge.requiredPoints} pts',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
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

              if (progress.quizHistory.isNotEmpty) ...[
                const SizedBox(height: 12),
                const SectionHeader(title: 'Recent Quiz History'),
                const SizedBox(height: 8),
                for (final r in progress.quizHistory) ...[
                  OceanCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: AppColors.oceanBlue.withValues(
                            alpha: 0.12,
                          ),
                          child: Text(
                            '${r.percentage}%',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: AppColors.oceanBlue,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            '${r.score}/${r.totalQuestions} correct  •  +${r.pointsEarned} pts',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Delete record',
                          onPressed: () => _confirmDeleteQuiz(context, r.id),
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: AppColors.errorRed,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
