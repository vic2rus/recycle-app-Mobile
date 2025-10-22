import 'package:recycler_app_mobile/core/network/api_client.dart';
import 'package:recycler_app_mobile/core/network/api_endpoints.dart';
import '../models/material_item.dart';

abstract class MaterialsRemoteDataSource {
  Future<List<MaterialItem>> getMaterials();
}

class MaterialsRemoteDataSourceImpl implements MaterialsRemoteDataSource {
  final ApiClient _apiClient;

  const MaterialsRemoteDataSourceImpl(this._apiClient);

  @override
  Future<List<MaterialItem>> getMaterials() async {
    final response = await _apiClient.get(ApiEndpoints.materials);

    final dynamic dataNode = response['data'];
    final List<dynamic> items = dataNode is List
        ? dataNode
        : (dataNode is Map<String, dynamic>
            ? (dataNode['items'] as List<dynamic>? ?? [])
            : []);

    final materials = items
        .map((e) => MaterialItem.fromJson(e as Map<String, dynamic>))
        .where((m) => m.isActive)
        .toList();

    return materials;
  }
}