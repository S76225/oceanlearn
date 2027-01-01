import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../models/ocean_models.dart';
import '../providers/content_provider.dart';
import '../providers/progress_provider.dart';
import '../widgets/ocean_widgets.dart';
import 'quiz_result_screen.dart';

/// Straightforward 10-question multiple-choice quiz powered by Firestore questions.
class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late List<QuizQuestion> _questions;
  int _index = 0;
  int _score = 0;
  int? _picked;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _questions = context.read<ContentProvider>().getRandomQuiz(count: 10);
  }

  Future<void> _next() async {
    final q = _questions[_index];
    final updatedScore = _score + (_picked == q.answerIndex ? 1 : 0);

    if (_index + 1 < _questions.length) {
      setState(() {
        _score = updatedScore;
        _index++;
        _picked = null;
      });
      return;
    }

    setState(() => _saving = true);
    final res = await context.read<ProgressProvider>().saveQuizResult(
      updatedScore,
      _questions.length,
    );
    if (!mounted) return;
    setState(() => _saving = false);

    if (!res.saved) {
      showSnack(context, res.error, isError: true);
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder:
            (_) => QuizResultScreen(
              score: updatedScore,
              total: _questions.length,
              pointsEarned: res.pointsEarned,
              highestScore: res.newHigh,
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Ocean Quiz')),
        body: const EmptyState(
          icon: Icons.quiz_outlined,
          title: 'No questions available',
          subtitle: 'Please check back after the admin adds quiz questions.',
        ),
      );
    }

    final q = _questions[_index];
    final total = _questions.length;
    final answered = _picked != null;

    return Scaffold(
      appBar: AppBar(title: const Text('Ocean Quiz')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Question ${_index + 1} of $total',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.oceanBlue,
                    ),
                  ),
                  Text(
                    'Score: $_score',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.turquoise,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  minHeight: 8,
                  value: (_index + 1) / total,
                  backgroundColor: AppColors.lightMint.withValues(alpha: 0.5),
                  valueColor: const AlwaysStoppedAnimation(AppColors.turquoise),
                ),
              ),
              const SizedBox(height: 20),
              OceanCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (q.imageUrl.isNotEmpty) ...[
                      OceanImage(
                        imageUrl: q.imageUrl,
                        height: 165,
                        width: double.infinity,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      const SizedBox(height: 12),
                    ],
                    Text(
                      q.question,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              for (int i = 0; i < q.options.length; i++) ...[
                _OptionCard(
                  label: 'ABCD'[i],
                  text: q.options[i],
                  answered: answered,
                  isCorrect: i == q.answerIndex,
                  isSelected: i == _picked,
                  onTap: answered ? null : () => setState(() => _picked = i),
                ),
                const SizedBox(height: 10),
              ],
              if (answered) ...[
                const SizedBox(height: 6),
                OceanCard(
                  color:
                      _picked == q.answerIndex
                          ? AppColors.successGreen.withValues(alpha: 0.12)
                          : AppColors.coralOrange.withValues(alpha: 0.14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _picked == q.answerIndex
                            ? 'Correct!'
                            : 'Correct answer: ${q.options[q.answerIndex]}',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color:
                              _picked == q.answerIndex
                                  ? AppColors.successGreen
                                  : AppColors.coralOrange,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(q.explanation),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),
              FilledButton(
                onPressed: (!answered || _saving) ? null : _next,
                child:
                    _saving
                        ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                        : Text(_index + 1 == total ? 'See Result' : 'Next'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  final String label;
  final String text;
  final bool answered;
  final bool isCorrect;
  final bool isSelected;
  final VoidCallback? onTap;

  const _OptionCard({
    required this.label,
    required this.text,
    required this.answered,
    required this.isCorrect,
    required this.isSelected,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    Color bg = isDark ? AppColors.darkSurface : AppColors.pureWhite;
    Color border = isDark ? AppColors.darkBorder : AppColors.subtleBorder;

    if (answered) {
      if (isCorrect) {
        bg = AppColors.successGreen.withValues(alpha: 0.16);
        border = AppColors.successGreen;
      } else if (isSelected) {
        bg = AppColors.errorRed.withValues(alpha: 0.14);
        border = AppColors.errorRed;
      }
    }

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: border, width: 1.5),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 15,
                backgroundColor:
                    answered && isCorrect
                        ? AppColors.successGreen
                        : answered && isSelected
                        ? AppColors.errorRed
                        : AppColors.oceanBlue.withValues(alpha: 0.12),
                child: Text(
                  label,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color:
                        answered && (isCorrect || isSelected)
                            ? Colors.white
                            : AppColors.oceanBlue,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  text,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
