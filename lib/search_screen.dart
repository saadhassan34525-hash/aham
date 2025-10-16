import 'package:flutter/material.dart';
import 'services/learning_materials_service.dart';
import 'services/record_service.dart';
import 'models/learning_material.dart';
import 'models/record.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final List<String> filterOptions = ['All', 'Materials', 'Tasks', 'PDF', 'Image', 'Document'];
  String selectedFilter = 'All';
  final TextEditingController searchController = TextEditingController();

  final LearningMaterialsService _materialsService = LearningMaterialsService();
  final RecordService _recordService = RecordService();

  @override
  Widget build(BuildContext context) {
    final List<LearningMaterial> materials = _materialsService.getAll();
    final List<RecordItem> tasks = _recordService.getRecentTasks();

    final String query = searchController.text.trim().toLowerCase();

    List<_SearchItem> items = [
      ...materials.map((m) => _SearchItem(
            title: m.title,
            subtitle: m.type,
            kind: 'Material',
            icon: m.type == 'PDF'
                ? Icons.picture_as_pdf
                : m.type == 'Image'
                    ? Icons.image
                    : Icons.description,
          )),
      ...tasks.map((t) => _SearchItem(
            title: t.title,
            subtitle: t.status,
            kind: 'Task',
            icon: Icons.assignment,
          )),
    ];

    if (selectedFilter != 'All') {
      items = items.where((i) {
        if (selectedFilter == 'Materials') return i.kind == 'Material';
        if (selectedFilter == 'Tasks') return i.kind == 'Task';
        return i.subtitle.toLowerCase() == selectedFilter.toLowerCase();
      }).toList();
    }

    if (query.isNotEmpty) {
      items = items
          .where((i) => i.title.toLowerCase().contains(query) || i.subtitle.toLowerCase().contains(query))
          .toList();
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.blue,
        automaticallyImplyLeading: true,
        title: TextField(
          controller: searchController,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Search...',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: IconButton(
              icon: const Icon(Icons.filter_list),
              onPressed: () {},
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: BorderSide.none,
            ),
            filled: true,
            fillColor: Colors.grey[200],
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: filterOptions.map((option) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: FilterChip(
                      label: Text(option),
                      selected: selectedFilter == option,
                      onSelected: (bool selected) {
                        setState(() {
                          selectedFilter = option;
                        });
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: items.isEmpty
                  ? Center(
                      child: Text(
                        'No results found.',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    )
                  : ListView.builder(
                      itemCount: items.length,
                itemBuilder: (context, index) {
                        final item = items[index];
                  return Card(
                    child: ListTile(
                            leading: Icon(item.icon, color: const Color(0xFF007BFF)),
                            title: Text(
                              item.title,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                            subtitle: Text(
                              '${item.kind} • ${item.subtitle}',
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                      trailing: const Icon(Icons.more_vert),
                    ),
                  );
                },
              ),
            ),
          ],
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
        BottomNavigationBarItem(icon: Icon(Icons.notifications), label: 'Notifications'),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
      ],
      onTap: (index) {
        // Handle navigation
      },
    );
  }
}

class _SearchItem {
  final String title;
  final String subtitle;
  final String kind; // Material or Task
  final IconData icon;
  _SearchItem({required this.title, required this.subtitle, required this.kind, required this.icon});
}