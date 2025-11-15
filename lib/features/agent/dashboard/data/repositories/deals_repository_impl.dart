import '../../domain/repositories/deals_repository.dart';
import '../datasources/deals_remote_datasource.dart';
import '../../../../customer/home/data/models/top_deal_model.dart';

/// Concrete implementation of DealsRepository that coordinates data sources.
class DealsRepositoryImpl implements DealsRepository {
  final DealsRemoteDataSource _remoteDataSource;

  const DealsRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<TopDealModel>> getDeals() async {
    return await _remoteDataSource.getDeals();
  }
}

