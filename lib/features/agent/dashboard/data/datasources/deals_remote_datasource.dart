import '../../../../../core/network/api_client.dart';
import '../../../../../core/network/api_endpoints.dart';
import '../../../../customer/home/data/models/top_deal_model.dart';

/// Abstract interface for deals remote data operations.
abstract class DealsRemoteDataSource {
  /// Fetch all active deals.
  Future<List<TopDealModel>> getDeals();
}

/// Concrete implementation of DealsRemoteDataSource using ApiClient for HTTP operations.
class DealsRemoteDataSourceImpl implements DealsRemoteDataSource {
  final ApiClient _apiClient;

  const DealsRemoteDataSourceImpl(this._apiClient);

  @override
  Future<List<TopDealModel>> getDeals() async {
    try {
      final response = await _apiClient.get(ApiEndpoints.deals);

      // Handle response structure: { data: [ ... ] }
      final dynamic dataNode = response['data'];
      final List<dynamic> items = dataNode is List
          ? dataNode
          : (dataNode is Map<String, dynamic>
              ? (dataNode['deals'] as List<dynamic>? ??
                  dataNode['items'] as List<dynamic>? ??
                  [])
              : []);

      return items
          .map((deal) => TopDealModel.fromJson(deal as Map<String, dynamic>))
          .toList();
    } catch (e) {
      rethrow;
    }
  }
}

