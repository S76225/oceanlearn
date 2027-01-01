import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../models/quiz_model.dart';
import '../../providers/progress_provider.dart';
import '../../providers/quiz_provider.dart';
import '../../providers/user_provider.dart';
import '../../widgets/ocean_widgets.dart';

/// Active quiz session with randomized options, optional countdown timer,
/// instant answer explanations, animated score result, and answer review.
class QuizPlayScreen extends StatefulWidget {
  final String category;
  final String difficulty;
  final List<ShuffledQuizQuestion> questions;
  final bool enableTimer;

  const QuizPlayScreen({
    super.key,
    required this.category,
    required this.difficulty,
    required this.questions,
    required this.enableTimer,
  });

  @override
  State<QuizPlayScreen> createState() => _QuizPlayScreenState();
}

class _QuizPlayScreenState extends State<QuizPlayScreen> {
  int _index = 0;
  int _score = 0;
  int? _selectedOption;
  int _secondsLeft = 20;
  Timer? _timer;
  bool _finished = false;
  bool _saving = false;
  int _pointsEarned = 0;
  bool _showReview = false;
  final List<int?> _userAnswers = [];

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    if (!widget.enableTimer || _finished) return;
    _secondsLeft = 20;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_selectedOption != null) {
        t.cancel();
        return;
      }
      if (_secondsLeft <= 1) {
        t.cancel();
        setState(() {
          _secondsLeft = 0;
          _selectedOption = -1; // timed out
        });
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  void _pickOption(int i) {
    if (_selectedOption != null) return;
    _timer?.cancel();
    setState(() => _selectedOption = i);
  }

  Future<void> _nextQuestion() async {
    final q = widget.questions[_index];
    final wasCorrect = _selectedOption == q.correctIndex;
    _userAnswers.add(_selectedOption);
    final updatedScore = _score + (wasCorrect ? 1 : 0);

    if (_index + 1 < widget.questions.length) {
      setState(() {
        _score = updatedScore;
        _index++;
        _selectedOption = null;
      });
      _startTimer();
      return;
    }

    // Completed quiz: save result atomically to Firestore
    setState(() {
      _score = updatedScore;
      _saving = true;
    });
    final profile = context.read<UserProvider>().profile;
    final res = await context.read<ProgressProvider>().saveQuizAttempt(
      category: widget.category,
      difficulty: widget.difficulty,
      score: updatedScore,
      totalQuestions: widget.questions.length,
      profile: profile,
    );
    if (!mounted) return;
    setState(() {
      _pointsEarned = res.pointsEarned;
      _saving = false;
      _finished = true;
    });
  }

  void _retry() {
    final fresh = context.read<QuizProvider>().generateQuiz(
      category: widget.category,
      difficulty: widget.difficulty,
      count: widget.questions.length,
    );
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder:
            (_) => QuizPlayScreen(
              category: widget.category,
              difficulty: widget.difficulty,
              questions: fresh,
              enableTimer: widget.enableTimer,
            ),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) return _buildResultScreen();

    final q = widget.questions[_index];
    final total = widget.questions.length;
    final answered = _selectedOption != null;

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.category} (${widget.difficulty})'),
        actions: [
          if (widget.enableTimer)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color:
                        _secondsLeft <= 5
                            ? AppColors.errorRed.withValues(alpha: 0.14)
                            : AppColors.oceanBlue.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.timer_outlined,
                        size: 16,
                        color:
                            _secondsLeft <= 5
                                ? AppColors.errorRed
                                : AppColors.oceanBlue,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${_secondsLeft}s',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color:
                              _secondsLeft <= 5
                                  ? AppColors.errorRed
                                  : AppColors.oceanBlue,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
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
                borderRadius: BorderRadius.circular(8),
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
                child: Text(
                  q.source.question,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(height: 1.35),
                ),
              ),
              const SizedBox(height: 18),
              for (int i = 0; i < q.shuffledOptions.length; i++) ...[
                _OptionTile(
                  letter: 'ABCD'[i],
                  text: q.shuffledOptions[i],
                  answered: answered,
                  isCorrect: i == q.correctIndex,
                  isSelected: i == _selectedOption,
                  onTap: answered ? null : () => _pickOption(i),
                ),
                const SizedBox(height: 10),
              ],
              if (answered) ...[
                const SizedBox(height: 6),
                OceanCard(
                  color:
                      _selectedOption == q.correctIndex
                          ? AppColors.successGreen.withValues(alpha: 0.12)
                          : AppColors.coralOrange.withValues(alpha: 0.14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _selectedOption == q.correctIndex
                            ? 'Correct!'
                            : _selectedOption == -1
                            ? 'Time’s up! Answer: ${q.shuffledOptions[q.correctIndex]}'
                            : 'Not quite. Answer: ${q.shuffledOptions[q.correctIndex]}',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color:
                              _selectedOption == q.correctIndex
                                  ? AppColors.successGreen
                                  : AppColors.coralOrange,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(q.source.explanation),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 18),
              FilledButton(
                onPressed: (!answered || _saving) ? null : _nextQuestion,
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
                        : Text(
                          _index + 1 == total ? 'See Result' : 'Next Question',
                        ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultScreen() {
    final total = widget.questions.length;
    final pct = total == 0 ? 0.0 : _score / total;
    final pctLabel = (pct * 100).round();
    final msg =
        pct >= 0.9
            ? 'Outstanding Ocean Master! You aced this dive.'
            : pct >= 0.7
            ? 'Great work! You have strong marine conservation knowledge.'
            : pct >= 0.5
            ? 'Good effort! Review the lessons and dive back in to improve.'
            : 'Keep exploring! Every lesson strengthens your ocean knowledge.';

    return Scaffold(
      appBar: AppBar(title: const Text('Quiz Result')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              OceanCard(
                color: AppColors.deepOceanNavy,
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: pct),
                      duration: const Duration(milliseconds: 900),
                      curve: Curves.easeOutCubic,
                      builder:
                          (_, value, __) => Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 120,
                                height: 120,
                                child: CircularProgressIndicator(
                                  value: value,
                                  strokeWidth: 10,
                                  backgroundColor: Colors.white.withValues(
                                    alpha: 0.16,
                                  ),
                                  valueColor: AlwaysStoppedAnimation(
                                    pct >= 0.7
                                        ? AppColors.turquoise
                                        : AppColors.coralOrange,
                                  ),
                                ),
                              ),
                              Text(
                                '${(value * 100).round()}%',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      msg,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      alignment: WrapAlignment.center,
                      children: [
                        _ResultChip('Correct: $_score', AppColors.successGreen),
                        _ResultChip(
                          'Incorrect: ${total - _score}',
                          AppColors.coralOrange,
                        ),
                        _ResultChip(
                          'Earned: +$_pointsEarned pts',
                          AppColors.brightAqua,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      pctLabel == 100 && _pointsEarned == 0
                          ? 'You already hold the maximum score for this category & difficulty!'
                          : 'Points are awarded only when you beat your previous best score.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.lightMint.withValues(alpha: 0.85),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              OutlinedButton.icon(
                onPressed: () => setState(() => _showReview = !_showReview),
                icon: Icon(
                  _showReview
                      ? Icons.expand_less_rounded
                      : Icons.fact_check_outlined,
                ),
                label: Text(_showReview ? 'Hide Review' : 'Review Answers'),
              ),
              if (_showReview) ...[
                const SizedBox(height: 12),
                for (int i = 0; i < widget.questions.length; i++) ...[
                  OceanCard(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Q${i + 1}: ${widget.questions[i].source.question}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Correct: ${widget.questions[i].shuffledOptions[widget.questions[i].correctIndex]}',
                          style: const TextStyle(
                            color: AppColors.successGreen,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (_userAnswers[i] != widget.questions[i].correctIndex)
                          Text(
                            _userAnswers[i] == -1 || _userAnswers[i] == null
                                ? 'Your answer: Timed out'
                                : 'Your answer: ${widget.questions[i].shuffledOptions[_userAnswers[i]!]}',
                            style: const TextStyle(color: AppColors.errorRed),
                          ),
                        const SizedBox(height: 4),
                        Text(
                          widget.questions[i].source.explanation,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: _retry,
                icon: const Icon(Icons.replay_rounded),
                label: const Text('Retry Quiz'),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed:
                    () => Navigator.of(
                      context,
                    ).popUntil((route) => route.isFirst),
                child: const Text('Return to Home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  final String letter;
  final String text;
  final bool answered;
  final bool isCorrect;
  final bool isSelected;
  final VoidCallback? onTap;

  const _OptionTile({
    required this.letter,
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
                  letter,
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

class _ResultChip extends StatelessWidget {
  final String label;
  final Color color;
  const _ResultChip(this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w800,
          fontSize: 12.5,
        ),
      ),
    );
  }
}
