import 'package:local_auth/local_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:recycler_app_mobile/core/network/api_client.dart';
import 'package:recycler_app_mobile/core/services/biometric_service.dart';
import 'package:recycler_app_mobile/core/services/push_notifications_service.dart';
import 'package:recycler_app_mobile/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:recycler_app_mobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:recycler_app_mobile/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:recycler_app_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:recycler_app_mobile/features/customer/home/data/datasources/dashboard_local_datasource.dart';
import 'package:recycler_app_mobile/features/customer/home/data/datasources/dashboard_remote_datasource.dart';
import 'package:recycler_app_mobile/features/customer/home/data/datasources/submissions_remote_datasource.dart';
import 'package:recycler_app_mobile/features/customer/home/data/repositories/submissions_repository_impl.dart';
import 'package:recycler_app_mobile/features/customer/home/domain/repositories/submissions_repository.dart';
import 'package:recycler_app_mobile/features/customer/achievements/data/datasources/achievements_remote_datasource.dart';
import 'package:recycler_app_mobile/features/customer/achievements/data/repositories/achievements_repository_impl.dart';
import 'package:recycler_app_mobile/features/agent/dashboard/data/datasources/agent_submissions_remote_datasource.dart';
import 'package:recycler_app_mobile/features/agent/dashboard/data/repositories/agent_submissions_repository_impl.dart';
import 'package:recycler_app_mobile/features/agent/dashboard/data/datasources/deals_remote_datasource.dart';
import 'package:recycler_app_mobile/features/agent/dashboard/data/repositories/deals_repository_impl.dart';
import 'package:recycler_app_mobile/features/agent/review/data/datasources/review_remote_datasource.dart';
import 'package:recycler_app_mobile/features/agent/review/data/repositories/review_repository_impl.dart';

/// Holds all top-level application dependencies, wired once at startup.
///
/// Responsibilities: create concrete classes, wire shared instances together,
/// and expose typed accessors to the widget tree.
/// No business logic belongs here.
class AppDependencies {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;
  final BiometricService biometricService;
  final AuthRepository authRepository;
  final DashboardRemoteDataSourceImpl dashboardRemoteDataSource;
  final DashboardLocalDataSourceImpl dashboardLocalDataSource;
  final SubmissionsRepository submissionsRepository;
  final AgentSubmissionsRepositoryImpl agentSubmissionsRepository;
  final DealsRepositoryImpl dealsRepository;
  final ReviewRepositoryImpl reviewRepository;
  final AchievementsRepositoryImpl achievementsRepository;
  final PushNotificationsService pushNotificationsService;

  const AppDependencies._({
    required this.apiClient,
    required this.sharedPreferences,
    required this.biometricService,
    required this.authRepository,
    required this.dashboardRemoteDataSource,
    required this.dashboardLocalDataSource,
    required this.submissionsRepository,
    required this.agentSubmissionsRepository,
    required this.dealsRepository,
    required this.reviewRepository,
    required this.achievementsRepository,
    required this.pushNotificationsService,
  });

  /// Build and wire all dependencies. Call once from [main].
  static Future<AppDependencies> initialize() async {
    final sharedPreferences = await SharedPreferences.getInstance();
    const secureStorage = FlutterSecureStorage();
    final localAuth = LocalAuthentication();

    final apiClient = ApiClient();
    final biometricService = BiometricService(localAuth, sharedPreferences, secureStorage);

    final authRepository = AuthRepositoryImpl(
      remoteDataSource: AuthRemoteDataSourceImpl(apiClient),
      localDataSource: AuthLocalDataSourceImpl(sharedPreferences, secureStorage),
      biometricService: biometricService,
    );

    final dashboardRemoteDataSource = DashboardRemoteDataSourceImpl(apiClient);
    final dashboardLocalDataSource = DashboardLocalDataSourceImpl(sharedPreferences);
    final submissionsRepository = SubmissionsRepositoryImpl(
      SubmissionsRemoteDataSourceImpl(apiClient),
    );

    final agentSubmissionsRepository = AgentSubmissionsRepositoryImpl(
      AgentSubmissionsRemoteDataSourceImpl(apiClient),
    );
    final dealsRepository = DealsRepositoryImpl(DealsRemoteDataSourceImpl(apiClient));
    final reviewRepository = ReviewRepositoryImpl(ReviewRemoteDataSourceImpl(apiClient));
    final achievementsRepository = AchievementsRepositoryImpl(
      AchievementsRemoteDataSourceImpl(apiClient),
    );
    final pushNotificationsService = PushNotificationsService(apiClient, sharedPreferences);

    return AppDependencies._(
      apiClient: apiClient,
      sharedPreferences: sharedPreferences,
      biometricService: biometricService,
      authRepository: authRepository,
      dashboardRemoteDataSource: dashboardRemoteDataSource,
      dashboardLocalDataSource: dashboardLocalDataSource,
      submissionsRepository: submissionsRepository,
      agentSubmissionsRepository: agentSubmissionsRepository,
      dealsRepository: dealsRepository,
      reviewRepository: reviewRepository,
      achievementsRepository: achievementsRepository,
      pushNotificationsService: pushNotificationsService,
    );
  }
}
