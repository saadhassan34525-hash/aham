import '../models/record.dart';
import 'data_sync_service.dart';

class RecordService {
  static final RecordService _instance = RecordService._internal();
  factory RecordService() => _instance;
  RecordService._internal();

  final List<RecordItem> _recentTasks = [];
  final List<Map<String, String>> _students = [];

  List<Map<String, String>> getStudents() {
    return List.from(_students);
  }

  List<RecordItem> getRecentTasks() {
    return List.from(_recentTasks);
  }

  void assignTask(RecordItem task) {
    _recentTasks.insert(0, task);
    DataSyncService().enqueue('tasks', task.toJson(), action: 'create');
  }

  void updateTask(RecordItem task) {
    final index = _recentTasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      _recentTasks[index] = task;
      DataSyncService().enqueue('tasks', task.toJson(), action: 'update');
    }
  }

  void deleteTask(String id) {
    _recentTasks.removeWhere((t) => t.id == id);
    DataSyncService().enqueue('tasks', {'id': id}, action: 'delete');
  }
} 