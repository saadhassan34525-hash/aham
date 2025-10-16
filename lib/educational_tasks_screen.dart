import 'package:flutter/material.dart';

class EducationalTasksScreen extends StatelessWidget {
  const EducationalTasksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> tasks = [
      {
        'title': 'Complete Alphabet Adventure',
        'description': 'Finish the interactive alphabet learning game',
        'category': 'Communication',
        'dueDate': 'Today',
        'icon': Icons.gamepad,
        'color': Colors.blue,
      },
      {
        'title': 'Practice Emotion Recognition',
        'description': 'Work on identifying facial expressions and emotions',
        'category': 'Social Skills',
        'dueDate': 'Tomorrow',
        'icon': Icons.psychology,
        'color': Colors.purple,
      },
      {
        'title': 'Fine Motor Exercise Set',
        'description': 'Complete hand-eye coordination exercises',
        'category': 'Motor Skills',
        'dueDate': 'This Week',
        'icon': Icons.fitness_center,
        'color': Colors.orange,
      },
      {
        'title': 'Sign Language Practice',
        'description': 'Learn 5 new basic sign language gestures',
        'category': 'Communication',
        'dueDate': 'Next Week',
        'icon': Icons.gesture,
        'color': Colors.green,
      },
      {
        'title': 'Social Story Reading',
        'description': 'Read and discuss interactive social scenarios',
        'category': 'Social Skills',
        'dueDate': 'Today',
        'icon': Icons.book,
        'color': Colors.teal,
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Educational Tasks',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
        centerTitle: true,
        elevation: 2,
        backgroundColor: const Color(0xFFEEF7FE),
        foregroundColor: Colors.blue,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      backgroundColor: const Color(0xFFFFFFFF),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: tasks.length,
        itemBuilder: (context, index) {
          return _buildTaskCard(tasks[index]);
        },
      ),
    );
  }

  Widget _buildTaskCard(Map<String, dynamic> task) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: task['color'].withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                task['icon'],
                color: task['color'],
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task['title'],
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    task['description'],
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Chip(
                        label: Text(
                          task['category'],
                          style: const TextStyle(fontSize: 10),
                        ),
                        backgroundColor: task['color'].withOpacity(0.1),
                        labelStyle: TextStyle(color: task['color']),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Due: ${task['dueDate']}',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: () {
                // Start task functionality
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: task['color'],
                foregroundColor: Colors.white,
              ),
              child: const Text('Start'),
            ),
          ],
        ),
      ),
    );
  }
} 