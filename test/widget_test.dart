import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oceanlearn/core/sample_data.dart';
import 'package:oceanlearn/models/ocean_models.dart';
import 'package:oceanlearn/providers/content_provider.dart';
import 'package:oceanlearn/widgets/ocean_widgets.dart';

void main() {
  group('Expanded Curriculum & Content Tests', () {
    test('contains 12 expanded lessons with structured sections', () {
      expect(sampleLessons.length, 12);
      for (final lesson in sampleLessons) {
        expect(lesson.introduction.isNotEmpty, isTrue);
        expect(lesson.sections.isNotEmpty, isTrue);
        expect(lesson.keyTakeaways.isNotEmpty, isTrue);
        expect(lesson.references.isNotEmpty, isTrue);
        expect(lesson.points, 10);
      }
    });

    test('contains 12 marine species, 20 quiz questions, and 8 challenges', () {
      expect(sampleSpecies.length, 12);
      expect(sampleQuizQuestions.length, 20);
      expect(sampleActivities.length, 8);
      for (final q in sampleQuizQuestions) {
        expect(q.options.length, 4);
        expect(q.answerIndex, inInclusiveRange(0, 3));
      }
    });
  });

  group('Points, Levels & Aquarium Unlock Logic', () {
    test('calculates user level accurately', () {
      expect(getUserLevel(0), 'Beginner');
      expect(getUserLevel(10), 'First Diver');
      expect(getUserLevel(50), 'Ocean Explorer');
      expect(getUserLevel(100), 'Marine Guardian');
      expect(getUserLevel(150), 'Ocean Hero');
      expect(getUserLevel(200), 'Ocean Master');
    });

    test('unlocks aquarium creatures progressively from 0 to 200 points', () {
      expect(AquariumCreature.unlockedFor(0).length, 1);
      expect(AquariumCreature.unlockedFor(20).length, 2);
      expect(AquariumCreature.unlockedFor(50).length, 3);
      expect(AquariumCreature.unlockedFor(80).length, 4);
      expect(AquariumCreature.unlockedFor(120).length, 5);
      expect(AquariumCreature.unlockedFor(160).length, 6);
      expect(AquariumCreature.unlockedFor(200).length, 7);
      expect(AquariumCreature.nextLocked(200), isNull);
    });

    test('maps challenge submission statuses to user-friendly labels', () {
      expect(
        SubmissionStatus.label(SubmissionStatus.notStarted),
        'NOT STARTED',
      );
      expect(
        SubmissionStatus.label(SubmissionStatus.inProgress),
        'IN PROGRESS',
      );
      expect(
        SubmissionStatus.label(SubmissionStatus.pending),
        'PENDING APPROVAL',
      );
      expect(SubmissionStatus.label(SubmissionStatus.approved), 'APPROVED');
      expect(SubmissionStatus.label(SubmissionStatus.rejected), 'REJECTED');
    });

    test('random quiz returns 10 questions', () {
      final content = ContentProvider();
      expect(content.getRandomQuiz(count: 10).length, 10);
    });
  });

  group('Core UI Widgets', () {
    testWidgets('ConservationBadge renders IUCN status', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ConservationBadge(status: 'Critically Endangered'),
          ),
        ),
      );
      expect(find.text('Critically Endangered'), findsOneWidget);
    });
  });
}
