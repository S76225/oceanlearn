import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../models/lesson_model.dart';
import '../../providers/progress_provider.dart';
import '../../providers/user_provider.dart';
import '../../widgets/ocean_widgets.dart';
import '../quiz/quiz_setup_screen.dart';

/// Rich lesson reader with reading progress indicator, structured subheadings,
/// interesting facts, key takeaway, bookmark toggle, related quiz, and completion reward.
class LessonDetailScreen extends StatefulWidget {
  final LessonModel lesson;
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
        context.read<ProgressProvider>().markLessonOpened(widget.lesson.id);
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

  Future<void> _completeLesson() async {
    if (_saving) return;
    setState(() => _saving = true);
    final profile = context.read<UserProvider>().profile;
    final awarded = await context.read<ProgressProvider>().completeLesson(
      lessonId: widget.lesson.id,
      points: widget.lesson.points,
      profile: profile,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    showOceanSnackBar(
      context,
      awarded
          ? 'Lesson completed! You earned +${widget.lesson.points} pts.'
          : 'This lesson is already marked as completed.',
    );
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressProvider>();
    final completed = progress.progress.completedLessons.contains(
      widget.lesson.id,
    );
    final bookmarked = progress.progress.bookmarkedLessons.contains(
      widget.lesson.id,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.lesson.category),
        actions: [
          IconButton(
            tooltip: bookmarked ? 'Remove bookmark' : 'Bookmark lesson',
            onPressed: () => progress.toggleBookmark(widget.lesson.id),
            icon: Icon(
              bookmarked
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              color: bookmarked ? AppColors.coralOrange : null,
            ),
          ),
        ],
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
              const SizedBox(height: 18),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _Badge(widget.lesson.difficulty, AppColors.oceanBlue),
                  _Badge(widget.lesson.duration, AppColors.turquoise),
                  _Badge('+${widget.lesson.points} pts', AppColors.coralOrange),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                widget.lesson.title,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                widget.lesson.description,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 18),

              // Structured sections (with legacy plain-text fallback)
              if (widget.lesson.sections.isNotEmpty)
                for (final sec in widget.lesson.sections) ...[
                  OceanCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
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
                        Text(
                          sec.body,
                          style: Theme.of(context).textTheme.bodyLarge,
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
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
                const SizedBox(height: 14),
              ],

              // Interesting facts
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

              // Key Takeaway
              if (widget.lesson.keyTakeaway.isNotEmpty) ...[
                OceanCard(
                  color: AppColors.deepOceanNavy,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'KEY TAKEAWAY',
                        style: TextStyle(
                          color: AppColors.turquoise,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        widget.lesson.keyTakeaway,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],

              Text(
                'Source: ${widget.lesson.sourceReference}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 22),

              FilledButton.icon(
                onPressed: (completed || _saving) ? null : _completeLesson,
                icon: Icon(
                  completed
                      ? Icons.check_circle_rounded
                      : Icons.task_alt_rounded,
                ),
                label: Text(
                  completed
                      ? 'Completed (+${widget.lesson.points} pts earned)'
                      : 'Mark as Completed  +${widget.lesson.points} pts',
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed:
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (_) => QuizSetupScreen(
                              initialCategory:
                                  widget.lesson.relatedQuizCategory,
                            ),
                      ),
                    ),
                icon: const Icon(Icons.bolt_rounded),
                label: Text('Take ${widget.lesson.relatedQuizCategory} Quiz'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String text;
  final Color color;
  const _Badge(this.text, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}
