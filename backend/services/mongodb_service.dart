import 'package:mongo_dart/mongo_dart.dart';
import '../config/database_config.dart';
import 'dart:async';

class MongoDBService {
  static final MongoDBService _instance = MongoDBService._internal();
  factory MongoDBService() => _instance;
  MongoDBService._internal();

  Db? _db;
  bool _isConnected = false;
  bool _isInitializing = false;
  Timer? _healthCheckTimer;

  // Collections
  DbCollection? _usersCollection;
  DbCollection? _sessionsCollection;
  DbCollection? _logsCollection;

  // Getters
  bool get isConnected => _isConnected;
  bool get isInitializing => _isInitializing;
  Db? get database => _db;
  DbCollection? get usersCollection => _usersCollection;
  DbCollection? get sessionsCollection => _sessionsCollection;
  DbCollection? get logsCollection => _logsCollection;

  /// Initialize MongoDB connection with retry logic
  Future<bool> initialize() async {
    if (_isInitializing) {
      print('MongoDB initialization already in progress...');
      return false;
    }

    if (_isConnected && _db != null) {
      print('MongoDB already connected');
      return true;
    }

    _isInitializing = true;
    print('🔄 Initializing MongoDB connection...');

    try {
      // Try main connection string first
      bool connected = await _tryConnect(DatabaseConfig.getConnectionString(), 'Main');
      
      // If main connection fails, try alternative connection strings
      if (!connected) {
        final alternativeConnections = DatabaseConfig.getAlternativeConnectionStrings();
        for (int i = 0; i < alternativeConnections.length; i++) {
          print('🔄 Trying alternative connection ${i + 1}...');
          connected = await _tryConnect(alternativeConnections[i], 'Alternative ${i + 1}');
          if (connected) break;
          
          // Wait before retrying
          if (i < alternativeConnections.length - 1) {
            await Future.delayed(Duration(seconds: DatabaseConfig.retryDelaySeconds));
          }
        }
      }

      if (connected) {
        await _setupCollections();
        await _setupIndexes();
        _startHealthCheck();
        print('✅ MongoDB connected successfully');
        return true;
      } else {
        print('❌ All connection attempts failed');
        return false;
      }
    } catch (e) {
      print('❌ MongoDB initialization failed: $e');
      return false;
    } finally {
      _isInitializing = false;
    }
  }

  /// Try to connect with a specific connection string
  Future<bool> _tryConnect(String connectionString, String connectionType) async {
    try {
      print('🔗 $connectionType connection attempt...');
      
      // Create database with timeout
      _db = await Db.create(connectionString);
      
      // Test the connection with timeout
      await _db!.open().timeout(
        Duration(seconds: DatabaseConfig.connectionTimeoutSeconds),
        onTimeout: () {
          throw Exception('Connection timeout - MongoDB server not responding');
        },
      );
      
      // Verify connection by checking if we can access the database
      if (!_db!.isConnected) {
        throw Exception('Database connection failed');
      }
      
      print('✅ $connectionType connection successful!');
      _isConnected = true;
      return true;
    } catch (e) {
      print('❌ $connectionType connection failed: $e');
      _isConnected = false;
      return false;
    }
  }

  /// Setup database collections
  Future<void> _setupCollections() async {
    if (_db == null) throw Exception('Database not connected');
    
    _usersCollection = _db!.collection(DatabaseConfig.usersCollectionName);
    _sessionsCollection = _db!.collection(DatabaseConfig.sessionsCollectionName);
    _logsCollection = _db!.collection(DatabaseConfig.logsCollectionName);
    
    print('📁 Collections initialized');
  }

  /// Setup database indexes for better performance
  Future<void> _setupIndexes() async {
    if (_usersCollection == null) return;
    
    try {
      // Create unique index on email
      await _usersCollection!.createIndex(
        keys: {'email': 1},
        unique: true,
        name: 'email_unique_index',
      );
      
      // Create index on role for faster queries
      await _usersCollection!.createIndex(
        keys: {'role': 1},
        name: 'role_index',
      );
      
      // Create index on createdAt for sorting
      await _usersCollection!.createIndex(
        keys: {'createdAt': -1},
        name: 'created_at_index',
      );
      
      print('📊 Database indexes created');
    } catch (e) {
      print('⚠️ Warning: Failed to create some indexes: $e');
    }
  }

  /// Start periodic health check
  void _startHealthCheck() {
    _healthCheckTimer?.cancel();
    _healthCheckTimer = Timer.periodic(Duration(minutes: 5), (timer) {
      _checkConnectionHealth();
    });
  }

  /// Check connection health
  Future<void> _checkConnectionHealth() async {
    if (_db == null || !_isConnected) return;
    
    try {
      // Simple ping to check if connection is alive
      // Use a simple query instead of stats() method
      await _db!.collection('users').count();
    } catch (e) {
      print('⚠️ MongoDB health check failed: $e');
      _isConnected = false;
      
      // Try to reconnect
      print('🔄 Attempting to reconnect...');
      await initialize();
    }
  }

  /// Close database connection
  Future<void> close() async {
    _healthCheckTimer?.cancel();
    
    if (_db != null && _db!.isConnected) {
      await _db!.close();
      _isConnected = false;
      print('🔌 MongoDB connection closed');
    }
  }

  /// Log database operations
  Future<void> logOperation(String operation, Map<String, dynamic> data) async {
    if (_logsCollection == null) return;
    
    try {
      await _logsCollection!.insertOne({
        'operation': operation,
        'data': data,
        'timestamp': DateTime.now(),
        'level': 'info',
      });
    } catch (e) {
      print('⚠️ Failed to log operation: $e');
    }
  }

  /// Get database statistics
  Future<Map<String, dynamic>> getDatabaseStats() async {
    if (_db == null) {
      return {'error': 'Database not connected'};
    }
    
    try {
      // Get basic database info since stats() method doesn't exist
      final collections = await _db!.getCollectionNames();
      final usersCount = await _usersCollection?.count() ?? 0;
      final logsCount = await _logsCollection?.count() ?? 0;
      
      return {
        // 'database': _db!.name,
        'collections': collections.length,
        'collectionNames': collections,
        'usersCount': usersCount,
        'logsCount': logsCount,
        'connected': _isConnected,
        // 'serverAddress': _db!.serverConfig.addresses.first.toString(),
      };
    } catch (e) {
      return {'error': 'Failed to get database stats: $e'};
    }
  }
} 