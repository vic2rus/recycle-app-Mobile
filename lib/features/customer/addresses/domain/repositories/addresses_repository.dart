import '../../data/models/customer_address.dart';

/// Abstract repository interface for customer addresses data operations
abstract class AddressesRepository {
  /// Fetch all addresses for the authenticated customer
  Future<List<CustomerAddress>> getCustomerAddresses();
  
  /// Create a new address for the authenticated customer
  Future<CustomerAddress> createAddress({
    required String addressLine,
    required String latitude,
    required String longitude,
    String? notes,
    bool? isDefault,
  });
  
  /// Update an existing address
  Future<CustomerAddress> updateAddress({
    required int id,
    String? addressLine,
    String? latitude,
    String? longitude,
    String? notes,
    bool? isDefault,
  });
  
  /// Delete an address by ID
  Future<void> deleteAddress(int id);
  
  /// Set an address as default
  Future<CustomerAddress> setDefaultAddress(int id);
}

