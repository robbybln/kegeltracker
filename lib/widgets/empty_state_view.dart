import 'package:flutter/material.dart';

class EmptyStateView extends StatelessWidget {
  final VoidCallback onCreateTraining;

  const EmptyStateView({super.key, required this.onCreateTraining});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Erstes Training erfassen',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: onCreateTraining,
            child: const Text('Neues Training starten'),
          ),
        ],
      ),
    );
  }
}
