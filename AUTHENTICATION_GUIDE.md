# Authentication System Guide

## Overview

The SmartAbility app now uses MongoDB for user authentication and management. This system provides secure user registration, login, and role-based access control.

## Features

- **User Registration**: Secure user registration with email validation
- **User Login**: Password-based authentication
- **Role-Based Access**: Support for Admin, Teacher, Therapist, and Parent roles
- **Password Security**: Basic password hashing (should be enhanced for production)
- **User Management**: CRUD operations for user data
- **Statistics**: User count and role-based statistics

## Database Setup

The system uses MongoDB Atlas with the following configuration:
- **Connection String**: `mongodb+srv://smartability:saadsmartability@cluster0.kvko2pb.mongodb.net/`
- **Database**: `smartability`
- **Users Collection**: `users`

## User Roles

### 1. Administrator
- Full system access
- User management and permissions
- System analytics and reports
- Content management
- Data backup and security

### 2. Teacher
- Educational content management
- Student progress tracking
- Assignment management
- Performance analytics
- Communication tools

### 3. Therapist
- Patient assessment tools
- Therapy session planning
- Progress monitoring
- Treatment documentation
- Communication with parents

### 4. Parent
- Child progress monitoring
- Communication with teachers
- Educational resources
- Appointment scheduling
- Progress reports

## Usage

### Registration

Users can register through the signup screen with the following information:
- Full Name
- Email (must be valid format)
- Password (minimum 6 characters)
- Confirm Password
- Role selection

### Login

Users can login using:
- Email address
- Password

### Testing

To test the authentication system:

1. Navigate to `/auth-test` route
2. Use the test buttons to:
   - Test user registration
   - Test user login
   - Get user statistics
   - View all registered users

## Code Structure

### Services

#### MongoDBUserService (`lib/services/mongodb_user_service.dart`)
- Handles direct MongoDB operations
- User registration and authentication
- CRUD operations for users
- Password hashing and verification

#### UserService (`lib/services/user_service.dart`)
- High-level user management interface
- Integrates with MongoDBUserService
- Manages current user session
- Provides authentication methods

### Models

#### User (`lib/models/user.dart`)
- User data model
- JSON serialization/deserialization
- Password field (optional for security)

### Screens

#### LoginScreen (`lib/login_screen.dart`)
- User login interface
- Form validation
- Error handling
- Loading states

#### SignUpScreen (`lib/signup_screen.dart`)
- User registration interface
- Role selection with detailed information
- Form validation
- Password confirmation

## Security Considerations

### Current Implementation
- Basic password hashing using base64 encoding
- Email validation
- Password confirmation
- Duplicate email prevention

### Production Recommendations
1. **Password Hashing**: Use bcrypt or Argon2 for password hashing
2. **JWT Tokens**: Implement JWT for session management
3. **Rate Limiting**: Add rate limiting for login attempts
4. **SSL/TLS**: Ensure all database connections use encryption
5. **Input Sanitization**: Add more robust input validation
6. **Audit Logging**: Log authentication events

## Error Handling

The system provides comprehensive error handling:
- Database connection errors
- Validation errors
- Authentication failures
- Network timeouts

## Testing

### Manual Testing
1. Start the app
2. Navigate to `/auth-test`
3. Test registration with different roles
4. Test login with registered users
5. Verify user statistics

### Automated Testing
Create unit tests for:
- User registration
- User authentication
- Password validation
- Role-based access

## Troubleshooting

### Common Issues

1. **Database Connection Failed**
   - Check internet connection
   - Verify MongoDB Atlas credentials
   - Ensure IP whitelist includes your IP

2. **Registration Fails**
   - Check email format
   - Ensure password meets requirements
   - Verify email is not already registered

3. **Login Fails**
   - Verify email and password
   - Check if user exists in database
   - Ensure password was hashed correctly

### Debug Information

Enable debug logging by checking console output for:
- Database connection status
- Authentication attempts
- Error messages

## Future Enhancements

1. **Two-Factor Authentication**: Add 2FA support
2. **Password Reset**: Implement secure password reset flow
3. **Social Login**: Add Google, Facebook login options
4. **Session Management**: Implement proper session handling
5. **User Profiles**: Add profile management features
6. **Activity Logging**: Track user activities and sessions

## API Reference

### UserService Methods

```dart
// Initialize the service
Future<bool> initialize()

// Register a new user
Future<Map<String, dynamic>> register({
  required String name,
  required String email,
  required String password,
  required String role,
})

// Login user
Future<Map<String, dynamic>> login({
  required String email,
  required String password,
})

// Get current user
User? get currentUser

// Check if user is logged in
bool get isLoggedIn

// Logout user
void clear()

// Get all users
Future<List<User>> getAllUsers()

// Get users by role
Future<List<User>> getUsersByRole(String role)

// Get user statistics
Future<Map<String, dynamic>> getUserStats()
```

### Response Format

All authentication methods return a Map with the following structure:

```dart
{
  'success': bool,
  'message': String,
  'user': User?, // Only for successful login
  'userId': String?, // Only for successful registration
}
```

## Support

For issues or questions about the authentication system:
1. Check the console logs for error messages
2. Verify database connectivity
3. Test with the auth test screen
4. Review the troubleshooting section above 