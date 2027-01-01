import 'package:intl/intl.dart';

/// Date formatting and reliable streak calculation helpers.
class OceanDateUtils {
  OceanDateUtils._();

  static final DateFormat _dayKeyFormat = DateFormat('yyyy-MM-dd');
  static final DateFormat _displayDate = DateFormat('d MMM yyyy');
  static final DateFormat _displayDateTime = DateFormat('d MMM yyyy, h:mm a');
  static final DateFormat _shortDay = DateFormat('E');

  static String dayKey(DateTime date) => _dayKeyFormat.format(date);

  static String formatDate(DateTime date) => _displayDate.format(date);

  static String formatDateTime(DateTime date) => _displayDateTime.format(date);

  static String shortDayLabel(DateTime date) => _shortDay.format(date);

  /// Calculates the updated daily streak based on the previous active date key.
  static ({int streak, String todayKey}) computeStreak({
    required int currentStreak,
    required String lastActiveDate,
    DateTime? now,
  }) {
    final today = now ?? DateTime.now();
    final todayStr = dayKey(today);
    if (lastActiveDate == todayStr) {
      return (
        streak: currentStreak > 0 ? currentStreak : 1,
        todayKey: todayStr,
      );
    }

    final yesterdayStr = dayKey(today.subtract(const Duration(days: 1)));
    if (lastActiveDate == yesterdayStr) {
      return (streak: currentStreak + 1, todayKey: todayStr);
    }

    return (streak: 1, todayKey: todayStr);
  }

  /// Returns the past 7 calendar day keys ordered oldest -> today.
  static List<DateTime> last7Days([DateTime? now]) {
    final today = now ?? DateTime.now();
    return List.generate(
      7,
      (i) => DateTime(
        today.year,
        today.month,
        today.day,
      ).subtract(Duration(days: 6 - i)),
    );
  }

  static String relativeTime(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return formatDate(date);
  }
}

/// Reusable Flutter form validators.
class OceanValidators {
  OceanValidators._();

  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$',
  );

  static String? requiredName(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Please enter your full name.';
    if (v.length < 2) return 'Name must be at least 2 characters.';
    return null;
  }

  static String? email(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Please enter your email address.';
    if (!_emailRegex.hasMatch(v)) return 'Please enter a valid email address.';
    return null;
  }

  static String? password(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Please enter a password.';
    if (v.length < 6) return 'Password must be at least 6 characters.';
    return null;
  }

  static String? strongPassword(String? value) {
    final v = value ?? '';
    if (v.length < 8) return 'Use at least 8 characters.';
    if (!RegExp(r'[A-Za-z]').hasMatch(v) || !RegExp(r'\d').hasMatch(v)) {
      return 'Include both letters and numbers.';
    }
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password.';
    }
    if (value != original) return 'Passwords do not match.';
    return null;
  }

  static String? nonEmpty(String? value, String fieldName) {
    if ((value ?? '').trim().isEmpty) return 'Please enter $fieldName.';
    return null;
  }

  static String? positiveNumber(String? value) {
    final parsed = double.tryParse((value ?? '').trim());
    if (parsed == null || parsed <= 0) {
      return 'Enter a number greater than 0.';
    }
    return null;
  }
}
