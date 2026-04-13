import 'package:flutter/material.dart';
import '../../../agent/profile/pages/agent_profile_main_page.dart';

/// Agent profile page wrapper that delegates to the main profile implementation.
class AgentProfilePage extends StatelessWidget {
  const AgentProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const AgentProfileMainPage();
  }
}

