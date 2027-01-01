import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/progress_provider.dart';
import '../../providers/quiz_provider.dart';
import '../../widgets/ocean_widgets.dart';
import 'quiz_history_screen.dart';
import 'quiz_play_screen.dart';

/// Quiz configuration screen letting users pick category, difficulty,
/// optional countdown timer, and view personal best scores.
class QuizSetupScreen extends StatefulWidget {
  final String? initialCategory;
  const QuizSetupScreen({super.key, this.initialCategory});

  @override
  State<QuizSetupScreen> createState() => _QuizSetupScreenState();
}

class _QuizSetupScreenState extends State<QuizSetupScreen> {
  late String _category;
  String _difficulty = 'Easy';
  bool _enableTimer = false;

  @override
  void initState() {
    super.initState();
    _category =
        widget.initialCategory != null &&
                AppConstants.quizCategories.contains(widget.initialCategory)
            ? widget.initialCategory!
            : AppConstants.quizCategories.first;
  }

  void _startQuiz() {
    final questions = context.read<QuizProvider>().generateQuiz(
      category: _category,
      difficulty: _difficulty,
      count: AppConstants.quizQuestionCount,
    );
    if (questions.isEmpty) {
      showOceanSnackBar(context, 'No quiz questions available.', isError: true);
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (_) => QuizPlayScreen(
              category: _category,
              difficulty: _difficulty,
              questions: questions,
              enableTimer: _enableTimer,
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bankCount = context.watch<QuizProvider>().questionBank.length;
    final bestMap = context.watch<ProgressProvider>().progress.bestQuizScores;
    final currentBest = bestMap['${_category}__$_difficulty'] ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Interactive Quiz'),
        actions: [
          IconButton(
            tooltip: 'Quiz History',
            onPressed:
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const QuizHistoryScreen()),
                ),
            icon: const Icon(Icons.history_rounded),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              OceanCard(
                color: AppColors.deepOceanNavy,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.bolt_rounded,
                      color: AppColors.coralOrange,
                      size: 38,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Test Your Ocean Knowledge',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$bankCount verified questions • 10 randomized questions per session. Earn +5 pts for every improvement over your category best!',
                      style: const TextStyle(
                        color: AppColors.lightMint,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        'Personal Best ($_category • $_difficulty): $currentBest / 10',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Select Category',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final cat in AppConstants.quizCategories)
                    ChoiceChip(
                      label: Text(cat),
                      selected: _category == cat,
                      onSelected: (_) => setState(() => _category = cat),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Difficulty Level',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (final diff in AppConstants.quizDifficulties) ...[
                    Expanded(
                      child: ChoiceChip(
                        label: Center(child: Text(diff)),
                        selected: _difficulty == diff,
                        onSelected: (_) => setState(() => _difficulty = diff),
                      ),
                    ),
                    if (diff != AppConstants.quizDifficulties.last)
                      const SizedBox(width: 8),
                  ],
                ],
              ),
              const SizedBox(height: 18),
              OceanCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _enableTimer,
                  onChanged: (v) => setState(() => _enableTimer = v),
                  title: const Text(
                    'Countdown Timer',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text('20 seconds per question'),
                  activeThumbColor: AppColors.turquoise,
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _startQuiz,
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('Start 10-Question Quiz'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed:
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const QuizHistoryScreen(),
                      ),
                    ),
                icon: const Icon(Icons.history_rounded),
                label: const Text('View Quiz History'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
