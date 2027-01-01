import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../models/ocean_models.dart';
import '../providers/progress_provider.dart';
import '../widgets/ocean_widgets.dart';

/// Activity details screen with instructions and a simple confirmation dialog
/// before marking the self-reported activity as completed.
class ActivityDetailScreen extends StatefulWidget {
  final ConservationActivity activity;
  const ActivityDetailScreen({super.key, required this.activity});

  @override
  State<ActivityDetailScreen> createState() => _ActivityDetailScreenState();
}

class _ActivityDetailScreenState extends State<ActivityDetailScreen> {
  bool _saving = false;

  Future<void> _confirmComplete() async {
    final yes = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Confirm Completion'),
            content: const Text(
              'Have you completed this conservation activity?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Yes, Complete'),
              ),
            ],
          ),
    );
    if (yes != true || !mounted) return;

    setState(() => _saving = true);
    final awarded = await context.read<ProgressProvider>().completeActivity(
      widget.activity,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    showSnack(
      context,
      awarded
          ? 'Great job! +${widget.activity.points} pts earned.'
          : 'You already completed this activity.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final done = context.watch<ProgressProvider>().completedActivities.contains(
      widget.activity.id,
    );

    return Scaffold(
      appBar: AppBar(title: Text(widget.activity.category)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 740),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              OceanImage(
                imageUrl: widget.activity.imageUrl,
                height: 220,
                width: double.infinity,
                borderRadius: BorderRadius.circular(24),
              ),
              const SizedBox(height: 16),
              Chip(
                label: Text('+${widget.activity.points} pts'),
                backgroundColor: AppColors.coralOrange.withValues(alpha: 0.16),
                side: BorderSide.none,
              ),
              const SizedBox(height: 8),
              Text(
                widget.activity.title,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                widget.activity.description,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 16),
              OceanCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Instructions',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 10),
                    for (int i = 0; i < widget.activity.steps.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 12,
                              backgroundColor: AppColors.turquoise.withValues(
                                alpha: 0.18,
                              ),
                              child: Text(
                                '${i + 1}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.oceanBlue,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(child: Text(widget.activity.steps[i])),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              FilledButton.icon(
                onPressed: (done || _saving) ? null : _confirmComplete,
                icon: Icon(
                  done ? Icons.check_circle_rounded : Icons.task_alt_rounded,
                ),
                label: Text(
                  done
                      ? 'Completed'
                      : 'Mark as Completed  (+${widget.activity.points} pts)',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
