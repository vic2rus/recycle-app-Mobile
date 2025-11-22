import 'package:flutter/foundation.dart';
import 'package:recycler_app_mobile/features/customer/achievements/domain/repositories/achievements_repository.dart';
import 'package:recycler_app_mobile/features/customer/home/data/models/achievement_model.dart';

/// Enum representing different achievement loading states.
enum AchievementsState {
  initial,
  loading,
  loaded,
  error,
}

/// Provider for managing achievements state.
class AchievementsProvider extends ChangeNotifier {
  final AchievementsRepository _repository;

  AchievementsProvider({required AchievementsRepository repository})
      : _repository = repository;

  AchievementsState _state = AchievementsState.initial;
  List<AchievementModel> _achievements = [];
  String? _errorMessage;

  AchievementsState get state => _state;
  List<AchievementModel> get achievements => _achievements;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _state == AchievementsState.loading;

  /// Fetches achievements from the repository.
  Future<void> fetchAchievements() async {
    _state = AchievementsState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _achievements = await _repository.getAchievements();
      _state = AchievementsState.loaded;
      if (kDebugMode) {
        print('✅ Achievements loaded: ${_achievements.length} items');
        for (var achievement in _achievements) {
          print('  - ${achievement.name}: ${achievement.isUnlocked ? "UNLOCKED" : "LOCKED"}');
        }
      }
    } catch (e) {
      _errorMessage = e.toString();
      _state = AchievementsState.error;
      if (kDebugMode) {
        print('❌ Failed to load achievements: $e');
      }
    } finally {
      notifyListeners();
    }
  }
}

