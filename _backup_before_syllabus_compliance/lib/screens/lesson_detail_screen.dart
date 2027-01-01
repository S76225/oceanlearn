import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../models/ocean_models.dart';
import '../providers/progress_provider.dart';
import '../widgets/ocean_widgets.dart';

/// Rich Lesson Details reader supporting long multi-section content,
/// inline images, interesting facts, key takeaways, references, and reading progress.
class LessonDetailScreen extends StatefulWidget {
  final Lesson lesson;
  const LessonDetailScreen({super.key, required this.lesson});

  @override
  State<LessonDetailScreen> createState() => _LessonDetailScreenState();
}

class _LessonDetailScreenState extends State<LessonDetailScreen> {
  final ScrollController _scrollCtrl = ScrollController();
  double _readProgress = 0.0;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ProgressProvider>().setLastLesson(widget.lesson.id);
      }
    });
  }

  void _onScroll() {
    if (!_scrollCtrl.hasClients) return;
    final max = _scrollCtrl.position.maxScrollExtent;
    if (max <= 0) {
      if (_readProgress != 1.0) setState(() => _readProgress = 1.0);
      return;
    }
    setState(() => _readProgress = (_scrollCtrl.offset / max).clamp(0.0, 1.0));
  }

  Future<void> _markCompleted() async {
    if (_saving) return;
    setState(() => _saving = true);
    final res = await context.read<ProgressProvider>().completeLesson(
      widget.lesson,
    );
    if (!mounted) return;
    setState(() => _saving = false);

    if (res.failed) {
      showSnack(context, res.message, isError: true);
      return;
    }

    if (res.awarded) {
      await showDialog<void>(
        context: context,
        builder:
            (ctx) => AlertDialog(
              title: const Text('Lesson Completed!'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.stars_rounded,
                    size: 56,
                    color: AppColors.coralOrange,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '+${widget.lesson.points} Points!',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.oceanBlue,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Great job! Your progress and Virtual Aquarium have been updated.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
              actions: [
                FilledButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Continue'),
                ),
              ],
            ),
      );
    } else {
      showSnack(context, res.message);
    }
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final completed = context
        .watch<ProgressProvider>()
        .completedLessons
        .contains(widget.lesson.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.lesson.category),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(
            value: completed ? 1.0 : _readProgress,
            minHeight: 4,
            backgroundColor: AppColors.lightMint.withValues(alpha: 0.4),
            valueColor: const AlwaysStoppedAnimation(AppColors.turquoise),
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 740),
          child: ListView(
            controller: _scrollCtrl,
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 36),
            children: [
              OceanImage(
                imageUrl: widget.lesson.imageUrl,
                height: 220,
                width: double.infinity,
                borderRadius: BorderRadius.circular(24),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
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
                  if (completed)
                    const Chip(
                      avatar: Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.successGreen,
                        size: 18,
                      ),
                      label: Text('Completed'),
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

              if (widget.lesson.introduction.isNotEmpty) ...[
                OceanCard(
                  color: AppColors.lightMint.withValues(alpha: 0.25),
                  child: Text(
                    widget.lesson.introduction,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyLarge?.copyWith(height: 1.65),
                  ),
                ),
                const SizedBox(height: 14),
              ],

              // Multi-section rich content
              if (widget.lesson.sections.isNotEmpty)
                for (final sec in widget.lesson.sections) ...[
                  OceanCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (sec.heading.isNotEmpty) ...[
                          Text(
                            sec.heading,
                            style: Theme.of(
                              context,
                            ).textTheme.titleMedium?.copyWith(
                              color: AppColors.oceanBlue,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                        if (sec.imageUrl.isNotEmpty) ...[
                          OceanImage(
                            imageUrl: sec.imageUrl,
                            height: 175,
                            width: double.infinity,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          const SizedBox(height: 10),
                        ],
                        Text(
                          sec.body,
                          style: Theme.of(
                            context,
                          ).textTheme.bodyLarge?.copyWith(height: 1.65),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ]
              else if (widget.lesson.content.isNotEmpty) ...[
                OceanCard(
                  child: Text(
                    widget.lesson.content,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyLarge?.copyWith(height: 1.65),
                  ),
                ),
                const SizedBox(height: 14),
              ],

              // Interesting Facts
              if (widget.lesson.interestingFacts.isNotEmpty) ...[
                OceanCard(
                  color: AppColors.lightMint.withValues(alpha: 0.35),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.auto_awesome_rounded,
                            color: AppColors.oceanBlue,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Interesting Facts',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppColors.deepOceanNavy,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      for (final fact in widget.lesson.interestingFacts)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                '•  ',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              Expanded(child: Text(fact)),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],

              // Key Takeaways
              if (widget.lesson.keyTakeaways.isNotEmpty) ...[
                OceanCard(
                  color: AppColors.deepOceanNavy,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'KEY TAKEAWAYS',
                        style: TextStyle(
                          color: AppColors.turquoise,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 8),
                      for (final tk in widget.lesson.keyTakeaways)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.check_rounded,
                                color: AppColors.turquoise,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  tk,
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],

              // References
              if (widget.lesson.references.isNotEmpty) ...[
                OceanCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'References',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 6),
                      for (final r in widget.lesson.references)
                        Text(
                          '• $r',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
              ],

              FilledButton.icon(
                onPressed: (completed || _saving) ? null : _markCompleted,
                icon:
                    _saving
                        ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                        : Icon(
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
