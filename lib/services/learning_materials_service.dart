import '../models/learning_material.dart';
import 'data_sync_service.dart';

class LearningMaterialsService {
  static final LearningMaterialsService _instance = LearningMaterialsService._internal();
  factory LearningMaterialsService() => _instance;
  LearningMaterialsService._internal();

  final List<LearningMaterial> _materials = [];

  List<LearningMaterial> getAll() {
    return List.from(_materials);
  }

  List<LearningMaterial> getByCategory(String category) {
    return _materials.where((m) => m.category == category).toList();
  }

  void addMaterial(LearningMaterial material) {
    _materials.add(material);
    DataSyncService().enqueue('learning_materials', material.toJson(), action: 'create');
  }

  void updateMaterial(LearningMaterial material) {
    final index = _materials.indexWhere((m) => m.id == material.id);
    if (index != -1) {
      _materials[index] = material;
      DataSyncService().enqueue('learning_materials', material.toJson(), action: 'update');
    }
  }

  void deleteMaterial(String id) {
    _materials.removeWhere((m) => m.id == id);
    DataSyncService().enqueue('learning_materials', {'id': id}, action: 'delete');
  }
} 