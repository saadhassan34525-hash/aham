class DatabaseConfig {
  // MongoDB Connection Configuration
  // Option 1: MongoDB Atlas (Cloud)
  static const String mongodbConnectionString = 'mongodb+srv://smartability:saadsmartability@cluster0.kvko2pb.mongodb.net/smartability';
  
  // Option 2: Local MongoDB (Development)
  static const String localMongoConnectionString = 'mongodb://localhost:27017/smartability';
  
  // Alternative connection strings for fallback
  static const List<String> alternativeConnectionStrings = [
    // Try local MongoDB first
    'mongodb://localhost:27017/smartability',
    // Then try Atlas with different options
    'mongodb+srv://smartability:saadsmartability@cluster0.kvko2pb.mongodb.net/smartability?retryWrites=true&w=majority&connectTimeoutMS=10000',
    'mongodb+srv://smartability:saadsmartability@cluster0.kvko2pb.mongodb.net/smartability?retryWrites=true&w=majority&serverSelectionTimeoutMS=10000',
  ];
  
  // Database and Collection Names
  static const String databaseName = 'smartability';
  static const String usersCollectionName = 'users';
  static const String sessionsCollectionName = 'sessions';
  static const String logsCollectionName = 'logs';
  
  // Connection Settings
  static const int connectionTimeoutSeconds = 10;
  static const int maxRetries = 3;
  static const int retryDelaySeconds = 2;
  
  // Security Settings
  static const bool enableSSL = true;
  static const bool enableRetryWrites = true;
  
  // Performance Settings
  static const int maxPoolSize = 10;
  static const int minPoolSize = 1;
  static const int maxIdleTimeMS = 30000;
  
  // Get connection string with all options
  static String getConnectionString() {
    // Try local MongoDB first for development
    return localMongoConnectionString;
  }
  
  // Get alternative connection strings
  static List<String> getAlternativeConnectionStrings() {
    return alternativeConnectionStrings;
  }
  
  // Check if we should use local MongoDB
  static bool get useLocalMongoDB => true; // Set to true for development
} 