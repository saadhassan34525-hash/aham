import 'dart:io';
import 'dart:convert';
import 'dart:math';

class StandaloneAuthServer {
  HttpServer? _server;
  final int port;
  
  // In-memory storage (for demo purposes)
  final Map<String, Map<String, dynamic>> _users = {};
  final Map<String, String> _passwords = {};

  StandaloneAuthServer({this.port = 8080});

  void _handleRequest(HttpRequest request) async {
    // Set CORS headers
    request.response.headers.add('Access-Control-Allow-Origin', '*');
    request.response.headers.add('Access-Control-Allow-Methods', 'GET, POST, PUT, DELETE, OPTIONS');
    request.response.headers.add('Access-Control-Allow-Headers', 'Content-Type');

    // Handle preflight requests
    if (request.method == 'OPTIONS') {
      request.response.statusCode = 200;
      await request.response.close();
      return;
    }

    try {
      final path = request.uri.path;
      final method = request.method;

      print('${method} ${path}');

      switch ('$method $path') {
        case 'GET /health':
          await _handleHealth(request);
          break;
        case 'POST /auth/register':
          await _handleRegister(request);
          break;
        case 'POST /auth/login':
          await _handleLogin(request);
          break;
        case 'GET /users':
          await _handleGetUsers(request);
          break;
        case 'GET /users/stats':
          await _handleGetStats(request);
          break;
        default:
          await _handleNotFound(request);
      }
    } catch (e) {
      print('Error handling request: $e');
      await _handleError(request, e.toString());
    }
  }

  Future<void> _handleHealth(HttpRequest request) async {
    final response = {
      'status': 'ok',
      'timestamp': DateTime.now().toIso8601String(),
      'message': 'Standalone server is running with local storage'
    };
    await _sendJsonResponse(request.response, 200, response);
  }

  Future<void> _handleRegister(HttpRequest request) async {
    final body = await request.transform(utf8.decoder).join();
    final data = json.decode(body) as Map<String, dynamic>;

    final name = data['name'] as String?;
    final email = data['email'] as String?;
    final password = data['password'] as String?;
    final role = data['role'] as String?;

    if (name == null || email == null || password == null || role == null) {
      await _sendJsonResponse(request.response, 400, {
        'success': false,
        'message': 'Missing required fields'
      });
      return;
    }

    // Check if user already exists
    if (_users.containsKey(email)) {
      await _sendJsonResponse(request.response, 400, {
        'success': false,
        'message': 'User with this email already exists'
      });
      return;
    }

    // Hash password (simple hash for demo)
    final hashedPassword = _hashPassword(password);

    final userId = _generateUserId();
    final userData = {
      'id': userId,
      'name': name,
      'email': email,
      'role': role,
      'createdAt': DateTime.now().toIso8601String(),
      'updatedAt': DateTime.now().toIso8601String(),
    };

    // Store user data
    _users[email] = userData;
    _passwords[email] = hashedPassword;
    
    print('User registered: $email');

    await _sendJsonResponse(request.response, 201, {
      'success': true,
      'message': 'User registered successfully',
      'userId': userId
    });
  }

  Future<void> _handleLogin(HttpRequest request) async {
    final body = await request.transform(utf8.decoder).join();
    final data = json.decode(body) as Map<String, dynamic>;

    final email = data['email'] as String?;
    final password = data['password'] as String?;

    if (email == null || password == null) {
      await _sendJsonResponse(request.response, 400, {
        'success': false,
        'message': 'Missing email or password'
      });
      return;
    }

    // Check if user exists
    if (!_users.containsKey(email)) {
      await _sendJsonResponse(request.response, 401, {
        'success': false,
        'message': 'User not found'
      });
      return;
    }

    // Verify password
    final hashedPassword = _hashPassword(password);
    if (_passwords[email] != hashedPassword) {
      await _sendJsonResponse(request.response, 401, {
        'success': false,
        'message': 'Invalid password'
      });
      return;
    }

    // Get user data without password
    final userData = Map<String, dynamic>.from(_users[email]!);
    
    print('User logged in: $email');

    await _sendJsonResponse(request.response, 200, {
      'success': true,
      'message': 'Login successful',
      'user': userData
    });
  }

  Future<void> _handleGetUsers(HttpRequest request) async {
    final users = _users.values.toList();
    
    await _sendJsonResponse(request.response, 200, {
      'success': true,
      'users': users
    });
  }

  Future<void> _handleGetStats(HttpRequest request) async {
    final totalUsers = _users.length;
    final adminUsers = _users.values.where((user) => user['role'] == 'admin').length;
    final teacherUsers = _users.values.where((user) => user['role'] == 'teacher').length;
    final therapistUsers = _users.values.where((user) => user['role'] == 'therapist').length;
    final parentUsers = _users.values.where((user) => user['role'] == 'parent').length;

    await _sendJsonResponse(request.response, 200, {
      'success': true,
      'stats': {
        'total': totalUsers,
        'admin': adminUsers,
        'teacher': teacherUsers,
        'therapist': therapistUsers,
        'parent': parentUsers,
      }
    });
  }

  Future<void> _handleNotFound(HttpRequest request) async {
    await _sendJsonResponse(request.response, 404, {
      'success': false,
      'message': 'Endpoint not found'
    });
  }

  Future<void> _handleError(HttpRequest request, String error) async {
    await _sendJsonResponse(request.response, 500, {
      'success': false,
      'message': 'Internal server error: $error'
    });
  }

  Future<void> _sendJsonResponse(HttpResponse response, int statusCode, Map<String, dynamic> data) async {
    response.statusCode = statusCode;
    response.headers.contentType = ContentType.json;
    response.write(json.encode(data));
    await response.close();
  }

  Future<void> start() async {
    _server = await HttpServer.bind('localhost', port);
    print('🚀 Standalone Auth server running on http://localhost:$port');
    print('📋 Available endpoints:');
    print('  GET  /health');
    print('  POST /auth/register');
    print('  POST /auth/login');
    print('  GET  /users');
    print('  GET  /users/stats');
    print('');
    print('💾 Note: This server uses local storage (no database required)');
    print('⚠️  Data will be lost when server restarts');
    print('');
    print('✅ Server is ready to accept connections!');
    
    await for (final request in _server!) {
      _handleRequest(request);
    }
  }

  Future<void> stop() async {
    await _server?.close();
  }

  String _hashPassword(String password) {
    // Simple hash for demo purposes
    final bytes = utf8.encode(password);
    final hash = base64.encode(bytes);
    return hash;
  }

  String _generateUserId() {
    final random = Random();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final randomNum = random.nextInt(10000);
    return 'user_${timestamp}_$randomNum';
  }
}

void main() async {
  final server = StandaloneAuthServer(port: 8080);
  
  try {
    await server.start();
  } catch (e) {
    print('❌ Failed to start server: $e');
    exit(1);
  }
} 