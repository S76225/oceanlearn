import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a registered OceanLearn user stored in `users/{uid}`.
class UserModel {
  final String uid;
  final String name;
  final String email;
  final String photoUrl;
  final String role; // 'user' or 'admin'
  final bool showOnLeaderboard;
  final bool notificationsEnabled;
  final bool dailyReminderEnabled;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.photoUrl = '',
    this.role = 'user',
    this.showOnLeaderboard = true,
    this.notificationsEnabled = true,
    this.dailyReminderEnabled = true,
    this.createdAt,
    this.updatedAt,
  });

  bool get isAdmin => role.toLowerCase() == 'admin';

  String get firstName {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'Explorer';
    return trimmed.split(' ').first;
  }

  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    return UserModel(
      uid: map['uid'] as String? ?? id,
      name: map['name'] as String? ?? 'Ocean Explorer',
      email: map['email'] as String? ?? '',
      photoUrl: map['photoUrl'] as String? ?? '',
      role: map['role'] as String? ?? 'user',
      showOnLeaderboard: map['showOnLeaderboard'] as bool? ?? true,
      notificationsEnabled: map['notificationsEnabled'] as bool? ?? true,
      dailyReminderEnabled: map['dailyReminderEnabled'] as bool? ?? true,
      createdAt: _parseTimestamp(map['createdAt']),
      updatedAt: _parseTimestamp(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'photoUrl': photoUrl,
      'showOnLeaderboard': showOnLeaderboard,
      'notificationsEnabled': notificationsEnabled,
      'dailyReminderEnabled': dailyReminderEnabled,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  UserModel copyWith({
    String? name,
    String? photoUrl,
    bool? showOnLeaderboard,
    bool? notificationsEnabled,
    bool? dailyReminderEnabled,
  }) {
    return UserModel(
      uid: uid,
      name: name ?? this.name,
      email: email,
      photoUrl: photoUrl ?? this.photoUrl,
      role: role,
      showOnLeaderboard: showOnLeaderboard ?? this.showOnLeaderboard,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      dailyReminderEnabled: dailyReminderEnabled ?? this.dailyReminderEnabled,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

/// Public-only leaderboard document stored in `public_profiles/{uid}`.
/// Never contains email addresses or private account data.
class PublicProfileModel {
  final String uid;
  final String displayName;
  final String avatarUrl;
  final int totalPoints;
  final int weeklyPoints;
  final String level;
  final bool visible;

  const PublicProfileModel({
    required this.uid,
    required this.displayName,
    this.avatarUrl = '',
    this.totalPoints = 0,
    this.weeklyPoints = 0,
    this.level = 'Beginner',
    this.visible = true,
  });

  factory PublicProfileModel.fromMap(Map<String, dynamic> map, String id) {
    return PublicProfileModel(
      uid: map['uid'] as String? ?? id,
      displayName: map['displayName'] as String? ?? 'Ocean Explorer',
      avatarUrl: map['avatarUrl'] as String? ?? '',
      totalPoints: (map['totalPoints'] as num?)?.toInt() ?? 0,
      weeklyPoints: (map['weeklyPoints'] as num?)?.toInt() ?? 0,
      level: map['level'] as String? ?? 'Beginner',
      visible: map['visible'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'displayName': displayName,
      'avatarUrl': avatarUrl,
      'totalPoints': totalPoints,
      'weeklyPoints': weeklyPoints,
      'level': level,
      'visible': visible,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}

/// Tracks a user's learning progress stored in `user_progress/{uid}`.
class UserProgressModel {
  final String userId;
  final List<String> completedLessons;
  final List<String> completedActivities;
  final List<String> bookmarkedLessons;
  final List<String> favouriteSpecies;
  final Map<String, int> bestQuizScores; // key: "category__difficulty"
  final int totalPoints;
  final int weeklyPoints;
  final int highestScore;
  final int latestScore;
  final int totalQuizzes;
  final int totalQuizScoreSum;
  final int currentStreak;
  final int longestStreak;
  final String lastActiveDate; // yyyy-MM-dd
  final String lastOpenedLessonId;
  final Map<String, int> weeklyActivity; // yyyy-MM-dd -> actions/points

  const UserProgressModel({
    required this.userId,
    this.completedLessons = const [],
    this.completedActivities = const [],
    this.bookmarkedLessons = const [],
    this.favouriteSpecies = const [],
    this.bestQuizScores = const {},
    this.totalPoints = 0,
    this.weeklyPoints = 0,
    this.highestScore = 0,
    this.latestScore = 0,
    this.totalQuizzes = 0,
    this.totalQuizScoreSum = 0,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.lastActiveDate = '',
    this.lastOpenedLessonId = '',
    this.weeklyActivity = const {},
  });

  double get averageQuizScore {
    if (totalQuizzes == 0) return 0;
    return totalQuizScoreSum / totalQuizzes;
  }

  factory UserProgressModel.empty(String uid) => UserProgressModel(userId: uid);

  factory UserProgressModel.fromMap(Map<String, dynamic> map, String uid) {
    final rawBest = map['bestQuizScores'];
    final bestMap = <String, int>{};
    if (rawBest is Map) {
      rawBest.forEach((k, v) {
        if (v is num) bestMap[k.toString()] = v.toInt();
      });
    }

    final rawWeekly = map['weeklyActivity'];
    final weeklyMap = <String, int>{};
    if (rawWeekly is Map) {
      rawWeekly.forEach((k, v) {
        if (v is num) weeklyMap[k.toString()] = v.toInt();
      });
    }

    return UserProgressModel(
      userId: map['userId'] as String? ?? uid,
      completedLessons: List<String>.from(map['completedLessons'] ?? const []),
      completedActivities: List<String>.from(
        map['completedActivities'] ?? const [],
      ),
      bookmarkedLessons: List<String>.from(
        map['bookmarkedLessons'] ?? const [],
      ),
      favouriteSpecies: List<String>.from(map['favouriteSpecies'] ?? const []),
      bestQuizScores: bestMap,
      totalPoints: (map['totalPoints'] as num?)?.toInt() ?? 0,
      weeklyPoints: (map['weeklyPoints'] as num?)?.toInt() ?? 0,
      highestScore: (map['highestScore'] as num?)?.toInt() ?? 0,
      latestScore: (map['latestScore'] as num?)?.toInt() ?? 0,
      totalQuizzes: (map['totalQuizzes'] as num?)?.toInt() ?? 0,
      totalQuizScoreSum: (map['totalQuizScoreSum'] as num?)?.toInt() ?? 0,
      currentStreak: (map['currentStreak'] as num?)?.toInt() ?? 0,
      longestStreak: (map['longestStreak'] as num?)?.toInt() ?? 0,
      lastActiveDate: map['lastActiveDate'] as String? ?? '',
      lastOpenedLessonId: map['lastOpenedLessonId'] as String? ?? '',
      weeklyActivity: weeklyMap,
    );
  }
}

/// Real recorded eco-impact activity stored in `eco_impact`.
class EcoImpactModel {
  final String id;
  final String userId;
  final String
  type; // bottles_avoided, reusable_bags, beach_cleanup, waste_kg, water_saving
  final double quantity;
  final String unit;
  final String note;
  final bool
  verified; // clearly separates self-reported vs verified challenge data
  final DateTime recordedAt;

  const EcoImpactModel({
    required this.id,
    required this.userId,
    required this.type,
    required this.quantity,
    required this.unit,
    this.note = '',
    this.verified = false,
    required this.recordedAt,
  });

  String get displayLabel {
    switch (type) {
      case 'bottles_avoided':
        return 'Plastic Bottles Avoided';
      case 'reusable_bags':
        return 'Reusable Bags Used';
      case 'beach_cleanup':
        return 'Beach Cleanups Completed';
      case 'waste_kg':
        return 'Waste Collected';
      case 'water_saving':
        return 'Water-Saving Actions';
      default:
        return type;
    }
  }

  factory EcoImpactModel.fromMap(Map<String, dynamic> map, String id) {
    return EcoImpactModel(
      id: id,
      userId: map['userId'] as String? ?? '',
      type: map['type'] as String? ?? 'bottles_avoided',
      quantity: (map['quantity'] as num?)?.toDouble() ?? 0,
      unit: map['unit'] as String? ?? 'items',
      note: map['note'] as String? ?? '',
      verified: map['verified'] as bool? ?? false,
      recordedAt: _parseTimestamp(map['recordedAt']) ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'type': type,
      'quantity': quantity,
      'unit': unit,
      'note': note,
      'verified': verified,
      'recordedAt': FieldValue.serverTimestamp(),
    };
  }
}

/// In-app notification record stored in `notifications`.
class AppNotificationModel {
  final String id;
  final String userId;
  final String title;
  final String body;
  final String type; // achievement, challenge, aquarium, reminder, system
  final bool isRead;
  final DateTime createdAt;

  const AppNotificationModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    this.type = 'system',
    this.isRead = false,
    required this.createdAt,
  });

  factory AppNotificationModel.fromMap(Map<String, dynamic> map, String id) {
    return AppNotificationModel(
      id: id,
      userId: map['userId'] as String? ?? '',
      title: map['title'] as String? ?? 'OceanLearn Update',
      body: map['body'] as String? ?? '',
      type: map['type'] as String? ?? 'system',
      isRead: map['isRead'] as bool? ?? false,
      createdAt: _parseTimestamp(map['createdAt']) ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'title': title,
      'body': body,
      'type': type,
      'isRead': isRead,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}

DateTime? _parseTimestamp(dynamic value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is String) return DateTime.tryParse(value);
  return null;
}
