import 'package:mongo_dart/mongo_dart.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'mongodb_service.dart';
import 'dart:math';

class UserService {
  static final UserService _instance = UserService._internal();
  factory UserService() => _instance;
  UserService._internal();

  final MongoDBService _mongoService = MongoDBService();

  /// Register a new user
  Future<Map<String, dynamic>> registerUser({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    try {
      // Ensure MongoDB is connected
      if (!_mongoService.isConnected) {
        final connected = await _mongoService.initialize();
        if (!connected) {
          return {
            'success': false,
            'message': 'Database connection failed'
          };
        }
      }

      // Validate input data
      final validationResult = _validateUserData(name, email, password, role);
      if (!validationResult['valid']) {
        return {
          'success': false,
          'message': validationResult['message']
        };
      }

      // Check if user already exists
      final existingUser = await _mongoService.usersCollection!
          .findOne(where.eq('email', email.toLowerCase()));
      
      if (existingUser != null) {
        return {
          'success': false,
          'message': 'User with this email already exists'
        };
      }

      // Hash password securely
      final hashedPassword = _hashPassword(password);

      // Create user document
      final userData = {
        'id': _generateUserId(),
        'name': name.trim(),
        'email': email.toLowerCase().trim(),
        'password': hashedPassword,
        'role': role.toLowerCase(),
        'createdAt': DateTime.now(),
        'updatedAt': DateTime.now(),
        'isActive': true,
        'lastLoginAt': null,
        'loginCount': 0,
      };

      // Insert user into database
      final result = await _mongoService.usersCollection!.insertOne(userData);
      
      if (result.isSuccess) {
        // Log the operation
        await _mongoService.logOperation('user_registered', {
          'userId': userData['id'],
          'email': userData['email'],
          'role': userData['role'],
        });

        // Return success response without password
        final userResponse = Map<String, dynamic>.from(userData);
        userResponse.remove('password');
        userResponse['createdAt'] = (userData['createdAt'] as DateTime).toIso8601String();
        userResponse['updatedAt'] = (userData['updatedAt'] as DateTime).toIso8601String();

        return {
          'success': true,
          'message': 'User registered successfully',
          'userId': userData['id'],
          'user': userResponse,
        };
      } else {
        return {
          'success': false,
          'message': 'Failed to register user'
        };
      }
    } catch (e) {
      print('Error registering user: $e');
      return {
        'success': false,
        'message': 'Internal server error during registration'
      };
    }
  }

  /// Authenticate user login
  Future<Map<String, dynamic>> loginUser({
    required String email,
    required String password,
  }) async {
    try {
      // Ensure MongoDB is connected
      if (!_mongoService.isConnected) {
        final connected = await _mongoService.initialize();
        if (!connected) {
          return {
            'success': false,
            'message': 'Database connection failed'
          };
        }
      }

      // Validate input
      if (email.isEmpty || password.isEmpty) {
        return {
          'success': false,
          'message': 'Email and password are required'
        };
      }

      // Find user by email
      final userDoc = await _mongoService.usersCollection!
          .findOne(where.eq('email', email.toLowerCase()));
      
      if (userDoc == null) {
        return {
          'success': false,
          'message': 'User not found'
        };
      }

      // Check if user is active
      if (userDoc['isActive'] == false) {
        return {
          'success': false,
          'message': 'Account is deactivated'
        };
      }

      // Verify password
      final hashedPassword = _hashPassword(password);
      if (userDoc['password'] != hashedPassword) {
        return {
          'success': false,
          'message': 'Invalid password'
        };
      }

      // Update last login and login count
      await _mongoService.usersCollection!.updateOne(
        where.eq('id', userDoc['id']),
        modify
          .set('lastLoginAt', DateTime.now())
          .set('loginCount', (userDoc['loginCount'] ?? 0) + 1)
          .set('updatedAt', DateTime.now()),
      );

      // Log the operation
      await _mongoService.logOperation('user_login', {
        'userId': userDoc['id'],
        'email': userDoc['email'],
        'role': userDoc['role'],
      });

      // Create user response without password
      final userResponse = {
        'id': userDoc['id'],
        'name': userDoc['name'],
        'email': userDoc['email'],
        'role': userDoc['role'],
        'createdAt': (userDoc['createdAt'] as DateTime).toIso8601String(),
        'updatedAt': (userDoc['updatedAt'] as DateTime).toIso8601String(),
        'lastLoginAt': userDoc['lastLoginAt']?.toIso8601String(),
        'loginCount': userDoc['loginCount'] ?? 0,
      };

      return {
        'success': true,
        'message': 'Login successful',
        'user': userResponse,
      };
    } catch (e) {
      print('Error during login: $e');
      return {
        'success': false,
        'message': 'Internal server error during login'
      };
    }
  }

  /// Get all users (for admin purposes)
  Future<List<Map<String, dynamic>>> getAllUsers() async {
    try {
      if (!_mongoService.isConnected) {
        final connected = await _mongoService.initialize();
        if (!connected) return [];
      }

      final cursor = await _mongoService.usersCollection!.find();
      final users = <Map<String, dynamic>>[];
      
      await for (final doc in cursor) {
        final user = Map<String, dynamic>.from(doc);
        user.remove('password'); // Remove password for security
        user['createdAt'] = (doc['createdAt'] as DateTime).toIso8601String();
        user['updatedAt'] = (doc['updatedAt'] as DateTime).toIso8601String();
        user['lastLoginAt'] = doc['lastLoginAt']?.toIso8601String();
        users.add(user);
      }
      
      return users;
    } catch (e) {
      print('Error getting all users: $e');
      return [];
    }
  }

  /// Get user statistics
  Future<Map<String, dynamic>> getUserStats() async {
    try {
      if (!_mongoService.isConnected) {
        final connected = await _mongoService.initialize();
        if (!connected) return {};
      }

      final totalUsers = await _mongoService.usersCollection!.count();
      final adminUsers = await _mongoService.usersCollection!.count(where.eq('role', 'admin'));
      final teacherUsers = await _mongoService.usersCollection!.count(where.eq('role', 'teacher'));
      final therapistUsers = await _mongoService.usersCollection!.count(where.eq('role', 'therapist'));
      final parentUsers = await _mongoService.usersCollection!.count(where.eq('role', 'parent'));
      final activeUsers = await _mongoService.usersCollection!.count(where.eq('isActive', true));

      return {
        'total': totalUsers,
        'admin': adminUsers,
        'teacher': teacherUsers,
        'therapist': therapistUsers,
        'parent': parentUsers,
        'active': activeUsers,
        'inactive': totalUsers - activeUsers,
      };
    } catch (e) {
      print('Error getting user stats: $e');
      return {};
    }
  }

  /// Update user profile
  Future<Map<String, dynamic>> updateUser({
    required String userId,
    String? name,
    String? role,
    bool? isActive,
  }) async {
    try {
      if (!_mongoService.isConnected) {
        final connected = await _mongoService.initialize();
        if (!connected) {
          return {
            'success': false,
            'message': 'Database connection failed'
          };
        }
      }

      // Build update operations
      final updateOperations = <String, dynamic>{
        'updatedAt': DateTime.now(),
      };

      if (name != null) updateOperations['name'] = name.trim();
      if (role != null) updateOperations['role'] = role.toLowerCase();
      if (isActive != null) updateOperations['isActive'] = isActive;

      // Create modifier with individual set operations
      var modifier = modify.set('updatedAt', DateTime.now());
      if (name != null) modifier = modifier.set('name', name.trim());
      if (role != null) modifier = modifier.set('role', role.toLowerCase());
      if (isActive != null) modifier = modifier.set('isActive', isActive);

      final result = await _mongoService.usersCollection!.updateOne(
        where.eq('id', userId),
        modifier,
      );

      if (result.isSuccess) {
        await _mongoService.logOperation('user_updated', {
          'userId': userId,
          'updatedFields': updateOperations.keys.toList(),
        });

        return {
          'success': true,
          'message': 'User updated successfully',
        };
      } else {
        return {
          'success': false,
          'message': 'Failed to update user',
        };
      }
    } catch (e) {
      print('Error updating user: $e');
      return {
        'success': false,
        'message': 'Internal server error during update',
      };
    }
  }

  /// Delete user (soft delete)
  Future<Map<String, dynamic>> deleteUser(String userId) async {
    try {
      if (!_mongoService.isConnected) {
        final connected = await _mongoService.initialize();
        if (!connected) {
          return {
            'success': false,
            'message': 'Database connection failed'
          };
        }
      }

      final result = await _mongoService.usersCollection!.updateOne(
        where.eq('id', userId),
        modify
          .set('isActive', false)
          .set('deletedAt', DateTime.now())
          .set('updatedAt', DateTime.now()),
      );

      if (result.isSuccess) {
        await _mongoService.logOperation('user_deleted', {
          'userId': userId,
        });

        return {
          'success': true,
          'message': 'User deleted successfully',
        };
      } else {
        return {
          'success': false,
          'message': 'Failed to delete user',
        };
      }
    } catch (e) {
      print('Error deleting user: $e');
      return {
        'success': false,
        'message': 'Internal server error during deletion',
      };
    }
  }

  /// Validate user data
  Map<String, dynamic> _validateUserData(String name, String email, String password, String role) {
    if (name.trim().isEmpty) {
      return {'valid': false, 'message': 'Name is required'};
    }

    if (name.trim().length < 2) {
      return {'valid': false, 'message': 'Name must be at least 2 characters long'};
    }

    if (email.trim().isEmpty) {
      return {'valid': false, 'message': 'Email is required'};
    }

    // Basic email validation
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(email.trim())) {
      return {'valid': false, 'message': 'Invalid email format'};
    }

    if (password.isEmpty) {
      return {'valid': false, 'message': 'Password is required'};
    }

    if (password.length < 6) {
      return {'valid': false, 'message': 'Password must be at least 6 characters long'};
    }

    final validRoles = ['admin', 'teacher', 'therapist', 'parent'];
    if (!validRoles.contains(role.toLowerCase())) {
      return {'valid': false, 'message': 'Invalid role. Must be one of: ${validRoles.join(', ')}'};
    }

    return {'valid': true, 'message': 'Validation passed'};
  }

  /// Hash password securely
  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final hash = sha256.convert(bytes);
    return hash.toString();
  }

  /// Generate unique user ID
  String _generateUserId() {
    final random = Random();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final randomNum = random.nextInt(10000);
    return 'user_${timestamp}_$randomNum';
  }

  /// Get database connection status
  Future<bool> checkDatabaseConnection() async {
    return _mongoService.isConnected || await _mongoService.initialize();
  }

  /// Get database statistics
  Future<Map<String, dynamic>> getDatabaseStats() async {
    return await _mongoService.getDatabaseStats();
  }
} 