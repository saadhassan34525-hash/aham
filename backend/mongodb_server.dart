import 'dart:io';
import 'dart:convert';
import 'services/user_service.dart';
import 'services/mongodb_service.dart';

class MongoDBAuthServer {
  HttpServer? _server;
  final int port;
  final UserService _userService = UserService();
  final MongoDBService _mongoService = MongoDBService();

  MongoDBAuthServer({this.port = 8080});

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

      print('$method $path');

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
        case 'GET /database/stats':
          await _handleDatabaseStats(request);
          break;
        case 'PUT /users/update':
          await _handleUpdateUser(request);
          break;
        case 'DELETE /users/delete':
          await _handleDeleteUser(request);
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
    final dbConnected = await _userService.checkDatabaseConnection();
    final response = {
      'status': 'ok',
      'timestamp': DateTime.now().toIso8601String(),
      'message': 'MongoDB Auth server is running',
      'database': {
        'connected': dbConnected,
        'status': dbConnected ? 'healthy' : 'disconnected',
      }
    };
    await _sendJsonResponse(request.response, 200, response);
  }

  Future<void> _handleRegister(HttpRequest request) async {
    final body = await request.cast<List<int>>().transform(utf8.decoder).join();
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

    final result = await _userService.registerUser(
      name: name,
      email: email,
      password: password,
      role: role,
    );

    final statusCode = result['success'] ? 201 : 400;
    await _sendJsonResponse(request.response, statusCode, result);
  }

  Future<void> _handleLogin(HttpRequest request) async {
    final body = await request.cast<List<int>>().transform(utf8.decoder).join();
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

    final result = await _userService.loginUser(
      email: email,
      password: password,
    );

    final statusCode = result['success'] ? 200 : 401;
    await _sendJsonResponse(request.response, statusCode, result);
  }

  Future<void> _handleGetUsers(HttpRequest request) async {
    final users = await _userService.getAllUsers();

    await _sendJsonResponse(request.response, 200, {
      'success': true,
      'users': users,
      'count': users.length,
    });
  }

  Future<void> _handleGetStats(HttpRequest request) async {
    final stats = await _userService.getUserStats();

    await _sendJsonResponse(request.response, 200, {
      'success': true,
      'stats': stats,
    });
  }

  Future<void> _handleDatabaseStats(HttpRequest request) async {
    final dbStats = await _userService.getDatabaseStats();

    await _sendJsonResponse(request.response, 200, {
      'success': true,
      'database': dbStats,
    });
  }

  Future<void> _handleUpdateUser(HttpRequest request) async {
    final body = await request.cast<List<int>>().transform(utf8.decoder).join();
    final data = json.decode(body) as Map<String, dynamic>;

    final userId = data['userId'] as String?;
    final name = data['name'] as String?;
    final role = data['role'] as String?;
    final isActive = data['isActive'] as bool?;

    if (userId == null) {
      await _sendJsonResponse(request.response, 400, {
        'success': false,
        'message': 'User ID is required'
      });
      return;
    }

    final result = await _userService.updateUser(
      userId: userId,
      name: name,
      role: role,
      isActive: isActive,
    );

    final statusCode = result['success'] ? 200 : 400;
    await _sendJsonResponse(request.response, statusCode, result);
  }

  Future<void> _handleDeleteUser(HttpRequest request) async {
    final body = await request.cast<List<int>>().transform(utf8.decoder).join();
    final data = json.decode(body) as Map<String, dynamic>;

    final userId = data['userId'] as String?;

    if (userId == null) {
      await _sendJsonResponse(request.response, 400, {
        'success': false,
        'message': 'User ID is required'
      });
      return;
    }

    final result = await _userService.deleteUser(userId);

    final statusCode = result['success'] ? 200 : 400;
    await _sendJsonResponse(request.response, statusCode, result);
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
    print('🚀 Starting MongoDB Auth server...');

    // Initialize MongoDB connection
    print('🔗 Connecting to MongoDB...');
    final dbConnected = await _mongoService.initialize();

    if (!dbConnected) {
      print('❌ Failed to connect to MongoDB. Server will start with limited functionality.');
    } else {
      print('✅ MongoDB connected successfully');
    }

    _server = await HttpServer.bind('localhost', port);
    print('🚀 MongoDB Auth server running on http://localhost:$port');
    print('📋 Available endpoints:');
    print('  GET  /health');
    print('  POST /auth/register');
    print('  POST /auth/login');
    print('  GET  /users');
    print('  GET  /users/stats');
    print('  GET  /database/stats');
    print('  PUT  /users/update');
    print('  DELETE /users/delete');
    print('');
    print('💾 Database: ${dbConnected ? 'Connected' : 'Disconnected'}');
    print('✅ Server is ready to accept connections!');

    await for (final request in _server!) {
      _handleRequest(request);
    }
  }

  Future<void> stop() async {
    await _mongoService.close();
    await _server?.close();
    print('🔌 MongoDB Auth server stopped');
  }
}

void main() async {
  final server = MongoDBAuthServer(port: 8080);

  try {
    await server.start();
  } catch (e) {
    print('❌ Failed to start server: $e');
    exit(1);
  }
}