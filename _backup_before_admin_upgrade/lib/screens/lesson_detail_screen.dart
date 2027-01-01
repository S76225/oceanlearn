import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../models/ocean_models.dart';
import '../providers/progress_provider.dart';
import '../widgets/ocean_widgets.dart';

/// Displays full educational content for a single lesson with a
/// Mark as Completed button that awards points once.
class LessonDetailScreen extends StatefulWidget {
  final Lesson lesson;
  const LessonDetailScreen({super.key, required this.lesson});

  @override
  State<LessonDetailScreen> createState() => _LessonDetailScreenState();
}

class _LessonDetailScreenState extends State<LessonDetailScreen> {
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ProgressProvider>().setLastLesson(widget.lesson.id);
      }
    });
  }

  Future<void> _markCompleted() async {
    if (_saving) return;
    setState(() => _saving = true);
    final awarded = await context.read<ProgressProvider>().completeLesson(
      widget.lesson,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    showSnack(
      context,
      awarded
          ? 'Lesson completed! +${widget.lesson.points} pts earned.'
          : 'You already completed this lesson.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final completed = context
        .watch<ProgressProvider>()
        .completedLessons
        .contains(widget.lesson.id);

    return Scaffold(
      appBar: AppBar(title: Text(widget.lesson.category)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 740),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              OceanImage(
                imageUrl: widget.lesson.imageUrl,
                height: 220,
                width: double.infinity,
                borderRadius: BorderRadius.circular(24),
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 8,
                children: [
                  Chip(
                    label: Text(widget.lesson.duration),
                    backgroundColor: AppColors.lightMint,
                    side: BorderSide.none,
                  ),
                  Chip(
                    label: Text('+${widget.lesson.points} pts'),
                    backgroundColor: AppColors.coralOrange.withValues(
                      alpha: 0.16,
                    ),
                    side: BorderSide.none,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                widget.lesson.title,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                widget.lesson.description,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 16),
              OceanCard(
                child: Text(
                  widget.lesson.content,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(height: 1.65),
                ),
              ),
              const SizedBox(height: 22),
              FilledButton.icon(
                onPressed: (completed || _saving) ? null : _markCompleted,
                icon: Icon(
                  completed
                      ? Icons.check_circle_rounded
                      : Icons.task_alt_rounded,
                ),
                label: Text(
                  completed
                      ? 'Completed'
                      : 'Mark as Completed  (+${widget.lesson.points} pts)',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
