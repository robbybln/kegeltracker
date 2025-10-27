import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../models/training.dart';
import '../models/serie.dart';
import 'new_training_screen.dart';
import 'training_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Training> _trainings = [
    Training(
      id: const Uuid().v4(),
      date: DateTime.now().subtract(const Duration(days: 1)),
      location: 'Heimbahn Kegelcenter XYZ',
      serien: const [
        Serie(volle: 92, abraeumen: 36), // 128
        Serie(volle: 94, abraeumen: 37), // 131
        Serie(volle: 90, abraeumen: 36), // 126
      ],
      notes: 'Stand enger probiert, linker Arm ruhiger.',
    ),
    Training(
      id: const Uuid().v4(),
      date: DateTime.now().subtract(const Duration(days: 3)),
      location: 'Auswärts Halle ABC',
      serien: const [
        Serie(volle: 360, abraeumen: 162), // z.B. Gesamt 522 (Gesamtdurchlauf)
      ],
      notes: 'Volle ok, Abräumen unsauber.',
    ),
  ];

  String _formatDate(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    final yyyy = d.year.toString();
    return '$dd.$mm.$yyyy';
  }

  Future<void> _openNewTraining() async {
    final result = await Navigator.of(context).push<Training>(
      MaterialPageRoute(builder: (ctx) => const NewTrainingScreen()),
    );

    if (result != null) {
      setState(() {
        _trainings.insert(0, result);
      });
    }
  }

  void _openDetail(Training t) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (ctx) => TrainingDetailScreen(training: t)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Meine Trainings')),
      body: _trainings.isEmpty
          ? const Center(child: Text('Noch keine Trainings vorhanden.'))
          : ListView.separated(
              itemCount: _trainings.length,
              separatorBuilder: (_, __) =>
                  Divider(height: 1, color: colorScheme.outlineVariant),
              itemBuilder: (ctx, index) {
                final tr = _trainings[index];

                // Gesamtwerte pro Serie, z.B. "128 / 131 / 126"
                final serienTotals = tr.serien
                    .map((s) => s.gesamt.toString())
                    .join(' / ');

                final schnitt = tr.average != null
                    ? tr.average!.toStringAsFixed(1)
                    : '-';

                return ListTile(
                  title: Text(
                    _formatDate(tr.date),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    [
                      if (tr.location != null && tr.location!.trim().isNotEmpty)
                        tr.location!,
                      'Serien: $serienTotals',
                      'Schnitt: $schnitt Holz',
                    ].join(' · '),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _openDetail(tr),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openNewTraining,
        icon: const Icon(Icons.add),
        label: const Text('Neues Training'),
      ),
    );
  }
}
