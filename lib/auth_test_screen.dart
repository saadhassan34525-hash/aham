import 'package:flutter/material.dart';
import 'services/user_service.dart';
import 'models/user.dart';

class AuthTestScreen extends StatefulWidget {
  const AuthTestScreen({super.key});

  @override
  State<AuthTestScreen> createState() => _AuthTestScreenState();
}

class _AuthTestScreenState extends State<AuthTestScreen> {
  final UserService _userService = UserService();
  List<User> _users = [];
  bool _isLoading = false;
  String _statusMessage = '';

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final users = await _userService.getAllUsers();
      setState(() {
        _users = users;
        _statusMessage = 'Loaded ${users.length} users';
      });
    } catch (e) {
      setState(() {
        _statusMessage = 'Error loading users: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _testRegistration() async {
    setState(() {
      _isLoading = true;
      _statusMessage = 'Testing registration...';
    });

    try {
      final result = await _userService.register(
        name: 'Test User',
        email: 'test${DateTime.now().millisecondsSinceEpoch}@example.com',
        password: 'password123',
        role: 'teacher',
      );

      setState(() {
        _statusMessage = result['success'] 
            ? 'Registration successful: ${result['message']}'
            : 'Registration failed: ${result['message']}';
      });

      if (result['success']) {
        await _loadUsers();
      }
    } catch (e) {
      setState(() {
        _statusMessage = 'Error during registration: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _testLogin() async {
    if (_users.isEmpty) {
      setState(() {
        _statusMessage = 'No users available for login test';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _statusMessage = 'Testing login...';
    });

    try {
      final testUser = _users.first;
      final result = await _userService.login(
        email: testUser.email,
        password: 'password123', // This might not work if password was hashed differently
      );

      setState(() {
        _statusMessage = result['success'] 
            ? 'Login successful: ${result['message']}'
            : 'Login failed: ${result['message']}';
      });
    } catch (e) {
      setState(() {
        _statusMessage = 'Error during login: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _getUserStats() async {
    setState(() {
      _isLoading = true;
      _statusMessage = 'Getting user statistics...';
    });

    try {
      final stats = await _userService.getUserStats();
      setState(() {
        _statusMessage = 'User stats: Total=${stats['total']}, Admin=${stats['admin']}, Teacher=${stats['teacher']}, Therapist=${stats['therapist']}, Parent=${stats['parent']}';
      });
    } catch (e) {
      setState(() {
        _statusMessage = 'Error getting stats: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Authentication Test'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Storage system indicator
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _userService.isBackendAvailable ? Colors.blue[100] : Colors.red[100],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _userService.isBackendAvailable ? Colors.blue : Colors.red,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _userService.isBackendAvailable ? Icons.cloud : Icons.error,
                    color: _userService.isBackendAvailable ? Colors.blue[800] : Colors.red[800],
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _userService.isBackendAvailable 
                        ? 'Backend Server Connected'
                        : 'Backend Server Not Available',
                    style: TextStyle(
                      color: _userService.isBackendAvailable ? Colors.blue[800] : Colors.red[800],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Status message
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _statusMessage.contains('Error') ? Colors.red[100] : Colors.green[100],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _statusMessage.contains('Error') ? Colors.red : Colors.green,
                ),
              ),
              child: Text(
                _statusMessage.isEmpty ? 'Ready for testing' : _statusMessage,
                style: TextStyle(
                  color: _statusMessage.contains('Error') ? Colors.red[800] : Colors.green[800],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Test buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _testRegistration,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Test Registration'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _testLogin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Test Login'),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 8),
            
            ElevatedButton(
              onPressed: _isLoading ? null : _getUserStats,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 48),
              ),
              child: const Text('Get User Statistics'),
            ),
            
            const SizedBox(height: 20),
            
            // Users list
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Users (${_users.length})',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: _isLoading ? null : _loadUsers,
                  child: const Text('Refresh'),
                ),
              ],
            ),
            
            const SizedBox(height: 8),
            
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _users.isEmpty
                      ? const Center(
                          child: Text(
                            'No users found',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey,
                            ),
                          ),
                        )
                      : ListView.builder(
                          itemCount: _users.length,
                          itemBuilder: (context, index) {
                            final user = _users[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: _getRoleColor(user.role),
                                  child: Text(
                                    user.name[0].toUpperCase(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                title: Text(user.name),
                                subtitle: Text('${user.email} • ${user.role}'),
                                trailing: Text(
                                  'ID: ${user.id.substring(0, 8)}...',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getRoleColor(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return Colors.red;
      case 'teacher':
        return Colors.blue;
      case 'therapist':
        return Colors.green;
      case 'parent':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }
} 