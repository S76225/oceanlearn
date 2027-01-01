import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../core/sample_data.dart';
import '../models/ocean_models.dart';
import '../services/firebase_service.dart';

/// Streams educational lessons, species, quiz questions, and challenges in real
/// time from Cloud Firestore so admin edits appear immediately on user screens.
class ContentProvider extends ChangeNotifier {
  final FirebaseService _service = FirebaseService();

  StreamSubscription<List<Lesson>>? _lessonsSub;
  StreamSubscription<List<Species>>? _speciesSub;
  StreamSubscription<List<QuizQuestion>>? _quizSub;
  StreamSubscription<List<ConservationActivity>>? _actSub;

  List<Lesson> lessons = List.from(sampleLessons);
  List<Species> species = List.from(sampleSpecies);
  List<QuizQuestion> quizQuestions = List.from(sampleQuizQuestions);
  List<ConservationActivity> activities = List.from(sampleActivities);

  /// Starts real-time Firestore listeners (published/active only for normal users).
  void startListening({bool includeUnpublished = false}) {
    _lessonsSub?.cancel();
    _lessonsSub = _service
        .watchLessons(publishedOnly: !includeUnpublished)
        .listen((list) {
          lessons = list;
          notifyListeners();
        }, onError: (e) => debugPrint('watchLessons error: $e'));

    _speciesSub?.cancel();
    _speciesSub = _service.watchSpecies().listen((list) {
      species = list;
      notifyListeners();
    }, onError: (e) => debugPrint('watchSpecies error: $e'));

    _quizSub?.cancel();
    _quizSub = _service.watchQuizQuestions().listen((list) {
      quizQuestions = list;
      notifyListeners();
    }, onError: (e) => debugPrint('watchQuizQuestions error: $e'));

    _actSub?.cancel();
    _actSub = _service.watchActivities(activeOnly: !includeUnpublished).listen((
      list,
    ) {
      activities = list;
      notifyListeners();
    }, onError: (e) => debugPrint('watchActivities error: $e'));
  }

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

  @override
  void dispose() {
    _lessonsSub?.cancel();
    _speciesSub?.cancel();
    _quizSub?.cancel();
    _actSub?.cancel();
    super.dispose();
  }
}
