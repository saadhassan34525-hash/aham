import '../models/user.dart';
import 'dart:convert';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';

class LocalUserService {
  static const String _usersKey = 'local_users';
  static const String _currentUserKey = 'current_user';
  
  // Register a new user
  Future<Map<String, dynamic>> registerUser({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final usersJson = prefs.getStringList(_usersKey) ?? [];
      
      // Check if user already exists
      for (final userJson in usersJson) {
        final userData = json.decode(userJson);
        if (userData['email'] == email) {
          return {'success': false, 'message': 'User with this email already exists'};
        }
      }

      // Hash password
      final hashedPassword = _hashPassword(password);

      final userData = {
        'id': _generateUserId(),
        'name': name,
        'email': email,
        'password': hashedPassword,
        'role': role,
        'createdAt': DateTime.now().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      };

      usersJson.add(json.encode(userData));
      await prefs.setStringList(_usersKey, usersJson);
      
      print('User registered successfully with ID: ${userData['id']}');
      return {
        'success': true,
        'message': 'User registered successfully',
        'userId': userData['id'],
      };
    } catch (e) {
      print('Error registering user: $e');
      return {'success': false, 'message': 'Error registering user: $e'};
    }
  }

  // Authenticate user login
  Future<Map<String, dynamic>> authenticateUser({
    required String email,
    required String password,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final usersJson = prefs.getStringList(_usersKey) ?? [];
      
      for (final userJson in usersJson) {
        final userData = json.decode(userJson);
        if (userData['email'] == email) {
          // Verify password
          final hashedPassword = _hashPassword(password);
          if (userData['password'] == hashedPassword) {
            // Create user object without password
            final user = User(
              id: userData['id'],
              name: userData['name'],
              email: userData['email'],
              role: userData['role'],
              createdAt: DateTime.parse(userData['createdAt']),
            );

            print('User authenticated successfully: ${user.email}');
            return {
              'success': true,
              'message': 'Login successful',
              'user': user,
            };
          } else {
            return {'success': false, 'message': 'Invalid password'};
          }
        }
      }
      
      return {'success': false, 'message': 'User not found'};
    } catch (e) {
      print('Error authenticating user: $e');
      return {'success': false, 'message': 'Error during authentication: $e'};
    }
  }

  // Get all users
  Future<List<User>> getAllUsers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final usersJson = prefs.getStringList(_usersKey) ?? [];
      final users = <User>[];
      
      for (final userJson in usersJson) {
        final userData = json.decode(userJson);
        users.add(User(
          id: userData['id'],
          name: userData['name'],
          email: userData['email'],
          role: userData['role'],
          createdAt: DateTime.parse(userData['createdAt']),
        ));
      }
      
      return users;
    } catch (e) {
      print('Error getting all users: $e');
      return [];
    }
  }

  // Get users by role
  Future<List<User>> getUsersByRole(String role) async {
    try {
      final allUsers = await getAllUsers();
      return allUsers.where((user) => user.role == role).toList();
    } catch (e) {
      print('Error getting users by role: $e');
      return [];
    }
  }

  // Update user
  Future<bool> updateUser(User user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final usersJson = prefs.getStringList(_usersKey) ?? [];
      final updatedUsers = <String>[];
      
      for (final userJson in usersJson) {
        final userData = json.decode(userJson);
        if (userData['id'] == user.id) {
          // Update user data
          userData['name'] = user.name;
          userData['email'] = user.email;
          userData['role'] = user.role;
          userData['updatedAt'] = DateTime.now().toIso8601String();
        }
        updatedUsers.add(json.encode(userData));
      }
      
      await prefs.setStringList(_usersKey, updatedUsers);
      return true;
    } catch (e) {
      print('Error updating user: $e');
      return false;
    }
  }

  // Delete user
  Future<bool> deleteUser(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final usersJson = prefs.getStringList(_usersKey) ?? [];
      final updatedUsers = <String>[];
      
      for (final userJson in usersJson) {
        final userData = json.decode(userJson);
        if (userData['id'] != userId) {
          updatedUsers.add(userJson);
        }
      }
      
      await prefs.setStringList(_usersKey, updatedUsers);
      return true;
    } catch (e) {
      print('Error deleting user: $e');
      return false;
    }
  }

  // Get user statistics
  Future<Map<String, dynamic>> getUserStats() async {
    try {
      final users = await getAllUsers();
      final adminUsers = users.where((user) => user.role == 'admin').length;
      final teacherUsers = users.where((user) => user.role == 'teacher').length;
      final therapistUsers = users.where((user) => user.role == 'therapist').length;
      final parentUsers = users.where((user) => user.role == 'parent').length;

      return {
        'total': users.length,
        'admin': adminUsers,
        'teacher': teacherUsers,
        'therapist': therapistUsers,
        'parent': parentUsers,
      };
    } catch (e) {
      print('Error getting user stats: $e');
      return {};
    }
  }

  // Save current user
  Future<void> saveCurrentUser(User user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_currentUserKey, json.encode(user.toJson()));
    } catch (e) {
      print('Error saving current user: $e');
    }
  }

  // Get current user
  Future<User?> getCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString(_currentUserKey);
      if (userJson != null) {
        final userData = json.decode(userJson);
        return User.fromJson(userData);
      }
      return null;
    } catch (e) {
      print('Error getting current user: $e');
      return null;
    }
  }

  // Clear current user
  Future<void> clearCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_currentUserKey);
    } catch (e) {
      print('Error clearing current user: $e');
    }
  }

  // Helper method to hash password
  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final hash = base64.encode(bytes);
    return hash;
  }

  // Helper method to generate user ID
  String _generateUserId() {
    final random = Random();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final randomNum = random.nextInt(10000);
    return 'local_user_${timestamp}_$randomNum';
  }
} 