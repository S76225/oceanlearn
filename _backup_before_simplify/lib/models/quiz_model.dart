import 'package:cloud_firestore/cloud_firestore.dart';

/// Single multiple-choice quiz question stored in `quiz_questions`.
class QuizQuestionModel {
  final String id;
  final String question;
  final List<String> options;
  final int answerIndex;
  final String explanation;
  final String category;
  final String difficulty; // Easy, Medium, Hard

  const QuizQuestionModel({
    required this.id,
    required this.question,
    required this.options,
    required this.answerIndex,
    required this.explanation,
    required this.category,
    this.difficulty = 'Easy',
  });

  factory QuizQuestionModel.fromMap(Map<String, dynamic> map, String id) {
    return QuizQuestionModel(
      id: id,
      question: map['question'] as String? ?? '',
      options: List<String>.from(map['options'] ?? const []),
      answerIndex: (map['answerIndex'] ?? map['answer'] ?? 0) as int,
      explanation: map['explanation'] as String? ?? '',
      category: map['category'] as String? ?? 'Mixed Ocean Quiz',
      difficulty: map['difficulty'] as String? ?? 'Easy',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'question': question,
      'options': options,
      'answerIndex': answerIndex,
      'answer': answerIndex,
      'explanation': explanation,
      'category': category,
      'difficulty': difficulty,
    };
  }
}

/// Prepared quiz question with shuffled options while preserving correctness.
class ShuffledQuizQuestion {
  final QuizQuestionModel source;
  final List<String> shuffledOptions;
  final int correctIndex;

  const ShuffledQuizQuestion({
    required this.source,
    required this.shuffledOptions,
    required this.correctIndex,
  });
}

/// Saved quiz attempt stored in `quiz_results`.
class QuizResultModel {
  final String id;
  final String userId;
  final String category;
  final String difficulty;
  final int score;
  final int totalQuestions;
  final int pointsEarned;
  final DateTime completedAt;

  const QuizResultModel({
    required this.id,
    required this.userId,
    required this.category,
    required this.difficulty,
    required this.score,
    required this.totalQuestions,
    required this.pointsEarned,
    required this.completedAt,
  });

  double get percentage =>
      totalQuestions == 0 ? 0 : (score / totalQuestions) * 100;

  factory QuizResultModel.fromMap(Map<String, dynamic> map, String id) {
    final rawDate = map['completedAt'];
    DateTime date = DateTime.now();
    if (rawDate is Timestamp) {
      date = rawDate.toDate();
    } else if (rawDate is DateTime) {
      date = rawDate;
    }

    return QuizResultModel(
      id: id,
      userId: map['userId'] as String? ?? '',
      category: map['category'] as String? ?? 'Mixed Ocean Quiz',
      difficulty: map['difficulty'] as String? ?? 'Easy',
      score: (map['score'] as num?)?.toInt() ?? 0,
      totalQuestions: (map['totalQuestions'] as num?)?.toInt() ?? 10,
      pointsEarned: (map['pointsEarned'] as num?)?.toInt() ?? 0,
      completedAt: date,
    );
  }
}
