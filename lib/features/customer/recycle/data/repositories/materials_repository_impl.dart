import '../../domain/repositories/materials_repository.dart';
import '../datasources/materials_remote_datasource.dart';
import '../models/material_item.dart';

class MaterialsRepositoryImpl implements MaterialsRepository {
  final MaterialsRemoteDataSource _remoteDataSource;

  const MaterialsRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<MaterialItem>> getMaterials() async {
    return await _remoteDataSource.getMaterials();
  }
}