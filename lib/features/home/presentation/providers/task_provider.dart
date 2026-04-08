import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../domain/models/focus_day_record.dart';
import '../../domain/models/focus_insights.dart';
import '../../domain/models/task_model.dart';
import '../../../../core/constants/app_constants.dart';

final taskProvider = StateNotifierProvider<TaskNotifier, TaskState>((ref) {
  return TaskNotifier();
});

final focusInsightsProvider = Provider<FocusInsights>((ref) {
  final taskState = ref.watch(taskProvider);
  return FocusInsights.fromHistory(taskState.history);
});

class TaskState {
  final List<TaskModel> tasks;
  final List<FocusDayRecord> history;
  final bool loaded;

  const TaskState({
    this.tasks = const [],
    this.history = const [],
    this.loaded = false,
  });

  TaskState copyWith({
    List<TaskModel>? tasks,
    List<FocusDayRecord>? history,
    bool? loaded,
  }) {
    return TaskState(
      tasks: tasks ?? this.tasks,
      history: history ?? this.history,
      loaded: loaded ?? this.loaded,
    );
  }
}

class TaskNotifier extends StateNotifier<TaskState> {
  static const _tasksKey = 'tasks';
  static const _historyKey = 'focus_history_v1';
  static const _taskDateKey = 'focus_active_day_v1';

  TaskNotifier() : super(const TaskState()) {
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final todayKey = _todayKey;
    final storedDateKey = prefs.getString(_taskDateKey) ?? todayKey;
    final storedTasks = _decodeTasks(prefs.getString(_tasksKey));
    var history = _decodeHistory(prefs.getString(_historyKey));

    if (storedDateKey != todayKey && storedTasks.isNotEmpty) {
      history = _upsertHistoryRecord(
        history,
        dateKey: storedDateKey,
        tasks: storedTasks,
      );
    }

    final activeTasks = storedDateKey == todayKey ? storedTasks : <TaskModel>[];
    history = _upsertHistoryRecord(
      history,
      dateKey: todayKey,
      tasks: activeTasks,
    );

    state = TaskState(
      tasks: activeTasks,
      history: history,
      loaded: true,
    );
    await _saveState();
  }

  Future<void> _saveState() async {
    final prefs = await SharedPreferences.getInstance();
    final encodedTasks =
        jsonEncode(state.tasks.map((task) => task.toJson()).toList());
    final encodedHistory =
        jsonEncode(state.history.map((record) => record.toJson()).toList());
    await prefs.setString(_tasksKey, encodedTasks);
    await prefs.setString(_historyKey, encodedHistory);
    await prefs.setString(_taskDateKey, _todayKey);
  }

  bool addTask(
    String title, {
    TaskStatus status = TaskStatus.pending,
    int estimatedMinutes = AppConstants.defaultFocusMinutes,
  }) {
    if (state.tasks.length >= AppConstants.maxTasksPerDay) {
      return false;
    }
    final newTask = TaskModel(
      id: DateTime.now().toIso8601String(),
      title: title,
      status: status,
      createdAt: DateTime.now(),
      estimatedMinutes: estimatedMinutes,
    );
    _setTasks([...state.tasks, newTask]);
    return true;
  }

  void updateTaskStatus(String id, TaskStatus status) {
    _setTasks([
      for (final task in state.tasks)
        if (task.id == id) task.copyWith(status: status) else task,
    ]);
  }

  void removeTask(String id) {
    _setTasks(state.tasks.where((task) => task.id != id).toList());
  }

  void _setTasks(List<TaskModel> tasks) {
    final history = _upsertHistoryRecord(
      state.history,
      dateKey: _todayKey,
      tasks: tasks,
    );
    state = state.copyWith(
      tasks: tasks,
      history: history,
      loaded: true,
    );
    _saveState();
  }

  List<TaskModel> _decodeTasks(String? raw) {
    if (raw == null || raw.isEmpty) {
      return const [];
    }
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => TaskModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  List<FocusDayRecord> _decodeHistory(String? raw) {
    if (raw == null || raw.isEmpty) {
      return const [];
    }
    final decoded = jsonDecode(raw) as List<dynamic>;
    final history = decoded
        .map((item) => FocusDayRecord.fromJson(item as Map<String, dynamic>))
        .toList();
    history.sort((left, right) => right.date.compareTo(left.date));
    return history;
  }

  List<FocusDayRecord> _upsertHistoryRecord(
    List<FocusDayRecord> history, {
    required String dateKey,
    required List<TaskModel> tasks,
  }) {
    final nextHistory =
        history.where((record) => record.dateKey != dateKey).toList();
    if (tasks.isNotEmpty) {
      nextHistory.add(
        FocusDayRecord(
          dateKey: dateKey,
          tasks: tasks,
          updatedAt: DateTime.now(),
        ),
      );
    }
    nextHistory.sort((left, right) => right.date.compareTo(left.date));
    return nextHistory;
  }

  String get _todayKey => DateTime.now().toIso8601String().split('T').first;
}
