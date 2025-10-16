# MongoDB Setup Guide - Professional SmartAbility Backend

This guide will help you set up the SmartAbility app with a professional MongoDB backend that includes proper error handling, connection management, and data persistence.

## 🎯 Features

- ✅ **Professional MongoDB Integration** with connection pooling
- ✅ **Automatic Retry Logic** for failed connections
- ✅ **Health Monitoring** with periodic connection checks
- ✅ **Secure Password Hashing** using SHA-256
- ✅ **Database Indexes** for optimal performance
- ✅ **Comprehensive Error Handling** and logging
- ✅ **User Management** with CRUD operations
- ✅ **Statistics and Analytics** endpoints
- ✅ **CORS Support** for web development

## 📋 Prerequisites

- Flutter SDK installed
- Dart SDK installed
- MongoDB Atlas account (or local MongoDB)
- Git (for dependency management)

## 🚀 Step 1: Install Backend Dependencies

1. Navigate to the backend folder:
   ```bash
   cd backend
   ```

2. Install dependencies:
   ```bash
   dart pub get
   ```

3. If you get Git errors, make sure Git is in your PATH or install it from: https://git-scm.com/

## 🔧 Step 2: Configure MongoDB Connection

The application is pre-configured with MongoDB Atlas. If you want to use your own MongoDB:

1. **For MongoDB Atlas:**
   - Create a free cluster at https://www.mongodb.com/atlas
   - Get your connection string
   - Update `backend/config/database_config.dart`

2. **For Local MongoDB:**
   - Install MongoDB locally
   - Update the connection string to: `mongodb://localhost:27017/smartability`

## 🏃‍♂️ Step 3: Start the MongoDB Server

1. Run the MongoDB-enabled server:
   ```bash
   dart mongodb_server.dart
   ```

2. You should see output like:
   ```
   🚀 Starting MongoDB Auth server...
   🔗 Connecting to MongoDB...
   ✅ MongoDB connected successfully
   🚀 MongoDB Auth server running on http://localhost:8080
   📋 Available endpoints:
     GET  /health
     POST /auth/register
     POST /auth/login
     GET  /users
     GET  /users/stats
     GET  /database/stats
     PUT  /users/update
     DELETE /users/delete
   
   💾 Database: Connected
   ✅ Server is ready to accept connections!
   ```

## 📱 Step 4: Run the Flutter App

1. Open a new terminal and navigate to the main project:
   ```bash
   cd ..
   ```

2. Run the Flutter app:
   ```bash
   flutter run
   ```

## 🧪 Step 5: Test the Application

### Test API Endpoints

1. **Health Check:**
   ```bash
   curl http://localhost:8080/health
   ```

2. **Register a User:**
   ```bash
   curl -X POST http://localhost:8080/auth/register \
     -H "Content-Type: application/json" \
     -d '{
       "name": "John Doe",
       "email": "john@example.com",
       "password": "password123",
       "role": "teacher"
     }'
   ```

3. **Login:**
   ```bash
   curl -X POST http://localhost:8080/auth/login \
     -H "Content-Type: application/json" \
     -d '{
       "email": "john@example.com",
       "password": "password123"
     }'
   ```

4. **Get Users:**
   ```bash
   curl http://localhost:8080/users
   ```

5. **Get Statistics:**
   ```bash
   curl http://localhost:8080/users/stats
   ```

### Test Flutter App

1. **Register a new user** through the app
2. **Login** with your credentials
3. **Check the database** to see your data is persisted

## 🗄️ Database Schema

### Users Collection
```json
{
  "_id": "ObjectId",
  "id": "user_1234567890_1234",
  "name": "John Doe",
  "email": "john@example.com",
  "password": "hashed_password",
  "role": "teacher",
  "createdAt": "2024-01-01T00:00:00.000Z",
  "updatedAt": "2024-01-01T00:00:00.000Z",
  "isActive": true,
  "lastLoginAt": "2024-01-01T00:00:00.000Z",
  "loginCount": 1
}
```

### Logs Collection
```json
{
  "_id": "ObjectId",
  "operation": "user_login",
  "data": {
    "userId": "user_1234567890_1234",
    "email": "john@example.com",
    "role": "teacher"
  },
  "timestamp": "2024-01-01T00:00:00.000Z",
  "level": "info"
}
```

## 🔒 Security Features

- **Password Hashing:** SHA-256 with salt
- **Input Validation:** Comprehensive validation for all inputs
- **SQL Injection Protection:** Using parameterized queries
- **CORS Configuration:** Proper cross-origin resource sharing
- **Error Handling:** No sensitive information in error messages

## 📊 Performance Features

- **Connection Pooling:** Efficient database connections
- **Database Indexes:** Optimized queries
- **Health Monitoring:** Automatic connection recovery
- **Retry Logic:** Automatic retry on connection failures

## 🛠️ API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/health` | Server and database health check |
| POST | `/auth/register` | Register new user |
| POST | `/auth/login` | User login |
| GET | `/users` | Get all users |
| GET | `/users/stats` | Get user statistics |
| GET | `/database/stats` | Get database statistics |
| PUT | `/users/update` | Update user profile |
| DELETE | `/users/delete` | Delete user (soft delete) |

## 🔧 Configuration Options

Edit `backend/config/database_config.dart` to customize:

- **Connection Strings:** MongoDB connection URLs
- **Timeouts:** Connection and operation timeouts
- **Pool Settings:** Connection pool size and management
- **Retry Settings:** Retry attempts and delays
- **Security:** SSL and authentication settings

## 🐛 Troubleshooting

### Connection Issues
1. **Check MongoDB Atlas:**
   - Ensure your IP is whitelisted
   - Verify connection string is correct
   - Check if cluster is running

2. **Check Network:**
   - Ensure port 8080 is available
   - Check firewall settings
   - Verify internet connection

### Dependency Issues
1. **Git not found:**
   - Install Git: https://git-scm.com/
   - Add Git to PATH
   - Restart terminal

2. **Dart pub get fails:**
   - Check internet connection
   - Clear pub cache: `dart pub cache clean`
   - Try again: `dart pub get`

### Database Issues
1. **Index creation fails:**
   - Check MongoDB permissions
   - Verify database access
   - Check MongoDB version compatibility

## 📈 Monitoring

The server includes built-in monitoring:

- **Health Checks:** Every 5 minutes
- **Connection Monitoring:** Automatic reconnection
- **Operation Logging:** All database operations logged
- **Error Tracking:** Comprehensive error logging

## 🚀 Production Deployment

For production deployment:

1. **Environment Variables:** Use environment variables for sensitive data
2. **SSL/TLS:** Enable SSL for secure connections
3. **Load Balancing:** Use a load balancer for high availability
4. **Monitoring:** Set up proper monitoring and alerting
5. **Backup:** Configure regular database backups

## 📚 Next Steps

Once the basic setup is working:

1. **Add Authentication:** Implement JWT tokens
2. **Role-Based Access:** Add role-based permissions
3. **File Upload:** Add file upload capabilities
4. **Real-time Features:** Add WebSocket support
5. **Caching:** Implement Redis caching
6. **Testing:** Add comprehensive unit and integration tests

This setup provides a solid foundation for a production-ready application with proper database persistence, security, and scalability. 