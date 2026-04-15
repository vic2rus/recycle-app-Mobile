import 'package:flutter/material.dart';
import '../../data/models/customer_address.dart';
import '../../domain/repositories/addresses_repository.dart';

/// Provider for managing customer addresses state
class AddressesProvider extends ChangeNotifier {
  final AddressesRepository repository;

  AddressesProvider({required this.repository});

  // Saved addresses list
  final List<CustomerAddress> _addresses = [];
  List<CustomerAddress> get addresses => List.unmodifiable(_addresses);
  bool _isAddressesLoading = false;
  bool get isAddressesLoading => _isAddressesLoading;
  String? _addressesError;
  String? get addressesError => _addressesError;

  // Add form state
  String _addressLine = '';
  String _latitude = '';
  String _longitude = '';
  String _notes = '';
  bool _isDefault = false;
  bool _isSaving = false;

  String get addressLine => _addressLine;
  String get latitude => _latitude;
  String get longitude => _longitude;
  String get notes => _notes;
  bool get isDefault => _isDefault;
  bool get isSaving => _isSaving;

  /// Check if form can be saved
  bool get canSave => 
    _addressLine.isNotEmpty && 
    _latitude.isNotEmpty && 
    _longitude.isNotEmpty &&
    !_isSaving;

  /// Update address line
  void updateAddressLine(String value) {
    _addressLine = value;
    notifyListeners();
  }

  /// Update latitude
  void updateLatitude(String value) {
    _latitude = value;
    notifyListeners();
  }

  /// Update longitude
  void updateLongitude(String value) {
    _longitude = value;
    notifyListeners();
  }

  /// Update notes
  void updateNotes(String value) {
    _notes = value;
    notifyListeners();
  }

  /// Update is default flag
  void updateIsDefault(bool value) {
    _isDefault = value;
    notifyListeners();
  }

  /// Set address from Google Places or saved address
  void setAddressData({
    required String addressLine,
    required String latitude,
    required String longitude,
    String? notes,
  }) {
    _addressLine = addressLine;
    _latitude = latitude;
    _longitude = longitude;
    _notes = notes ?? '';
    notifyListeners();
  }

  /// Clear form state
  void clearForm() {
    _addressLine = '';
    _latitude = '';
    _longitude = '';
    _notes = '';
    _isDefault = false;
    notifyListeners();
  }

  /// Load all customer addresses
  Future<void> loadCustomerAddresses() async {
    _isAddressesLoading = true;
    _addressesError = null;
    notifyListeners();
    try {
      final fetched = await repository.getCustomerAddresses();
      _addresses
        ..clear()
        ..addAll(fetched);
    } catch (e) {
      _addressesError = e.toString();
    } finally {
      _isAddressesLoading = false;
      notifyListeners();
    }
  }

  /// Save a new address
  Future<bool> saveAddress() async {
    if (!canSave) return false;
    
    _isSaving = true;
    notifyListeners();
    try {
      await repository.createAddress(
        addressLine: _addressLine,
        latitude: _latitude,
        longitude: _longitude,
        notes: _notes.isEmpty ? null : _notes,
        isDefault: _isDefault,
      );
      clearForm();
      return true;
    } catch (e) {
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  /// Delete an address by ID
  Future<bool> deleteAddressById(int id) async {
    try {
      await repository.deleteAddress(id);
      await loadCustomerAddresses();
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Set an address as default
  Future<bool> setAsDefault(int id) async {
    try {
      await repository.setDefaultAddress(id);
      await loadCustomerAddresses();
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Get default address if any
  CustomerAddress? get defaultAddress {
    try {
      return _addresses.firstWhere((addr) => addr.isDefault);
    } catch (_) {
      return null;
    }
  }
}

