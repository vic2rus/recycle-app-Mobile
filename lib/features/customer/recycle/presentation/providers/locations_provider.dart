import 'package:flutter/foundation.dart';
import '../../data/models/dropoff_location.dart';
import '../../domain/repositories/locations_repository.dart';

enum LocationsState { initial, loading, loaded, error }

class LocationsProvider extends ChangeNotifier {
  final LocationsRepository _repository;

  LocationsState _state = LocationsState.initial;
  List<DropoffLocation> _locations = [];
  String? _errorMessage;
  bool _hasFetched = false;

  LocationsProvider({required LocationsRepository repository})
      : _repository = repository;

  LocationsState get state => _state;
  List<DropoffLocation> get locations => _locations;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _state == LocationsState.loading;
  bool get hasData => _state == LocationsState.loaded && _locations.isNotEmpty;

  Future<void> prefetchLocations() async {
    if (_hasFetched || _state == LocationsState.loading) return;
    _setState(LocationsState.loading);
    _clearError();
    try {
      final list = await _repository.getLocations();
      _locations = list;
      _hasFetched = true;
      _setState(LocationsState.loaded);
    } catch (e) {
      if (kDebugMode) {
        print('LocationsProvider: fetch error: $e');
      }
      _setError('Failed to load locations');
      _setState(LocationsState.error);
    }
  }

  Future<void> refreshLocations() async {
    _hasFetched = false;
    await prefetchLocations();
  }

  void _setState(LocationsState newState) {
    _state = newState;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
  }

  void _clearError() {
    _errorMessage = null;
  }
}