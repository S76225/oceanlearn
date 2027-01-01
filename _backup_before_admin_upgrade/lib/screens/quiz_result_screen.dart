import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../widgets/ocean_widgets.dart';
import 'quiz_screen.dart';

/// Displays final quiz score, percentage, points earned, Retry and Home buttons.
class QuizResultScreen extends StatelessWidget {
  final int score;
  final int total;
  final int pointsEarned;

  const QuizResultScreen({
    super.key,
    required this.score,
    required this.total,
    required this.pointsEarned,
  });

  @override
  Widget build(BuildContext context) {
    final pct = total == 0 ? 0.0 : score / total;
    final pctText = (pct * 100).round();

    return Scaffold(
      appBar: AppBar(title: const Text('Quiz Result')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: ListView(
            padding: const EdgeInsets.all(22),
            children: [
              OceanCard(
                color: AppColors.deepOceanNavy,
                padding: const EdgeInsets.all(26),
                child: Column(
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 118,
                          height: 118,
                          child: CircularProgressIndicator(
                            value: pct,
                            strokeWidth: 10,
                            backgroundColor: Colors.white.withValues(
                              alpha: 0.18,
                            ),
                            valueColor: const AlwaysStoppedAnimation(
                              AppColors.turquoise,
                            ),
                          ),
                        ),
                        Text(
                          '$pctText%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      '$score / $total Correct',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      pointsEarned > 0
                          ? 'New best score! You earned +$pointsEarned points.'
                          : 'Points are awarded (+5 pts) when you beat your previous best score.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.lightMint,
                        fontSize: 13.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              FilledButton.icon(
                onPressed:
                    () => Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const QuizScreen()),
                    ),
                icon: const Icon(Icons.replay_rounded),
                label: const Text('Retry Quiz'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed:
                    () => Navigator.of(
                      context,
                    ).popUntil((route) => route.isFirst),
                icon: const Icon(Icons.home_rounded),
                label: const Text('Back to Home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
