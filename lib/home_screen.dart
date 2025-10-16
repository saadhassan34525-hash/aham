import 'package:ahham/contact_us_screen.dart';
import 'package:ahham/chatbot_screen.dart';
import 'package:ahham/organization_search_screen.dart';
import 'package:flutter/material.dart';
import 'feedback_screen.dart';
import 'services/appointment_service.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final features = [
      {
        'title': 'Administration',
        'desc': 'Admin & user management',
        'icon': Icons.admin_panel_settings,
        'color': Colors.blue,
        'onTap': () => Navigator.pushNamed(context, '/user-authen-module'),
      },
      {
        'title': 'Therapy & Health',
        'desc': 'Therapy sessions',
        'icon': Icons.healing,
        'color': Colors.purple,
        'onTap': () => Navigator.pushNamed(context, '/therapy-module'),
      },
      {
        'title': 'Educational Support',
        'desc': 'Resources & tools',
        'icon': Icons.library_books,
        'color': Colors.brown,
        'onTap': () => Navigator.pushNamed(context, '/education-support'),
      },
      {
        'title': 'Chat System',
        'desc': 'Real-time communication',
        'icon': Icons.chat,
        'color': Colors.green,
        'onTap': () => Navigator.pushNamed(context, '/chatbot'),
      },
      {
        'title': 'Interactive Module',
        'desc': 'Learning modules',
        'icon': Icons.school,
        'color': Colors.teal,
        'onTap': () => Navigator.pushNamed(context, '/interactive-module'),
      },
      {
        'title': 'Emergency',
        'desc': 'Emergency help',
        'icon': Icons.emergency,
        'color': Colors.red,
        'onTap': () => Navigator.pushNamed(context, '/emergency-assessment'),
      },
      {
        'title': 'Resource Search',
        'desc': 'Find organizations',
        'icon': Icons.search,
        'color': Colors.cyan,
        'onTap': () => Navigator.pushNamed(context, '/organization-search'),
      },
      {
        'title': 'Analytics',
        'desc': 'Reports & analytics',
        'icon': Icons.analytics,
        'color': Colors.deepPurple,
        'onTap': () => Navigator.pushNamed(context, '/reports-analytics'),
      },
      {
        'title': 'Communication',
        'desc': 'Queries & responses',
        'icon': Icons.message,
        'color': Colors.indigo,
        'onTap': () => Navigator.pushNamed(context, '/communication'),
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
        centerTitle: true,
        elevation: 2,
        backgroundColor: Colors.white,
        foregroundColor: Colors.blue,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
      ),
      drawer: _buildDrawer(context),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Text(
              'Smart Ability',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Text(
              'Welcome! Choose a feature to get started.',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: GridView.builder(
                itemCount: features.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.9,
                ),
                itemBuilder: (context, index) {
                  final feature = features[index];
                  return _buildFeatureGridCard(
                    context,
                    feature['title'] as String,
                    feature['desc'] as String,
                    feature['icon'] as IconData,
                    feature['color'] as Color,
                    onTap: feature['onTap'] as VoidCallback?,
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              color: Colors.blueAccent,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Menu',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                  ),
                ),
                const SizedBox(height: 16),
                /*Image.asset(
                  'assets/SmartLogo.png',
                  height: 80,
                  width: 120,
                ),*/
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text('Home'),
            onTap: () {
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.feedback),
            title: const Text('Feedback'),
            onTap: () {
              Navigator.pop(context); // First close the drawer
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const FeedbackScreen(),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.contact_mail),
            title: const Text('Contact Us'),
            onTap: () {

    Navigator.pop(context); // First close the drawer
    Navigator.push(
    context,
    MaterialPageRoute(
    builder: (context) => const ContactUsScreen()
    ),
    );
    },
          ),
          ListTile(
            leading: const Icon(Icons.star),
            title: const Text('Rate Us'),
            onTap: () {
              Navigator.pop(context);
              _showRateUsDialog(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Logout'),
            onTap: () {
              // Clear appointment data
              AppointmentService().clearAllAppointments();
              Navigator.pop(context);
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureGridCard(BuildContext context, String title, String description, IconData icon, Color color, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 6),
              Flexible(
                child: Text(
                  description,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 11,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  BottomNavigationBar _buildBottomNavBar(BuildContext context, int currentIndex) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: const Color(0xFF007BFF),
      unselectedItemColor: Colors.grey,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.assignment), label: 'Tasks'),
        BottomNavigationBarItem(icon: Icon(Icons.upload), label: 'Uploads'),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
      ],
      onTap: (index) {
        // Handle navigation
      },
    );
  }

  void _showRateUsDialog(BuildContext context) {
    double rating = 0;
    final TextEditingController feedbackController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Row(
                children: [
                  Icon(Icons.star, color: Colors.amber, size: 28),
                  const SizedBox(width: 8),
                  const Text(
                    'Rate Smart Ability',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'How would you rate your experience with our app?',
                    style: TextStyle(fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            rating = index + 1;
                          });
                        },
                        child: Icon(
                          index < rating ? Icons.star : Icons.star_border,
                          size: 40,
                          color: Colors.amber,
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: feedbackController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: 'Tell us about your experience (optional)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.all(12),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
                ElevatedButton(
                  onPressed: rating > 0 ? () {
                    // Handle rating submission
                    String feedback = feedbackController.text.trim();
                    String message = 'Thank you for your ${rating.toInt()}-star rating!';
                    
                    if (feedback.isNotEmpty) {
                      message += '\nWe appreciate your feedback!';
                    }
                    
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(message),
                        backgroundColor: Colors.green,
                        duration: const Duration(seconds: 3),
                      ),
                    );
                  } : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('Submit'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}