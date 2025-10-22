import 'package:flutter/foundation.dart';
import '../../data/models/material_item.dart';
import '../../domain/repositories/materials_repository.dart';

enum MaterialsState { initial, loading, loaded, error }

class MaterialsProvider extends ChangeNotifier {
  final MaterialsRepository _repository;

  MaterialsState _state = MaterialsState.initial;
  List<MaterialItem> _materials = [];
  String? _errorMessage;
  bool _hasFetched = false;

  MaterialsProvider({required MaterialsRepository repository})
      : _repository = repository;

  MaterialsState get state => _state;
  List<MaterialItem> get materials => _materials;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _state == MaterialsState.loading;
  bool get hasData => _state == MaterialsState.loaded && _materials.isNotEmpty;

  Future<void> prefetchMaterials() async {
    if (_hasFetched || _state == MaterialsState.loading) return;
    _setState(MaterialsState.loading);
    _clearError();
    try {
      final list = await _repository.getMaterials();
      _materials = list;
      _hasFetched = true;
      _setState(MaterialsState.loaded);
    } catch (e) {
      if (kDebugMode) {
        print('MaterialsProvider: fetch error: $e');
      }
      _setError('Failed to load materials');
      _setState(MaterialsState.error);
    }
  }

  Future<void> refreshMaterials() async {
    _hasFetched = false;
    await prefetchMaterials();
  }

  void _setState(MaterialsState newState) {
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