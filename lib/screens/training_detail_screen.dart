import 'package:flutter/material.dart';
import '../models/training.dart';
import '../models/serie.dart';

class TrainingDetailScreen extends StatelessWidget {
  final Training training;

  const TrainingDetailScreen({super.key, required this.training});

  String _formatDate(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    final yyyy = d.year.toString();
    return '$dd.$mm.$yyyy';
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final schnittText = training.average != null
        ? '${training.average!.toStringAsFixed(1)} Holz'
        : '-';

    return Scaffold(
      appBar: AppBar(title: const Text('Training')),
      body: ListView(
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
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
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

          if (training.serien.isNotEmpty)
            Column(
              children: [
                for (int i = 0; i < training.serien.length; i++)
                  _SerieRow(index: i + 1, serie: training.serien[i]),
              ],
            )
          else
            const Text('Keine Serien erfasst.'),

          const SizedBox(height: 16),

          Text('Schnitt: $schnittText', style: const TextStyle(fontSize: 16)),

          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 16),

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
    );
  }
}

class _SerieRow extends StatelessWidget {
  final int index;
  final Serie serie;

  const _SerieRow({required this.index, required this.serie});

  @override
  Widget build(BuildContext context) {
    final total = serie.gesamt;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Text('S$index:', style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(width: 8),
          Text('Volle ${serie.volle}'),
          const SizedBox(width: 8),
          Text('Abr. ${serie.abraeumen}'),
          const SizedBox(width: 8),
          Text('Gesamt $total'),
        ],
      ),
    );
  }
}
