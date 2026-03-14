import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/serie.dart';
import '../providers/training_provider.dart';
import '../widgets/series_input_form.dart';
import '../widgets/series_row.dart';
import '../widgets/summary_bar.dart';
import 'edit_training_screen.dart';

class TrainingDetailScreen extends ConsumerStatefulWidget {
  final String trainingId;

  const TrainingDetailScreen({super.key, required this.trainingId});

  @override
  ConsumerState<TrainingDetailScreen> createState() =>
      _TrainingDetailScreenState();
}

class _TrainingDetailScreenState extends ConsumerState<TrainingDetailScreen> {
  int? editingSeriesIndex;

  String _formatDate(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    return '$dd.$mm.${d.year}';
  }

  void _onSerieConfirmed(Serie serie) {
    final state = ref.read(trainingProvider);
    final training = state.trainings
        .where((t) => t.id == widget.trainingId)
        .firstOrNull;
    if (training == null) return;

    final serieWithOrder = Serie(
      volle: serie.volle,
      abraeumen: serie.abraeumen,
      gesamt: serie.gesamt,
      sortOrder: training.serien.length,
    );

    ref.read(trainingProvider.notifier).addSerie(
          widget.trainingId,
          serieWithOrder,
        );
  }

  void _onSeriesTapped(int index) {
    setState(() {
      if (editingSeriesIndex == index) {
        editingSeriesIndex = null; // Toggle collapse
      } else {
        editingSeriesIndex = index; // Expand this series (closes others)
      }
    });
  }

  void _onEditCancel() {
    setState(() {
      editingSeriesIndex = null;
    });
  }

  void _onEditConfirmed(Serie updatedSerie, int sortOrder) {
    final serieWithOrder = Serie(
      volle: updatedSerie.volle,
      abraeumen: updatedSerie.abraeumen,
      gesamt: updatedSerie.gesamt,
      sortOrder: sortOrder,
    );

    ref.read(trainingProvider.notifier).updateSerie(
          widget.trainingId,
          serieWithOrder,
        );

    setState(() {
      editingSeriesIndex = null;
    });
  }

  Future<void> _showRemoveConfirmation(int sortOrder) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Serie entfernen?'),
        content: Text(
          'Serie ${sortOrder + 1} wirklich entfernen? Dies kann nicht rückgängig gemacht werden.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Abbrechen'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Entfernen'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      ref.read(trainingProvider.notifier).deleteSerie(
            widget.trainingId,
            sortOrder,
          );
      setState(() {
        editingSeriesIndex = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(trainingProvider);
    final training = state.trainings
        .where((t) => t.id == widget.trainingId)
        .firstOrNull;

    if (training == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Training')),
        body: const Center(child: Text('Training nicht gefunden.')),
      );
    }

    final colorScheme = Theme.of(context).colorScheme;
    final canAddMore = training.serien.length < maxSeriesCount &&
                       editingSeriesIndex == null;
    final gesamtholz =
        training.serien.fold<int>(0, (sum, s) => sum + s.gesamt);
    final schnitt = training.average ?? 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Training'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      EditTrainingScreen(trainingId: widget.trainingId),
                ),
              );
            },
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Kopfbereich: Datum + Ort
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: colorScheme.primaryContainer,
                  foregroundColor: colorScheme.onPrimaryContainer,
                  child: const Icon(Icons.event),
                ),
                title: Text(
                  _formatDate(training.date),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  (training.location != null &&
                          training.location!.trim().isNotEmpty)
                      ? training.location!
                      : 'Ort: –',
                ),
              ),

              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),

              const Text(
                'Serien',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              // Column headers
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  children: const [
                    SizedBox(
                      width: 40,
                      child: Text('#',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    Expanded(
                      child: Text('Volle',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    Expanded(
                      child: Text('Abr.',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    Expanded(
                      child: Text('Gesamt',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),

              // Series rows
              if (training.serien.isNotEmpty)
                for (int i = 0; i < training.serien.length; i++)
                  SeriesRow(
                    key: ValueKey('series-row-$i'),
                    index: i + 1,
                    serie: training.serien[i],
                    isEven: i.isEven,
                    isEditing: editingSeriesIndex == i,
                    onTap: () => _onSeriesTapped(i),
                    onEditCancel: _onEditCancel,
                    onEditConfirm: (serie) => _onEditConfirmed(serie, i),
                    onLongPress: () => _showRemoveConfirmation(i),
                  ),

              const SizedBox(height: 16),

              // SummaryBar
              if (training.serien.isNotEmpty)
                SummaryBar(
                  gesamtholz: gesamtholz,
                  schnitt: schnitt,
                ),

              // SeriesInputForm — Key ensures fresh state after each added serie
              if (canAddMore)
                SeriesInputForm(
                  key: ValueKey('series-input-${training.serien.length}'),
                  mode: SeriesInputMode.create,
                  onConfirm: _onSerieConfirmed,
                ),

              if (training.serien.isNotEmpty) ...[
                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 16),
              ],

              const Text(
                'Notizen',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                (training.notes != null && training.notes!.trim().isNotEmpty)
                    ? training.notes!
                    : '–',
                style: const TextStyle(fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
