// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:recycler_app_mobile/main.dart';
import 'package:recycler_app_mobile/core/network/api_client.dart';
import 'package:recycler_app_mobile/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:recycler_app_mobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:recycler_app_mobile/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:recycler_app_mobile/features/auth/domain/usecases/login_usecase.dart';

void main() {
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    // Initialize test dependencies
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final apiClient = ApiClient();
    final authLocalDataSource = AuthLocalDataSourceImpl(prefs);
    final authRemoteDataSource = AuthRemoteDataSourceImpl(apiClient);
    final authRepository = AuthRepositoryImpl(
      remoteDataSource: authRemoteDataSource,
      localDataSource: authLocalDataSource,
    );
    final loginUseCase = LoginUseCase(authRepository);

    // Build our app and trigger a frame.
    await tester.pumpWidget(MyApp(
      authRepository: authRepository,
      loginUseCase: loginUseCase,
    ));

    // Verify that our counter starts at 0.
    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);

    // Tap the '+' icon and trigger a frame.
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    // Verify that our counter has incremented.
    expect(find.text('0'), findsNothing);
    expect(find.text('1'), findsOneWidget);
  });
}
