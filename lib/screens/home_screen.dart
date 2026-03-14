import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/training_provider.dart';
import '../widgets/empty_state_view.dart';
import 'new_training_screen.dart';
import 'training_detail_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  String _formatDate(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    return '$dd.$mm.${d.year}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(trainingProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Meine Trainings')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: _buildBody(context, ref, state),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openNewTraining(context),
        icon: const Icon(Icons.add),
        label: const Text('Neues Training'),
      ),
    );
  }

  Widget _buildBody(BuildContext context, WidgetRef ref, TrainingState state) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.trainings.isEmpty) {
      return EmptyStateView(
        onCreateTraining: () => _openNewTraining(context),
      );
    }

    // Sort trainings by date (newest first)
    final sortedTrainings = state.trainings.toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    return ListView.builder(
      itemCount: sortedTrainings.length,
      itemBuilder: (ctx, index) {
        final training = sortedTrainings[index];

        final schnitt = training.average != null
            ? training.average!.toStringAsFixed(1).replaceAll('.', ',')
            : '-';

        return ListTile(
          title: Text(
            _formatDate(training.date),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          subtitle: Text(
            [
              if (training.location != null &&
                  training.location!.trim().isNotEmpty)
                training.location!,
              'Serien: ${training.serien.length}',
              'Schnitt: $schnitt Holz',
            ].join(' · '),
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _openDetail(context, training.id),
        );
      },
    );
  }

  void _openNewTraining(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const NewTrainingScreen()),
    );
  }

  void _openDetail(BuildContext context, String trainingId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TrainingDetailScreen(trainingId: trainingId),
      ),
    );
  }
}
