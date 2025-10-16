import 'package:flutter/material.dart';

class EducationalCompletedScreen extends StatelessWidget {
  const EducationalCompletedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> completedTasks = [
      {
        'title': 'Alphabet Adventure',
        'description': 'Completed the interactive alphabet learning game',
        'category': 'Communication',
        'completedDate': 'Today',
        'score': 95,
        'icon': Icons.gamepad,
        'color': Colors.blue,
      },
      {
        'title': 'Emotion Recognition Quiz',
        'description': 'Successfully identified facial expressions and emotions',
        'category': 'Social Skills',
        'completedDate': 'Yesterday',
        'score': 88,
        'icon': Icons.psychology,
        'color': Colors.purple,
      },
      {
        'title': 'Fine Motor Exercise Set',
        'description': 'Completed hand-eye coordination exercises',
        'category': 'Motor Skills',
        'completedDate': '2 days ago',
        'score': 92,
        'icon': Icons.fitness_center,
        'color': Colors.orange,
      },
      {
        'title': 'Sign Language Basics',
        'description': 'Learned 10 basic sign language gestures',
        'category': 'Communication',
        'completedDate': '3 days ago',
        'score': 85,
        'icon': Icons.gesture,
        'color': Colors.green,
      },
      {
        'title': 'Social Story Reading',
        'description': 'Read and discussed interactive social scenarios',
        'category': 'Social Skills',
        'completedDate': '1 week ago',
        'score': 90,
        'icon': Icons.book,
        'color': Colors.teal,
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Completed Tasks',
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
        itemCount: completedTasks.length,
        itemBuilder: (context, index) {
          return _buildCompletedTaskCard(completedTasks[index]);
        },
      ),
    );
  }

  Widget _buildCompletedTaskCard(Map<String, dynamic> task) {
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
                        'Completed: ${task['completedDate']}',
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
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                '${task['score']}%',
                style: const TextStyle(
                  color: Colors.green,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
} 