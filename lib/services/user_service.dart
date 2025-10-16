import '../models/user.dart';
import 'api_service.dart';

class UserService {
  static final UserService _instance = UserService._internal();
  factory UserService() => _instance;
  UserService._internal();

  User? _currentUser;
  bool _isInitialized = false;

  // Initialize the service
  Future<bool> initialize() async {
    if (!_isInitialized) {
      // Check if backend server is available
      final isHealthy = await ApiService.checkServerHealth();
      if (isHealthy) {
        print('Backend server is available');
        _isInitialized = true;
        return true;
      } else {
        print('Backend server is not available');
        _isInitialized = false;
        return false;
      }
    }
    return _isInitialized;
  }

  // Get current user
  User? get currentUser => _currentUser;

  // Check if user is logged in
  bool get isLoggedIn => _currentUser != null;

  // Check if backend is available
  bool get isBackendAvailable => _isInitialized;

  // Set current user (for internal use)
  void setCurrentUser(User user) {
    _currentUser = user;
  }

  // Clear current user (logout)
  void clear() {
    _currentUser = null;
  }

  // Login user
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    if (!_isInitialized) {
      final initialized = await initialize();
      if (!initialized) {
        return {'success': false, 'message': 'Backend server not available'};
      }
    }

    final result = await ApiService.loginUser(
      email: email,
      password: password,
    );

    if (result['success']) {
      setCurrentUser(result['user']);
    }

    return result;
  }

  // Register new user
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    if (!_isInitialized) {
      final initialized = await initialize();
      if (!initialized) {
        return {'success': false, 'message': 'Backend server not available'};
      }
    }

    return await ApiService.registerUser(
      name: name,
      email: email,
      password: password,
      role: role,
    );
  }

  // Get all users
  Future<List<User>> getAllUsers() async {
    if (!_isInitialized) {
      final initialized = await initialize();
      if (!initialized) {
        return [];
      }
    }
    
    return await ApiService.getAllUsers();
  }

  // Get user statistics
  Future<Map<String, dynamic>> getUserStats() async {
    if (!_isInitialized) {
      final initialized = await initialize();
      if (!initialized) {
        return {};
      }
    }
    
    return await ApiService.getUserStats();
  }

  // Check server health
  Future<bool> checkServerHealth() async {
    return await ApiService.checkServerHealth();
  }
} 