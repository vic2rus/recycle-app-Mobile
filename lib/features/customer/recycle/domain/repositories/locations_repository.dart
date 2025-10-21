import '../../data/models/dropoff_location.dart';
import '../../data/datasources/locations_remote_datasource.dart';

abstract class LocationsRepository {
  Future<List<DropoffLocation>> getLocations();
}

class LocationsRepositoryImpl implements LocationsRepository {
  final LocationsRemoteDataSource _remoteDataSource;

  const LocationsRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<DropoffLocation>> getLocations() async {
    return await _remoteDataSource.getLocations();
  }
}