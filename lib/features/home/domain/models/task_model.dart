enum TaskStatus {
  pending,
  active,
  completed,
}

class TaskModel {
  final String id;
  final String title;
  final TaskStatus status;
  final DateTime createdAt;
  final int estimatedMinutes;

  TaskModel({
    required this.id,
    required this.title,
    this.status = TaskStatus.pending,
    required this.createdAt,
    this.estimatedMinutes = 45,
  });

  TaskModel copyWith({
    String? id,
    String? title,
    TaskStatus? status,
    DateTime? createdAt,
    int? estimatedMinutes,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'status': status.index,
      'createdAt': createdAt.toIso8601String(),
      'estimatedMinutes': estimatedMinutes,
    };
  }

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id'],
      title: json['title'],
      status: TaskStatus.values[json['status']],
      createdAt: DateTime.parse(json['createdAt']),
      estimatedMinutes: json['estimatedMinutes'] ?? 45,
    );
  }
}
