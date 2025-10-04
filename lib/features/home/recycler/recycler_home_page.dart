import 'package:flutter/material.dart';

/// RecyclerHomePage
///
/// Intent:
/// - Minimal placeholder screen representing the Recycler user's home.
///
/// Inputs:
/// - None.
///
/// Outputs:
/// - Stateless UI widget.
///
/// Side effects:
/// - None.
class RecyclerHomePage extends StatelessWidget {
  const RecyclerHomePage({super.key});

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
              'Recycler Home',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'This is a placeholder for the Recycler dashboard.\n'
              'We will add real content (stats, actions, tasks) here later.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
