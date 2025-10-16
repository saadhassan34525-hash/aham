import 'package:flutter/material.dart';
import 'educational_tasks_screen.dart';
import 'educational_completed_screen.dart';

class EducationSupportScreen extends StatelessWidget {
  const EducationSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Education Support', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
        centerTitle: true,
        elevation: 2,
        backgroundColor: Colors.white,
        foregroundColor: Colors.blue,
        automaticallyImplyLeading: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Educational Resources',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            /*const SizedBox(height: 8),
            const Text(
              'Access comprehensive educational support tools for students with special needs',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),*/
            const SizedBox(height: 32),
            _buildFeatureCard(
              context,
              'Assign Task',
              'Create and assign customized tasks to students based on their learning needs and abilities.',
              Icons.assignment_add,
              Colors.orange,
              () => Navigator.pushNamed(context, '/assign-task'),
            ),
            const SizedBox(height: 16),
            _buildFeatureCard(
              context,
              'Learning Materials',
              'Upload, organize, and access educational materials including PDFs, images, and interactive content.',
              Icons.menu_book,
              Colors.purple,
              () => Navigator.pushNamed(context, '/learning-materials'),
            ),
            const SizedBox(height: 16),
            _buildFeatureCard(
              context,
              'Student Progress',
              'Track and monitor student progress, view completion rates, and analyze learning outcomes.',
              Icons.show_chart,
              Colors.teal,
              () => Navigator.pushNamed(context, '/student-progress'),
            ),
            const SizedBox(height: 16),
            _buildFeatureCard(
              context,
              'Search Resources',
              'Search through educational materials, organizations, and resources to find relevant content.',
              Icons.search,
              Colors.indigo,
              () => Navigator.pushNamed(context, '/search'),
            ),
            const SizedBox(height: 16),
            _buildFeatureCard(
              context,
              'Tasks',
              'View and manage educational tasks assigned to students with progress tracking.',
              Icons.assignment,
              Colors.blue,
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const EducationalTasksScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            _buildFeatureCard(
              context,
              'Completed',
              'Review completed educational tasks and view achievement statistics.',
              Icons.check_circle,
              Colors.green,
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const EducationalCompletedScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info, color: Colors.blue, size: 20),
                      const SizedBox(width: 8),
                      const Text(
                        'Quick Tips',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '• Use Tasks to view and manage educational activities\n'
                    '• Check Completed to review finished tasks and achievements\n'
                    '• Use Assign Task to create personalized learning activities\n'
                    '• Upload materials in Learning Materials for easy access\n'
                    '• Monitor progress regularly in Student Progress\n'
                    '• Search for additional resources when needed',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[700],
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

  Widget _buildFeatureCard(
    BuildContext context,
    String title,
    String description,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 3,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                color: Colors.grey[400],
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}