import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../models/ocean_models.dart';
import '../providers/challenge_provider.dart';
import '../widgets/ocean_widgets.dart';

/// Displays all of the logged-in user's challenge submissions in real time.
class MySubmissionsScreen extends StatelessWidget {
  const MySubmissionsScreen({super.key});

  Color _color(String status) {
    switch (status) {
      case SubmissionStatus.approved:
        return AppColors.successGreen;
      case SubmissionStatus.pending:
        return AppColors.warningAmber;
      case SubmissionStatus.rejected:
        return AppColors.errorRed;
      default:
        return AppColors.oceanBlue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final subs = context.watch<ChallengeProvider>().submissions;

    return Scaffold(
      appBar: AppBar(title: const Text('My Submissions')),
      body:
          subs.isEmpty
              ? const EmptyState(
                icon: Icons.fact_check_outlined,
                title: 'No submissions yet',
                subtitle:
                    'Start a conservation challenge and submit photo evidence to track it here.',
              )
              : Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 740),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(18),
                    itemCount: subs.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, i) {
                      final s = subs[i];
                      final c = _color(s.status);
                      return OceanCard(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    s.challengeTitle,
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                ),
                                Chip(
                                  label: Text(
                                    SubmissionStatus.label(s.status),
                                    style: TextStyle(
                                      color: c,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  backgroundColor: c.withValues(alpha: 0.14),
                                  side: BorderSide.none,
                                ),
                              ],
                            ),
                            Text(
                              'Reward: +${s.rewardPoints} pts • Submitted ${s.submittedAt.day}/${s.submittedAt.month}/${s.submittedAt.year}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            if (s.description.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text('Note: ${s.description}'),
                            ],
                            if (s.status == SubmissionStatus.rejected &&
                                s.rejectionReason.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                'Admin Feedback: ${s.rejectionReason}',
                                style: const TextStyle(
                                  color: AppColors.errorRed,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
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
