import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../models/ocean_models.dart';
import '../providers/challenge_provider.dart';
import '../providers/content_provider.dart';
import '../providers/progress_provider.dart';
import '../widgets/ocean_widgets.dart';
import 'activity_detail_screen.dart';
import 'my_submissions_screen.dart';

/// Displays active conservation challenges with real-time 5-state status badges.
class ActivitiesScreen extends StatelessWidget {
  const ActivitiesScreen({super.key});

  Color _statusColor(String status) {
    switch (status) {
      case SubmissionStatus.inProgress:
        return AppColors.oceanBlue;
      case SubmissionStatus.pending:
        return AppColors.warningAmber;
      case SubmissionStatus.approved:
        return AppColors.successGreen;
      case SubmissionStatus.rejected:
        return AppColors.errorRed;
      default:
        return AppColors.mutedText;
    }
  }

  String _actionLabel(String status) {
    switch (status) {
      case SubmissionStatus.inProgress:
        return 'Submit Evidence';
      case SubmissionStatus.pending:
        return 'View Submission';
      case SubmissionStatus.approved:
        return 'Completed';
      case SubmissionStatus.rejected:
        return 'Resubmit Evidence';
      default:
        return 'Start Challenge';
    }
  }

  @override
  Widget build(BuildContext context) {
    final activities = context.watch<ContentProvider>().activities;
    final completedIds = context.watch<ProgressProvider>().completedActivities;
    final challengeProv = context.watch<ChallengeProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Conservation Challenges'),
        actions: [
          IconButton(
            tooltip: 'My Submissions',
            onPressed:
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const MySubmissionsScreen(),
                  ),
                ),
            icon: const Icon(Icons.fact_check_outlined),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
            children: [
              OceanCard(
                color: AppColors.deepOceanNavy,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'PROTECT OUR OCEAN',
                      style: TextStyle(
                        color: AppColors.turquoise,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.9,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Complete real-world actions and submit photo evidence.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Points are awarded once an administrator approves your evidence.',
                      style: TextStyle(
                        color: AppColors.lightMint,
                        fontSize: 12.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.lightMint,
                          padding: EdgeInsets.zero,
                        ),
                        onPressed:
                            () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const MySubmissionsScreen(),
                              ),
                            ),
                        icon: const Icon(Icons.history_rounded, size: 18),
                        label: const Text('View My Submissions'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              for (final act in activities) ...[
                Builder(
                  builder: (_) {
                    final status = challengeProv.statusFor(
                      act.id,
                      completedIds,
                    );
                    final sColor = _statusColor(status);
                    return OceanCard(
                      padding: const EdgeInsets.all(12),
                      onTap:
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (_) => ActivityDetailScreen(activity: act),
                            ),
                          ),
                      child: Row(
                        children: [
                          OceanImage(
                            imageUrl: act.imageUrl,
                            width: 84,
                            height: 84,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: sColor.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    SubmissionStatus.label(status),
                                    style: TextStyle(
                                      color: sColor,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  act.title,
                                  style:
                                      Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${act.duration} • +${act.points} pts • ${_actionLabel(status)}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: AppColors.mutedText,
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
