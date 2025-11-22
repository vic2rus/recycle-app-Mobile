import 'package:flutter/foundation.dart';
import '../../data/models/material_item.dart';

class CartItem {
  final MaterialItem material;
  final int quantity;
  final int? computedPoints; // from preview, optional
  final String? imageBase64; // base64 encoded image data

  CartItem({
    required this.material, 
    required this.quantity, 
    this.computedPoints,
    this.imageBase64,
  });

  Map<String, dynamic> toPreviewJson() => {
        'material_id': material.id,
        'quantity': quantity,
      };

  /// Convert to API payload format with base64 image
  Map<String, dynamic> toApiJson() => {
        'material_id': material.id,
        'quantity': quantity,
        if (imageBase64 != null) 'image_base64': imageBase64,
      };
}

class SubmissionCartProvider extends ChangeNotifier {
  int? _locationId;
  final List<CartItem> _items = [];
  
  // Submission type: 'pickup' or 'dropoff'
  String _type = 'dropoff'; // Default to dropoff
  
  // Address fields for pickup submissions
  String? _pickupAddressLine;
  String? _pickupLatitude;
  String? _pickupLongitude;
  String? _pickupNotes;
  int? _customerAddressId;

  int? get locationId => _locationId;
  List<CartItem> get items => List.unmodifiable(_items);
  String get type => _type;
  String? get pickupAddressLine => _pickupAddressLine;
  String? get pickupLatitude => _pickupLatitude;
  String? get pickupLongitude => _pickupLongitude;
  String? get pickupNotes => _pickupNotes;
  int? get customerAddressId => _customerAddressId;

  /// Check if all required fields are present based on submission type
  bool get hasRequiredFields {
    // Items with images are always required
    if (_items.isEmpty || !_items.every((item) => item.imageBase64 != null && item.imageBase64!.isNotEmpty)) {
      return false;
    }
    
    // Location is always required (for both pickup and dropoff)
    if (_locationId == null) {
      return false;
    }

    // For pickup, either customerAddressId OR inline address fields must be set
    if (_type == 'pickup') {
      if (_customerAddressId != null) {
        return true; // Using saved address
      }
      // Using inline address - all three fields required
      return _pickupAddressLine != null && 
             _pickupLatitude != null && 
             _pickupLongitude != null;
    }
    
    return true;
  }

  void setLocationId(int? id) {
    _locationId = id;
    notifyListeners();
  }

  /// Set submission type ('pickup' or 'dropoff')
  void setType(String type) {
    _type = type;
    notifyListeners();
  }

  /// Set pickup address using saved address ID
  void setPickupAddressFromSaved({
    required int customerAddressId,
    required String addressLine,
    required String latitude,
    required String longitude,
    String? notes,
  }) {
    _customerAddressId = customerAddressId;
    _pickupAddressLine = addressLine;
    _pickupLatitude = latitude;
    _pickupLongitude = longitude;
    _pickupNotes = notes;
    notifyListeners();
  }

  /// Set pickup address using inline fields (from Google Places)
  void setPickupAddressInline({
    required String addressLine,
    required String latitude,
    required String longitude,
    String? notes,
  }) {
    _customerAddressId = null; // Clear saved address ID
    _pickupAddressLine = addressLine;
    _pickupLatitude = latitude;
    _pickupLongitude = longitude;
    _pickupNotes = notes;
    notifyListeners();
  }

  /// Clear pickup address data
  void clearPickupAddress() {
    _customerAddressId = null;
    _pickupAddressLine = null;
    _pickupLatitude = null;
    _pickupLongitude = null;
    _pickupNotes = null;
    notifyListeners();
  }

  void addItem(MaterialItem material, int quantity, {int? computedPoints, String? imageBase64}) {
    _items.add(CartItem(
      material: material, 
      quantity: quantity, 
      computedPoints: computedPoints,
      imageBase64: imageBase64,
    ));
    notifyListeners();
  }

  void removeItemAt(int index) {
    if (index >= 0 && index < _items.length) {
      _items.removeAt(index);
      notifyListeners();
    }
  }

  void updateItemAt(int index, {int? quantity, int? computedPoints, String? imageBase64, MaterialItem? material}) {
    if (index >= 0 && index < _items.length) {
      final current = _items[index];
      _items[index] = CartItem(
        material: material ?? current.material,
        quantity: quantity ?? current.quantity,
        computedPoints: computedPoints ?? current.computedPoints,
        imageBase64: imageBase64 ?? current.imageBase64,
      );
      notifyListeners();
    }
  }

  void clear() {
    _locationId = null;
    _items.clear();
    _type = 'dropoff'; // Reset to default
    _customerAddressId = null;
    _pickupAddressLine = null;
    _pickupLatitude = null;
    _pickupLongitude = null;
    _pickupNotes = null;
    notifyListeners();
  }

  int get computedTotalPoints => _items.fold(0, (sum, item) => sum + (item.computedPoints ?? 0));

  /// Convert items to API payload format with base64 images
  List<Map<String, dynamic>> toCreatePayloadItems() {
    return _items.map((e) => e.toApiJson()).toList();
  }
}