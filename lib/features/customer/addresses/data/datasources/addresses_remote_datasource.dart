import 'package:recycler_app_mobile/core/network/api_client.dart';
import 'package:recycler_app_mobile/core/network/api_endpoints.dart';
import '../models/customer_address.dart';

/// Abstract interface for customer addresses remote data operations
abstract class AddressesRemoteDataSource {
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

/// Concrete implementation of AddressesRemoteDataSource using ApiClient
class AddressesRemoteDataSourceImpl implements AddressesRemoteDataSource {
  final ApiClient apiClient;

  AddressesRemoteDataSourceImpl(this.apiClient);

  @override
  Future<List<CustomerAddress>> getCustomerAddresses() async {
    final res = await apiClient.get(ApiEndpoints.customerAddresses);
    
    // Extract data node
    dynamic data = res['data'];
    if (data is Map && data.containsKey('data')) {
      data = data['data'];
    }
    
    // Handle nested addresses array
    final addresses = (data is Map && data['addresses'] is List)
        ? (data['addresses'] as List)
        : (data is List ? data : (res['addresses'] as List?) ?? const []);
    
    return addresses
        .map((e) => CustomerAddress.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<CustomerAddress> createAddress({
    required String addressLine,
    required String latitude,
    required String longitude,
    String? notes,
    bool? isDefault,
  }) async {
    final body = {
      'address_line': addressLine,
      'latitude': latitude,
      'longitude': longitude,
      if (notes != null) 'notes': notes,
      if (isDefault != null) 'is_default': isDefault,
    };
    
    final res = await apiClient.post(
      ApiEndpoints.customerAddresses,
      data: body,
    );
    
    // Extract data node
    dynamic data = res['data'];
    if (data is Map && data.containsKey('data')) {
      data = data['data'];
    }
    
    if (data is Map<String, dynamic>) {
      return CustomerAddress.fromJson(data);
    }
    
    // Fallback: return created address with provided data
    return CustomerAddress(
      addressLine: addressLine,
      latitude: latitude,
      longitude: longitude,
      notes: notes,
      isDefault: isDefault ?? false,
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
    final body = <String, dynamic>{};
    if (addressLine != null) body['address_line'] = addressLine;
    if (latitude != null) body['latitude'] = latitude;
    if (longitude != null) body['longitude'] = longitude;
    if (notes != null) body['notes'] = notes;
    if (isDefault != null) body['is_default'] = isDefault;
    
    final res = await apiClient.put(
      '${ApiEndpoints.customerAddresses}/$id',
      data: body,
    );
    
    // Extract data node
    dynamic data = res['data'];
    if (data is Map && data.containsKey('data')) {
      data = data['data'];
    }
    
    return CustomerAddress.fromJson(data as Map<String, dynamic>);
  }

  @override
  Future<void> deleteAddress(int id) async {
    await apiClient.delete('${ApiEndpoints.customerAddresses}/$id');
  }

  @override
  Future<CustomerAddress> setDefaultAddress(int id) async {
    final res = await apiClient.patch(
      ApiEndpoints.customerAddressDefault(id),
    );
    
    // Extract data node
    dynamic data = res['data'];
    if (data is Map && data.containsKey('data')) {
      data = data['data'];
    }
    
    return CustomerAddress.fromJson(data as Map<String, dynamic>);
  }
}

