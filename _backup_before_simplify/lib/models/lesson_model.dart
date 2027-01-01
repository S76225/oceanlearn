/// Educational lesson section with a clear subheading and body text.
class LessonSection {
  final String heading;
  final String body;

  const LessonSection({required this.heading, required this.body});

  factory LessonSection.fromMap(Map<String, dynamic> map) {
    return LessonSection(
      heading: map['heading'] as String? ?? '',
      body: map['body'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() => {'heading': heading, 'body': body};
}

/// Educational marine conservation lesson stored in Cloud Firestore `lessons`.
class LessonModel {
  final String id;
  final String title;
  final String category;
  final String duration;
  final String difficulty; // Beginner, Intermediate, Advanced
  final int points;
  final String imageUrl;
  final String description;
  final String content; // Legacy plain-text fallback from original content.dart
  final List<LessonSection> sections;
  final List<String> interestingFacts;
  final String keyTakeaway;
  final String relatedQuizCategory;
  final String sourceReference;

  const LessonModel({
    required this.id,
    required this.title,
    required this.category,
    required this.duration,
    this.difficulty = 'Beginner',
    this.points = 10,
    required this.imageUrl,
    required this.description,
    this.content = '',
    this.sections = const [],
    this.interestingFacts = const [],
    this.keyTakeaway = '',
    this.relatedQuizCategory = 'Mixed Ocean Quiz',
    this.sourceReference = 'NOAA / UNEP / WWF Malaysia',
  });

  factory LessonModel.fromMap(Map<String, dynamic> map, String id) {
    final rawSections = map['sections'];
    final parsedSections = <LessonSection>[];
    if (rawSections is List) {
      for (final s in rawSections) {
        if (s is Map) {
          parsedSections.add(
            LessonSection.fromMap(Map<String, dynamic>.from(s)),
          );
        }
      }
    }

    return LessonModel(
      id: id,
      title: map['title'] as String? ?? '',
      category: map['category'] as String? ?? 'Marine Ecosystems',
      duration: map['duration'] as String? ?? '5 min',
      difficulty: map['difficulty'] as String? ?? 'Beginner',
      points: (map['points'] as num?)?.toInt() ?? 10,
      imageUrl: map['imageUrl'] as String? ?? map['image'] as String? ?? '',
      description: map['description'] as String? ?? '',
      content: map['content'] as String? ?? '',
      sections: parsedSections,
      interestingFacts: List<String>.from(map['interestingFacts'] ?? const []),
      keyTakeaway: map['keyTakeaway'] as String? ?? '',
      relatedQuizCategory:
          map['relatedQuizCategory'] as String? ?? 'Mixed Ocean Quiz',
      sourceReference: map['sourceReference'] as String? ?? 'NOAA / UNEP',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'duration': duration,
      'difficulty': difficulty,
      'points': points,
      'imageUrl': imageUrl,
      'image': imageUrl,
      'description': description,
      'content': content,
      'sections': sections.map((s) => s.toMap()).toList(),
      'interestingFacts': interestingFacts,
      'keyTakeaway': keyTakeaway,
      'relatedQuizCategory': relatedQuizCategory,
      'sourceReference': sourceReference,
    };
  }
}
