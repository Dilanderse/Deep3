import '../../../../core/constants/app_constants.dart';
import 'task_model.dart';

class FocusDayRecord {
  final String dateKey;
  final List<TaskModel> tasks;
  final DateTime updatedAt;

  const FocusDayRecord({
    required this.dateKey,
    required this.tasks,
    required this.updatedAt,
  });

  DateTime get date => DateTime.parse(dateKey);
  int get completedCount =>
      tasks.where((task) => task.status == TaskStatus.completed).length;
  int get totalCount => tasks.length;
  int get totalEstimatedMinutes =>
      tasks.fold(0, (sum, task) => sum + task.estimatedMinutes);
  bool get isPerfectDay =>
      totalCount == AppConstants.maxTasksPerDay &&
      completedCount == AppConstants.maxTasksPerDay;
  double get completionRatio =>
      totalCount == 0 ? 0 : completedCount / totalCount;

  Map<String, dynamic> toJson() {
    return {
      'dateKey': dateKey,
      'updatedAt': updatedAt.toIso8601String(),
      'tasks': tasks.map((task) => task.toJson()).toList(),
    };
  }

  factory FocusDayRecord.fromJson(Map<String, dynamic> json) {
    final rawTasks = (json['tasks'] as List<dynamic>? ?? const []);
    return FocusDayRecord(
      dateKey: json['dateKey'],
      updatedAt: DateTime.parse(json['updatedAt']),
      tasks: rawTasks
          .map((item) => TaskModel.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}
