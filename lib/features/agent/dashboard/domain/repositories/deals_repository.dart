import '../../../../customer/home/data/models/top_deal_model.dart';

/// Abstract repository interface for deals operations.
abstract class DealsRepository {
  /// Fetch all active deals.
  Future<List<TopDealModel>> getDeals();
}

