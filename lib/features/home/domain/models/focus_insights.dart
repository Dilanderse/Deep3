import 'package:intl/intl.dart';
import 'focus_day_record.dart';
import 'task_model.dart';

class FocusInsights {
  final int currentStreak;
  final int bestStreak;
  final double completionRate;
  final int weeklyFocusMinutes;
  final int totalCompletedTasks;
  final double velocityChange;
  final List<FocusWeekPoint> weeklyPoints;

  const FocusInsights({
    required this.currentStreak,
    required this.bestStreak,
    required this.completionRate,
    required this.weeklyFocusMinutes,
    required this.totalCompletedTasks,
    required this.velocityChange,
    required this.weeklyPoints,
  });

  factory FocusInsights.fromHistory(List<FocusDayRecord> history) {
    final sortedHistory = [...history]
      ..sort((left, right) => left.date.compareTo(right.date));
    final historyByDate = {
      for (final record in history) record.dateKey: record,
    };

    final totalTasks =
        history.fold<int>(0, (sum, record) => sum + record.totalCount);
    final totalCompleted =
        history.fold<int>(0, (sum, record) => sum + record.completedCount);
    final completionRate =
        totalTasks == 0 ? 0.0 : totalCompleted / totalTasks;

    final weeklyPoints = _buildWeeklyPoints(historyByDate);
    final weeklyFocusMinutes = weeklyPoints.fold<int>(
      0,
      (sum, point) => sum + point.focusMinutes,
    );

    final recentCompleted =
        weeklyPoints.fold<int>(0, (sum, point) => sum + point.completedCount);
    final previousCompleted = _buildPreviousWeekCompleted(historyByDate);
    final velocityChange = previousCompleted == 0
        ? (recentCompleted == 0 ? 0.0 : 1.0)
        : (recentCompleted - previousCompleted) / previousCompleted;

    return FocusInsights(
      currentStreak: _calculateCurrentStreak(historyByDate),
      bestStreak: _calculateBestStreak(sortedHistory),
      completionRate: completionRate,
      weeklyFocusMinutes: weeklyFocusMinutes,
      totalCompletedTasks: totalCompleted,
      velocityChange: velocityChange,
      weeklyPoints: weeklyPoints,
    );
  }

  static List<FocusWeekPoint> _buildWeeklyPoints(
    Map<String, FocusDayRecord> historyByDate,
  ) {
    final today = DateTime.now();
    return [
      for (var offset = 6; offset >= 0; offset--)
        _pointForDate(
          historyByDate,
          DateTime(today.year, today.month, today.day - offset),
        ),
    ];
  }

  static int _buildPreviousWeekCompleted(
    Map<String, FocusDayRecord> historyByDate,
  ) {
    final today = DateTime.now();
    var total = 0;
    for (var offset = 13; offset >= 7; offset--) {
      final date = DateTime(today.year, today.month, today.day - offset);
      final record = historyByDate[_dateKey(date)];
      total += record?.completedCount ?? 0;
    }
    return total;
  }

  static FocusWeekPoint _pointForDate(
    Map<String, FocusDayRecord> historyByDate,
    DateTime date,
  ) {
    final record = historyByDate[_dateKey(date)];
    final completedFocusMinutes = record == null
        ? 0
        : record.tasks
            .where((task) => task.status == TaskStatus.completed)
            .fold<int>(0, (sum, task) => sum + task.estimatedMinutes);
    return FocusWeekPoint(
      label: DateFormat('EEE').format(date).toUpperCase(),
      completedCount: record?.completedCount ?? 0,
      completionRatio: record?.completionRatio ?? 0.0,
      focusMinutes: completedFocusMinutes,
    );
  }

  static int _calculateCurrentStreak(
    Map<String, FocusDayRecord> historyByDate,
  ) {
    var cursor = DateTime.now();
    if (!_isSuccessful(historyByDate[_dateKey(cursor)])) {
      cursor = cursor.subtract(const Duration(days: 1));
    }

    var streak = 0;
    while (_isSuccessful(historyByDate[_dateKey(cursor)])) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  static int _calculateBestStreak(List<FocusDayRecord> sortedHistory) {
    if (sortedHistory.isEmpty) {
      return 0;
    }

    var best = 0;
    var current = 0;
    DateTime? previousDate;

    for (final record in sortedHistory) {
      if (!_isSuccessful(record)) {
        current = 0;
        previousDate = null;
        continue;
      }

      if (previousDate != null &&
          previousDate.difference(record.date).inDays == -1) {
        current++;
      } else {
        current = 1;
      }

      if (current > best) {
        best = current;
      }
      previousDate = record.date;
    }

    return best;
  }

  static bool _isSuccessful(FocusDayRecord? record) {
    return record != null && record.completedCount > 0;
  }

  static String _dateKey(DateTime date) {
    final value = DateTime(date.year, date.month, date.day);
    return value.toIso8601String().split('T').first;
  }
}

class FocusWeekPoint {
  final String label;
  final int completedCount;
  final double completionRatio;
  final int focusMinutes;

  const FocusWeekPoint({
    required this.label,
    required this.completedCount,
    required this.completionRatio,
    required this.focusMinutes,
  });
}
