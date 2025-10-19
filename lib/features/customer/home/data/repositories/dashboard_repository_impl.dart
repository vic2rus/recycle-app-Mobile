import '../../../../../features/auth/presentation/providers/auth_provider.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../datasources/dashboard_remote_datasource.dart';
import '../models/dashboard_model.dart';

/// Concrete implementation of DashboardRepository that coordinates data sources and handles authentication.
class DashboardRepositoryImpl implements DashboardRepository {
  final DashboardRemoteDataSource _remoteDataSource;
  final AuthProvider _authProvider;

  const DashboardRepositoryImpl(
    this._remoteDataSource,
    this._authProvider,
  );

  @override
  Future<DashboardModel> getDashboardData() async {
    // Get access token from auth provider
    final accessToken = _authProvider.currentUser?.accessToken;
    
    if (accessToken == null) {
      throw Exception('User not authenticated');
    }

    return await _remoteDataSource.getDashboardData(accessToken: accessToken);
  }
}