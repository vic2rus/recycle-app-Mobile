import '../../domain/repositories/addresses_repository.dart';
import '../datasources/addresses_remote_datasource.dart';
import '../models/customer_address.dart';

/// Concrete implementation of AddressesRepository
class AddressesRepositoryImpl implements AddressesRepository {
  final AddressesRemoteDataSource remoteDataSource;

  AddressesRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<CustomerAddress>> getCustomerAddresses() async {
    return await remoteDataSource.getCustomerAddresses();
  }

  @override
  Future<CustomerAddress> createAddress({
    required String addressLine,
    required String latitude,
    required String longitude,
    String? notes,
    bool? isDefault,
  }) async {
    return await remoteDataSource.createAddress(
      addressLine: addressLine,
      latitude: latitude,
      longitude: longitude,
      notes: notes,
      isDefault: isDefault,
    );
  }

  @override
  Future<CustomerAddress> updateAddress({
    required int id,
    String? addressLine,
    String? latitude,
    String? longitude,
    String? notes,
    bool? isDefault,
  }) async {
    return await remoteDataSource.updateAddress(
      id: id,
      addressLine: addressLine,
      latitude: latitude,
      longitude: longitude,
      notes: notes,
      isDefault: isDefault,
    );
  }

  @override
  Future<void> deleteAddress(int id) async {
    return await remoteDataSource.deleteAddress(id);
  }

  @override
  Future<CustomerAddress> setDefaultAddress(int id) async {
    return await remoteDataSource.setDefaultAddress(id);
  }
}

