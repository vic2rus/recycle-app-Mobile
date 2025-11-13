import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:recycler_app_mobile/core/services/push_notifications_service.dart';
import 'package:recycler_app_mobile/core/utils/double_back_to_exit_mixin.dart';

/// Home page for agent users with dashboard functionality.
class AgentHomePage extends StatefulWidget {
  const AgentHomePage({super.key});

  @override
  State<AgentHomePage> createState() => _AgentHomePageState();
}

class _AgentHomePageState extends State<AgentHomePage> with DoubleBackToExitMixin {
  @override
  void initState() {
    super.initState();
    if (kDebugMode) {
      print('AgentHomePage: Initialized - agent successfully navigated to home screen');
    }
    // Reconcile push token state right after login without unnecessary prompts
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final service = context.read<PushNotificationsService>();
      service.reconcileWithServerAfterLogin();
    });
  }

  /// FCM permissions are handled by PushNotificationsService

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, dynamic result) {
        if (!didPop) {
          handleBackPress();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Agent Home'),
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        ),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.work,
                size: 100,
                color: Colors.blue,
              ),
              SizedBox(height: 20),
              Text(
                'Welcome to Agent Home',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 10),
              Text(
                'Agent features coming soon...',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}