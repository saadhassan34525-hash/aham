import '../models/user.dart';
import 'data_sync_service.dart';

class UserManagementService {
  static final UserManagementService _instance = UserManagementService._internal();
  factory UserManagementService() => _instance;
  UserManagementService._internal() {
    // Sample data removed
  }

  // In-memory storage for demo purposes
  final List<User> _users = [];

  void _addSampleData() {
    // No-op: dummy data removed
  }

  // Add a new user
  void addUser(User user) {
    _users.add(user);
    DataSyncService().enqueue('users', user.toJson(), action: 'create');
  }

  // Get all users
  List<User> getAllUsers() {
    return List.from(_users);
  }

  // Get users by role
  List<User> getUsersByRole(String role) {
    return _users.where((user) => user.role == role).toList();
  }

  // Get admin users
  List<User> getAdminUsers() {
    return getUsersByRole('admin');
  }

  // Get non-admin users (teachers, therapists, parents)
  List<User> getRegularUsers() {
    return _users.where((user) => user.role != 'admin').toList();
  }

  // Remove user by ID
  void removeUser(String userId) {
    _users.removeWhere((user) => user.id == userId);
    DataSyncService().enqueue('users', {'id': userId}, action: 'delete');
  }

  // Update user
  void updateUser(User updatedUser) {
    final index = _users.indexWhere((user) => user.id == updatedUser.id);
    if (index != -1) {
      _users[index] = updatedUser;
      DataSyncService().enqueue('users', updatedUser.toJson(), action: 'update');
    }
  }

  // Get user by ID
  User? getUserById(String userId) {
    try {
      return _users.firstWhere((user) => user.id == userId);
    } catch (e) {
      return null;
    }
  }

  // Clear all users (for testing)
  void clearAllUsers() {
    _users.clear();
  }

  // Get user count by role
  int getUserCountByRole(String role) {
    return _users.where((user) => user.role == role).length;
  }

  // Get total user count
  int getTotalUserCount() {
    return _users.length;
  }
} 