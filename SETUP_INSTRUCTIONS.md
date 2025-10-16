# Setup Instructions - Backend Server Solution

## Problem Solved
Flutter Web cannot connect directly to MongoDB due to browser security restrictions. We've created a Dart backend server to handle MongoDB connections.

## Quick Start

### 1. Start Backend Server
```bash
cd backend
dart pub get
dart run server.dart
```

### 2. Start Flutter App
```bash
cd ..
flutter run -d chrome
```

### 3. Test
- Go to `/auth-test` in the Flutter app
- Test registration and login
- Data will be stored in MongoDB via the backend

## Architecture
Flutter Web → HTTP API → Dart Backend → MongoDB Atlas

## Backend Endpoints
- POST `/auth/register` - Register new user
- POST `/auth/login` - Login user  
- GET `/users` - Get all users
- GET `/users/stats` - Get user statistics
- GET `/health` - Server health check

## Update MongoDB Connection
Edit `backend/server.dart` and update the `mongoUri` constant with your MongoDB Atlas connection string. 