import '../../data/models/material_item.dart';

abstract class MaterialsRepository {
  Future<List<MaterialItem>> getMaterials();
}