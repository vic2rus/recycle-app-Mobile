import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:recycler_app_mobile/core/entities/user.dart';
import 'package:recycler_app_mobile/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:recycler_app_mobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:recycler_app_mobile/features/auth/data/models/update_profile_request_model.dart';
import 'package:recycler_app_mobile/features/auth/data/models/user_model.dart';
import 'package:recycler_app_mobile/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:recycler_app_mobile/core/services/biometric_service.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// In-memory fake for [AuthLocalDataSource]. Stateful — tracks the persisted
/// user between calls, which is what the repository under test actually relies on.
class FakeLocal implements AuthLocalDataSource {
  UserModel? _user;

  @override
  Future<void> clearUser() async => _user = null;

  @override
  Future<UserModel?> getUser() async => _user;

  @override
  Future<bool> hasUser() async => _user != null;

  @override
  Future<void> saveUser(UserModel user) async => _user = user;
}

/// Mocktail mock for the remote datasource — avoids the hand-rolled
/// [UnimplementedError] stubs for every unused method.
class MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  // Register fallback values for any argument matchers that mocktail needs.
  setUpAll(() {
    registerFallbackValue(
      UpdateProfileRequestModel(firstName: '', lastName: '', phone: ''),
    );
    registerFallbackValue(UserType.customer);
  });

  test('updateProfile preserves tokens when remote response lacks tokens', () async {
    final local = FakeLocal();
    final remote = MockAuthRemoteDataSource();

    // Stub only the methods exercised by this test.
    when(() => remote.updateProfile(any(), any())).thenAnswer((invocation) async {
      final request = invocation.positionalArguments[0] as UpdateProfileRequestModel;
      final userType = invocation.positionalArguments[1] as UserType;
      // Simulate backend returning updated profile fields without tokens.
      return UserModel(
        id: '1',
        email: 'updated@example.com',
        accessToken: '',
        refreshToken: '',
        userType: userType,
        firstName: request.firstName,
        lastName: request.lastName,
        phone: request.phone,
      );
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    const secureStorage = FlutterSecureStorage();
    final biometricService = BiometricService(LocalAuthentication(), prefs, secureStorage);
    final repo = AuthRepositoryImpl(
      remoteDataSource: remote,
      localDataSource: local,
      biometricService: biometricService,
    );

    // Seed local storage with a user who has valid tokens.
    final existing = UserModel(
      id: '1',
      email: 'old@example.com',
      accessToken: 'token123',
      refreshToken: 'refresh123',
      userType: UserType.customer,
      firstName: 'Old',
      lastName: 'Name',
      phone: '123',
    );
    await local.saveUser(existing);

    // Execute the profile update.
    final user = await repo.updateProfile(
      firstName: 'New',
      lastName: 'Name',
      phone: '456',
      userType: UserType.customer,
    );

    // Returned domain user has updated profile fields and preserved tokens.
    expect(user.firstName, 'New');
    expect(user.accessToken, 'token123');

    // Local storage reflects merged data with preserved tokens.
    final stored = await local.getUser();
    expect(stored!.accessToken, 'token123');
    expect(stored.refreshToken, 'refresh123');
    expect(stored.firstName, 'New');
    expect(stored.lastName, 'Name');
    expect(stored.phone, '456');
  });
}
