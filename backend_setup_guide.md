# Backend Server Setup Guide

## Overview

Since Flutter Web cannot connect directly to MongoDB due to browser security restrictions, we've created a Dart backend server that handles MongoDB connections and provides REST APIs for the Flutter app.

## Architecture

```
Flutter Web App → HTTP Requests → Dart Backend Server → MongoDB Atlas
```

## Setup Instructions

### Step 1: Install Backend Dependencies

1. Navigate to the backend directory:
   ```bash
   cd backend
   ```

2. Install dependencies:
   ```bash
   dart pub get
   ```

### Step 2: Update MongoDB Connection String

1. Open `backend/server.dart`
2. Update the `mongoUri` constant with your MongoDB Atlas connection string:
```dart
   const mongoUri = 'mongodb+srv://your-username:your-password@your-cluster.mongodb.net/smartability?retryWrites=true&w=majority';
```

### Step 3: Start the Backend Server

1. Run the server:
   ```bash
   dart run server.dart
   ```

2. You should see output like:
   ```
   Connecting to MongoDB...
   MongoDB connected successfully
   Auth server running on http://localhost:8080
   Available endpoints:
     GET  /health
     POST /auth/register
     POST /auth/login
     GET  /users
     GET  /users/stats
   ```

### Step 4: Test the Backend Server

1. Open your browser and go to: `http://localhost:8080/health`
2. You should see a JSON response like:
   ```json
   {"status":"ok","timestamp":"2024-01-01T12:00:00.000Z"}
   ```

### Step 5: Run the Flutter App

1. In a new terminal, navigate back to the Flutter app directory:
   ```bash
   cd ..
   ```

2. Run the Flutter app:
   ```bash
   flutter run -d chrome
   ```

3. The app should now connect to the backend server and work with MongoDB.

## API Endpoints

The backend server provides the following REST API endpoints:

### Health Check
- **GET** `/health`
- Returns server status

### User Registration
- **POST** `/auth/register`
- Body: `{"name": "John Doe", "email": "john@example.com", "password": "password123", "role": "teacher"}`
- Returns: `{"success": true, "message": "User registered successfully", "userId": "..."}`

### User Login
- **POST** `/auth/login`
- Body: `{"email": "john@example.com", "password": "password123"}`
- Returns: `{"success": true, "message": "Login successful", "user": {...}}`

### Get All Users
- **GET** `/users`
- Returns: `{"success": true, "users": [...]}`

### Get User Statistics
- **GET** `/users/stats`
- Returns: `{"success": true, "stats": {"total": 5, "admin": 1, "teacher": 2, ...}}`

## Testing the Complete System

1. **Start the backend server** (keep it running)
2. **Start the Flutter app**
3. **Navigate to `/auth-test`** in the Flutter app
4. **Test user registration** - should create a user in MongoDB
5. **Test user login** - should authenticate against MongoDB
6. **Check user statistics** - should show data from MongoDB

## Troubleshooting

### Backend Server Won't Start
- Check if MongoDB connection string is correct
- Verify MongoDB Atlas cluster is running
- Check if port 8080 is available

### Flutter App Can't Connect to Backend
- Make sure backend server is running on `http://localhost:8080`
- Check if there are any CORS issues
- Verify the API service URL in `lib/services/api_service.dart`

### MongoDB Connection Issues
- Verify your MongoDB Atlas credentials
- Check if your IP is whitelisted in MongoDB Atlas
- Ensure the cluster is running and accessible

## Development Workflow

1. **Start backend server** (runs on port 8080)
2. **Start Flutter app** (runs on port 3000+)
3. **Make changes to Flutter app** - hot reload works
4. **Make changes to backend** - restart the server

## Production Deployment

For production, you should:

1. **Deploy the backend server** to a cloud platform (Heroku, Google Cloud, AWS, etc.)
2. **Update the API service URL** in the Flutter app to point to your deployed backend
3. **Set up proper CORS** for your domain
4. **Use environment variables** for sensitive data
5. **Set up SSL/TLS** for secure communication

## Security Considerations

- Use HTTPS in production
- Implement proper authentication (JWT tokens)
- Add rate limiting
- Validate all input data
- Use environment variables for secrets
- Set up proper CORS policies

## Example Environment Setup

Create a `.env` file in the backend directory:
```
MONGODB_URI=mongodb+srv://username:password@cluster.mongodb.net/smartability
PORT=8080
```

Then update `server.dart` to use environment variables:
```dart
final mongoUri = Platform.environment['MONGODB_URI'] ?? 'default-connection-string';
final port = int.parse(Platform.environment['PORT'] ?? '8080');
``` 