import 'package:flutter/material.dart';
import 'package:ahham/password_reset_flow.dart';
import 'package:ahham/profile_screen.dart';
import 'package:ahham/role_permissions_screen.dart';
import 'package:ahham/search_screen.dart';
import 'package:ahham/signup_screen.dart';
import 'package:ahham/student_progress_screen.dart';
import 'package:ahham/chatbot_screen.dart';
import 'package:ahham/educational_tasks_screen.dart';
import 'package:ahham/educational_completed_screen.dart';
import 'package:ahham/reports_analytics_screen.dart';
import 'package:ahham/communication_screen.dart';
import 'package:ahham/organization_search_screen.dart';
import 'package:ahham/assign_task_screen.dart';
import 'package:ahham/change_password_screen.dart';
import 'package:ahham/learning_materials_screen.dart';
import 'package:ahham/login_screen.dart';
import 'package:ahham/home_screen.dart';
import 'package:ahham/education_support_screen.dart';
import 'package:ahham/therapy_management_screen.dart';
import 'package:ahham/therapy_module_screen.dart';
import 'package:ahham/emergency_assessment_screen.dart';
import 'package:ahham/schedule_appointment_screen.dart';
import 'package:ahham/registration_options_screen.dart';
import 'package:ahham/splash_screen.dart';
import 'package:ahham/interactive_module_screen.dart';
import 'package:ahham/educational_tools_screen.dart';
import 'package:ahham/user_authen_module_screen.dart';
import 'services/simple_user_service.dart';
import 'auth_test_screen.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SmartAbility',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: SplashScreen(),
      routes: {
        '/login': (context) => LoginScreen(),
        '/registration-options': (context) => RegistrationOptionsScreen(),
        '/signup': (context) => SignUpScreen(),
        '/home': (context) => HomeScreen(),
        '/profile': (context) => ProfileScreen(),
        '/change-password': (context) => ChangePasswordScreen(),
        '/password-reset': (context) => PasswordResetFlow(),
        '/search': (context) => SearchScreen(),
        '/role-permissions': (context) => RolePermissionsScreen(),
        '/student-progress': (context) => StudentProgressScreen(),
        '/chatbot': (context) => ChatbotScreen(),
        '/educational-tasks': (context) => EducationalTasksScreen(),
        '/educational-completed': (context) => EducationalCompletedScreen(),
        '/reports-analytics': (context) => ReportsAnalyticsScreen(),
        '/communication': (context) => CommunicationScreen(),
        '/organization-search': (context) => OrganizationSearchScreen(),
        '/assign-task': (context) => AssignTaskScreen(),
        '/learning-materials': (context) => LearningMaterialsScreen(),
        '/education-support': (context) => EducationSupportScreen(),
        '/therapy-management': (context) => TherapyManagementScreen(),
        '/therapy-module': (context) => TherapyModuleScreen(),
        '/emergency-assessment': (context) => EmergencyAssessmentScreen(),
        '/schedule-appointment': (context) => ScheduleAppointmentScreen(),
        '/interactive-module': (context) => InteractiveModuleScreen(),
        '/educational-tools': (context) => EducationalToolsScreen(),
        '/user-authen-module': (context) => UserAuthenModuleScreen(),
        '/auth-test': (context) => AuthTestScreen(),
      },
    );
  }
}

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final SimpleUserService _userService = SimpleUserService();
  bool _isLoading = true;
  String _status = 'Initializing...';

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      setState(() {
        _status = 'Checking server connection...';
      });

      // Check if the simple server is running
      final isServerHealthy = await _userService.checkServerHealth();
      
      if (isServerHealthy) {
        setState(() {
          _status = 'Server connected successfully!';
        });
        
        // Wait a bit to show the success message
        await Future.delayed(Duration(seconds: 1));
        
        // Navigate to login screen
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => LoginScreen()),
        );
      } else {
        setState(() {
          _status = 'Server not available. Please start the backend server.';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _status = 'Error: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // App logo or icon
            Icon(
              Icons.psychology,
              size: 100,
              color: Colors.white,
            ),
            SizedBox(height: 20),
            
            // App title
            Text(
              'SmartAbility',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            
            SizedBox(height: 40),
            
            // Loading indicator
            if (_isLoading)
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            
            SizedBox(height: 20),
            
            // Status text
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                _status,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white,
                ),
              ),
            ),
            
            SizedBox(height: 40),
            
            // Instructions if server is not available
            if (!_isLoading)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 40),
                child: Column(
                  children: [
                    Text(
                      'To start the app:',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      '1. Open terminal in the backend folder\n'
                      '2. Run: dart simple_server.dart\n'
                      '3. Restart this app',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.left,
                    ),
                    SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _initializeApp,
                      child: Text('Retry Connection'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.blue,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
