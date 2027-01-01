import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/ocean_utils.dart';
import '../../providers/progress_provider.dart';
import '../../widgets/ocean_widgets.dart';

/// Displays the user's saved quiz attempts from Cloud Firestore.
class QuizHistoryScreen extends StatelessWidget {
  const QuizHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final history = context.watch<ProgressProvider>().quizHistory;

    return Scaffold(
      appBar: AppBar(title: const Text('Quiz History')),
      body:
          history.isEmpty
              ? const EmptyStateWidget(
                icon: Icons.quiz_outlined,
                title: 'No quiz attempts yet',
                subtitle:
                    'Complete a quiz to track your scores and improvements over time.',
              )
              : Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(18),
                    itemCount: history.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) {
                      final r = history[i];
                      final pct = r.percentage.round();
                      return OceanCard(
                        padding: const EdgeInsets.all(15),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 24,
                              backgroundColor: (pct >= 70
                                      ? AppColors.successGreen
                                      : AppColors.coralOrange)
                                  .withValues(alpha: 0.16),
                              child: Text(
                                '$pct%',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color:
                                      pct >= 70
                                          ? AppColors.successGreen
                                          : AppColors.coralOrange,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    r.category,
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                  Text(
                                    '${r.difficulty} • ${r.score}/${r.totalQuestions} correct • ${OceanDateUtils.formatDateTime(r.completedAt)}',
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            if (r.pointsEarned > 0)
                              Text(
                                '+${r.pointsEarned} pts',
                                style: const TextStyle(
                                  color: AppColors.turquoise,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
    );
  }
}
