import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'models/learning_material.dart';
import 'services/learning_materials_service.dart';

class LearningMaterialsScreen extends StatefulWidget {
  const LearningMaterialsScreen({super.key});

  @override
  State<LearningMaterialsScreen> createState() => _LearningMaterialsScreenState();
}

class _LearningMaterialsScreenState extends State<LearningMaterialsScreen> {
  final List<String> categoriesRow1 = ['Communication', 'Floor', 'Power Skills'];
  final List<String> categoriesRow2 = ['Social Skills', 'Primary', 'Integration'];
  String? selectedCategory;
  final LearningMaterialsService _materialsService = LearningMaterialsService();

  Future<void> _browseFiles() async {
    final result = await FilePicker.platform.pickFiles(allowMultiple: true);
    if (result == null) return;

    for (final file in result.files) {
      final path = file.path ?? '';
      final name = file.name;
      final ext = name.split('.').last.toLowerCase();
      final type = (ext == 'pdf') ? 'PDF' : (['png','jpg','jpeg','gif','bmp','webp'].contains(ext) ? 'Image' : 'Document');
      final material = LearningMaterial(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: name,
        description: path,
        category: selectedCategory ?? 'Uncategorized',
        type: type,
        url: path,
      );
      _materialsService.addMaterial(material);
    }
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${result.files.length} file(s) added.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<LearningMaterial> materials = selectedCategory == null
        ? _materialsService.getAll()
        : _materialsService.getByCategory(selectedCategory!);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Learning Materials',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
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
              'Upload',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'View Materials.',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Upload Materials',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Drop and drop files here or browse to upload.\nSupported file types: PDF, HPL, Image',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 16),
            const Divider(height: 1, thickness: 1),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 40),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  const Text(
                    'Drag and drop files here',
                    style: TextStyle(
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.insert_drive_file, size: 20),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: _browseFiles,
                        child: const Text(
                          'Browse Files',
                          style: TextStyle(
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'Category',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: categoriesRow1.map((category) {
                return _buildCategoryChip(category);
              }).toList(),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: categoriesRow2.map((category) {
                return _buildCategoryChip(category);
              }).toList(),
            ),
            const SizedBox(height: 24),
            if (materials.isNotEmpty) ...[
              const Text(
                'Materials',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ...materials.map(_buildMaterialTile).toList(),
            ] else ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'No materials uploaded yet.',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryChip(String category) {
    return ChoiceChip(
      label: Text(
        category,
        overflow: TextOverflow.ellipsis,
        maxLines: 1,
      ),
      selected: selectedCategory == category,
      onSelected: (bool selected) {
        setState(() {
          selectedCategory = selected ? category : null;
        });
      },
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }

  Widget _buildMaterialTile(LearningMaterial material) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: ListTile(
        title: Text(
          material.title,
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          material.description,
          overflow: TextOverflow.ellipsis,
          maxLines: 2,
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(material.type, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 4),
            Text(material.category, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}