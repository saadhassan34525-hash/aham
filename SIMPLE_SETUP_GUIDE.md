# Simple Setup Guide - No Git, No MongoDB Required

This guide will help you set up the SmartAbility app with a simple local server that doesn't require Git or MongoDB.

## Prerequisites

- Flutter SDK installed
- Dart SDK installed
- A web browser or mobile device to test the app

## Step 1: Start the Backend Server

1. Open a terminal/command prompt
2. Navigate to the backend folder:
   ```
   cd backend
   ```

3. Run the simple server:
   ```
   dart simple_server.dart
   ```

4. You should see output like:
   ```
   Simple Auth server running on http://localhost:8080
   Available endpoints:
     GET  /health
     POST /auth/register
     POST /auth/login
     GET  /users
     GET  /users/stats
   
   Note: This server uses local storage (no database required)
   Data will be lost when server restarts
   ```

## Step 2: Run the Flutter App

1. Open a new terminal/command prompt
2. Navigate to the main project folder:
   ```
   cd ..
   ```

3. Run the Flutter app:
   ```
   flutter run
   ```

4. The app will start and show a splash screen that checks for the server connection.

## Step 3: Test the App

1. **Register a new user:**
   - Click "Don't have an account? Sign up"
   - Choose a role (Admin, Teacher, Therapist, or Parent)
   - Fill in your details and register

2. **Login with your account:**
   - Use the email and password you just registered
   - You should be redirected to the home screen

3. **Test the API endpoints:**
   - Open your browser and go to `http://localhost:8080/health`
   - You should see a JSON response confirming the server is running

## Features

- ✅ User registration with role selection
- ✅ User login and authentication
- ✅ Local data storage (no database required)
- ✅ HTTP API endpoints
- ✅ CORS support for web development
- ✅ Simple password hashing
- ✅ User statistics

## Important Notes

- **Data Persistence:** Data is stored in memory and will be lost when the server restarts
- **Security:** This is a demo implementation. In production, use proper password hashing and security measures
- **Server:** The server runs on `localhost:8080`. Make sure this port is available
- **No Dependencies:** The backend uses only Dart's built-in libraries

## Troubleshooting

### Server won't start
- Make sure port 8080 is not in use by another application
- Check that Dart is properly installed: `dart --version`

### App can't connect to server
- Ensure the server is running on `localhost:8080`
- Check that the server shows "Simple Auth server running" message
- Try accessing `http://localhost:8080/health` in your browser

### Registration/Login fails
- Check the server console for error messages
- Ensure all required fields are filled
- Verify email format is valid

## API Endpoints

- `GET /health` - Check server status
- `POST /auth/register` - Register new user
- `POST /auth/login` - Login user
- `GET /users` - Get all users
- `GET /users/stats` - Get user statistics

## Next Steps

Once you have the basic setup working, you can:
1. Add more features to the app
2. Implement proper data persistence
3. Add security measures
4. Deploy to production

This setup provides a working foundation without requiring external dependencies or complex configurations. 