import 'package:flutter/material.dart';

/// AgentHomePage
///
/// Intent:
/// - Minimal placeholder screen representing the Agent user's home.
///
/// Inputs:
/// - None.
///
/// Outputs:
/// - Stateless UI widget.
///
/// Side effects:
/// - None.
class AgentHomePage extends StatelessWidget {
  const AgentHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Agent Home',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'This is a placeholder for the Agent dashboard.\n'
              'We will add real content for agents here later.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
