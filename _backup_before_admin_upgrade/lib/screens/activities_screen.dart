import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../providers/content_provider.dart';
import '../providers/progress_provider.dart';
import '../widgets/ocean_widgets.dart';
import 'activity_detail_screen.dart';

/// Lists the 7 simple self-reported conservation activities.
class ActivitiesScreen extends StatelessWidget {
  const ActivitiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final activities = context.watch<ContentProvider>().activities;
    final completed = context.watch<ProgressProvider>().completedActivities;

    return Scaffold(
      appBar: AppBar(title: const Text('Conservation Activities')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
            children: [
              const OceanCard(
                color: AppColors.deepOceanNavy,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PROTECT OUR OCEAN',
                      style: TextStyle(
                        color: AppColors.turquoise,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.9,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Complete simple daily actions to earn points.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Activities are self-reported. Each activity awards points once.',
                      style: TextStyle(
                        color: AppColors.lightMint,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              for (final act in activities) ...[
                Builder(
                  builder: (_) {
                    final done = completed.contains(act.id);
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
                            width: 80,
                            height: 80,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  act.category,
                                  style: const TextStyle(
                                    color: AppColors.oceanBlue,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  act.title,
                                  style:
                                      Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  done ? 'Completed' : '+${act.points} pts',
                                  style: TextStyle(
                                    color:
                                        done
                                            ? AppColors.successGreen
                                            : AppColors.coralOrange,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            done
                                ? Icons.check_circle_rounded
                                : Icons.chevron_right_rounded,
                            color:
                                done
                                    ? AppColors.successGreen
                                    : AppColors.mutedText,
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
