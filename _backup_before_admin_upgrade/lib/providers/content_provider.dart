import 'dart:math';
import 'package:flutter/foundation.dart';
import '../core/sample_data.dart';
import '../models/ocean_models.dart';
import '../services/firebase_service.dart';

/// Loads lessons, species, quiz questions, and conservation activities from
/// Firestore, falling back cleanly to bundled sample data if offline.
class ContentProvider extends ChangeNotifier {
  final FirebaseService _service = FirebaseService();

  List<Lesson> lessons = List.from(sampleLessons);
  List<Species> species = List.from(sampleSpecies);
  List<QuizQuestion> quizQuestions = List.from(sampleQuizQuestions);
  List<ConservationActivity> activities = List.from(sampleActivities);
  bool isLoading = false;

  Future<void> loadAll() async {
    isLoading = true;
    notifyListeners();
    try {
      final results = await Future.wait([
        _service.fetchLessons(),
        _service.fetchSpecies(),
        _service.fetchQuizQuestions(),
        _service.fetchActivities(),
      ]);
      lessons = results[0] as List<Lesson>;
      species = results[1] as List<Species>;
      quizQuestions = results[2] as List<QuizQuestion>;
      activities = results[3] as List<ConservationActivity>;
    } catch (e) {
      debugPrint('Using bundled sample data: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// Picks up to 10 random quiz questions for a fresh quiz session.
  List<QuizQuestion> getRandomQuiz({int count = 10}) {
    final copy = List<QuizQuestion>.from(quizQuestions)..shuffle(Random());
    return copy.take(count).toList();
  }

  Lesson? findLessonById(String id) {
    for (final l in lessons) {
      if (l.id == id) return l;
    }
    return null;
  }
}
