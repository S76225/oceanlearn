import 'dart:math';
import 'package:flutter/foundation.dart';
import '../core/constants/app_constants.dart';
import '../core/constants/seed_quiz.dart';
import '../models/quiz_model.dart';
import '../services/firestore_service.dart';

/// Builds randomized 10-question quizzes with shuffled options while
/// preserving correctness for every question.
class QuizProvider extends ChangeNotifier {
  final FirestoreService _firestoreService;
  final Random _random = Random();

  List<QuizQuestionModel> _questionBank = List.from(seedQuizQuestions);
  bool _isLoading = false;

  QuizProvider({FirestoreService? firestoreService})
    : _firestoreService = firestoreService ?? FirestoreService();

  List<QuizQuestionModel> get questionBank => _questionBank;
  bool get isLoading => _isLoading;

  Future<void> loadQuestions() async {
    _isLoading = true;
    notifyListeners();
    try {
      _questionBank = await _firestoreService.fetchQuizQuestions();
    } catch (e) {
      _questionBank = List.from(seedQuizQuestions);
      debugPrint('QuizProvider fallback to seed data: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Generates a randomized quiz session of up to 10 questions.
  List<ShuffledQuizQuestion> generateQuiz({
    required String category,
    required String difficulty,
    int count = AppConstants.quizQuestionCount,
  }) {
    List<QuizQuestionModel> pool = List.from(_questionBank);

    if (category != 'Mixed Ocean Quiz') {
      final byCat = pool.where((q) => q.category == category).toList();
      if (byCat.length >= count) {
        pool = byCat;
      } else {
        // Fill remaining slots from other categories so every quiz has 10 questions.
        final rest =
            pool.where((q) => q.category != category).toList()
              ..shuffle(_random);
        pool = [...byCat, ...rest.take(count - byCat.length)];
      }
    }

    // Prioritize matching difficulty first, then fill with remaining pool.
    final matchingDiff =
        pool.where((q) => q.difficulty == difficulty).toList()
          ..shuffle(_random);
    final others =
        pool.where((q) => q.difficulty != difficulty).toList()
          ..shuffle(_random);
    final selected = [...matchingDiff, ...others].take(count).toList();
    selected.shuffle(_random);

    return selected.map((q) {
      final indexed = List<int>.generate(q.options.length, (i) => i)
        ..shuffle(_random);
      final shuffledOptions = indexed.map((i) => q.options[i]).toList();
      final newCorrectIdx = indexed.indexOf(q.answerIndex);
      return ShuffledQuizQuestion(
        source: q,
        shuffledOptions: shuffledOptions,
        correctIndex: newCorrectIdx,
      );
    }).toList();
  }
}
