import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../models/challenge_model.dart';
import '../../providers/challenge_provider.dart';
import '../../providers/progress_provider.dart';
import '../../widgets/ocean_widgets.dart';
import 'challenge_detail_screen.dart';

/// Lists all 10 real-world conservation challenges with live submission statuses.
class ChallengesScreen extends StatelessWidget {
  const ChallengesScreen({super.key});

  Color _statusColor(String status) {
    switch (status) {
      case ChallengeStatus.completed:
        return AppColors.successGreen;
      case ChallengeStatus.pendingReview:
        return AppColors.warningAmber;
      case ChallengeStatus.inProgress:
        return AppColors.oceanBlue;
      case ChallengeStatus.rejected:
        return AppColors.errorRed;
      default:
        return AppColors.mutedText;
    }
  }

  @override
  Widget build(BuildContext context) {
    final challengeProv = context.watch<ChallengeProvider>();
    final completedIds =
        context.watch<ProgressProvider>().progress.completedActivities;
    final challenges = challengeProv.challenges;

    return Scaffold(
      appBar: AppBar(title: const Text('Conservation Challenges')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
            children: [
              OceanCard(
                color: AppColors.deepOceanNavy,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'TURN LEARNING INTO ACTION',
                      style: TextStyle(
                        color: AppColors.turquoise,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Take real-world SDG 14 challenges and upload photo evidence.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Evidence submissions are reviewed before final reward points are awarded.',
                      style: TextStyle(
                        color: AppColors.lightMint,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              for (final ch in challenges) ...[
                Builder(
                  builder: (ctx) {
                    final status = challengeProv.statusFor(ch.id, completedIds);
                    final sColor = _statusColor(status);
                    return OceanCard(
                      padding: const EdgeInsets.all(12),
                      onTap:
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (_) => ChallengeDetailScreen(challenge: ch),
                            ),
                          ),
                      child: Row(
                        children: [
                          OceanImage(
                            imageUrl: ch.imageUrl,
                            width: 82,
                            height: 82,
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
                                    status,
                                    style: TextStyle(
                                      color: sColor,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  ch.title,
                                  style:
                                      Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${ch.difficulty} • ${ch.duration} • +${ch.points} pts',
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
