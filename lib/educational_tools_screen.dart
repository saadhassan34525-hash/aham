import 'package:flutter/material.dart';

class EducationalToolsScreen extends StatefulWidget {
  const EducationalToolsScreen({super.key});

  @override
  State<EducationalToolsScreen> createState() => _EducationalToolsScreenState();
}

class _EducationalToolsScreenState extends State<EducationalToolsScreen> {
  int _selectedCategory = 0;
  final List<String> categories = [
    'All', 'Games', 'Quizzes', 'Videos', 'Exercises'
  ];
  final List<Color> categoryColors = [
    const Color(0xFF6EC4DB), const Color(0xFF494442),
    const Color(0xFF2EC4B6), const Color(0xFF534E47),
    const Color(0xFF635B5C), const Color(0xFFA8D5BA),
  ];

  final List<Map<String, dynamic>> tools = [
    {
      'name': 'Alphabet Adventure',
      'category': 'Games',
      'icon': Icons.gamepad,
      'description': 'Learn letters through interactive gameplay',
      'skill': 'Communication',
      'source': 'ABC Learning Co.',
    },
    {
      'name': 'Emotion Cards',
      'category': 'Quizzes',
      'icon': Icons.quiz,
      'description': 'Identify facial expressions and emotions',
      'skill': 'Social Skills',
      'source': 'In-App Resource',
    },
    {
      'name': 'Sign Language Videos',
      'category': 'Videos',
      'icon': Icons.video_library,
      'description': 'Basic sign language tutorials',
      'skill': 'Communication',
      'source': 'ASL Kids',
    },
    {
      'name': 'Fine Motor Exercises',
      'category': 'Exercises',
      'icon': Icons.fitness_center,
      'description': 'Improve hand-eye coordination',
      'skill': 'Motor Skills',
      'source': 'OT Tools',
    },
    {
      'name': 'Social Stories',
      'category': 'Storytelling',
      'icon': Icons.book,
      'description': 'Interactive social scenarios',
      'skill': 'Social Skills',
      'source': 'In-App Resource',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final filteredTools = _selectedCategory == 0
        ? tools
        : tools.where((t) => t['category'] == categories[_selectedCategory]).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Educational Tools', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
        centerTitle: true,
        elevation: 2,
        backgroundColor: Colors.white,
        foregroundColor: Colors.blue,
      ),
      backgroundColor: Colors.white,
      body: Column(
        children: [
          SizedBox(
            height: 60,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(
                      categories[index],
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                    selected: _selectedCategory == index,
                    onSelected: (selected) {
                      setState(() {
                        _selectedCategory = selected ? index : 0;
                      });
                    },
                    backgroundColor: Colors.white,
                    selectedColor: categoryColors[index],
                    labelStyle: TextStyle(
                      color: _selectedCategory == index ? Colors.white : Colors.blue,
                    ),
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.8,
              ),
              itemCount: filteredTools.length,
              itemBuilder: (context, index) {
                return _buildToolCard(filteredTools[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToolCard(Map<String, dynamic> tool) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      elevation: 4,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _showToolDetails(tool),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 100,
              decoration: BoxDecoration(
                color: categoryColors[categories.indexOf(tool['category'])],
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Center(
                child: Icon(tool['icon'], size: 48, color: Colors.white),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tool['name'],
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tool['description'],
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 12,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Chip(
                    label: Text(
                      tool['skill'],
                      style: const TextStyle(fontSize: 10),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                    backgroundColor: Colors.grey[200],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tool['source'],
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 10,
                      fontStyle: FontStyle.italic,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showToolDetails(Map<String, dynamic> tool) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.7,
          decoration: const BoxDecoration(
            color: Color(0xFFFFFBEA),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Center(
                child: Container(
                  width: 60,
                  height: 6,
                  decoration: BoxDecoration(
                    color: Colors.grey[400],
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tool['name'],
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 2,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Category: ${tool['category']}',
                        style: TextStyle(color: Colors.grey[600]),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Focus Skill: ${tool['skill']}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Instructions:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'This interactive tool will help develop important skills through play. '
                            'Follow the on-screen instructions and have fun while learning!',
                        overflow: TextOverflow.visible,
                        softWrap: true,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        // Start tool functionality
                      },
                      child: const Text('Start Tool'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}