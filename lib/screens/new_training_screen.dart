import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../models/training.dart';
import '../providers/training_provider.dart';
import 'training_detail_screen.dart';

class NewTrainingScreen extends ConsumerStatefulWidget {
  const NewTrainingScreen({super.key});

  @override
  ConsumerState<NewTrainingScreen> createState() => _NewTrainingScreenState();
}

class _NewTrainingScreenState extends ConsumerState<NewTrainingScreen> {
  DateTime _date = DateTime.now();
  final _locationController = TextEditingController();
  final _notesController = TextEditingController();

  @override
  void dispose() {
    _locationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    return '$dd.$mm.${d.year}';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        _date = picked;
      });
    }
  }

  Future<void> _save() async {
    final location = _locationController.text.trim();
    final notes = _notesController.text.trim();

    final training = Training(
      id: const Uuid().v4(),
      date: _date,
      location: location.isEmpty ? null : location,
      serien: const [],
      notes: notes.isEmpty ? null : notes,
    );

    await ref.read(trainingProvider.notifier).addTraining(training);

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => TrainingDetailScreen(trainingId: training.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Neues Training')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Datum
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Datum: ${_formatDate(_date)}',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_today),
                    label: const Text('ändern'),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Ort
              TextField(
                controller: _locationController,
                decoration: const InputDecoration(
                  labelText: 'Bahn / Ort (optional)',
                  hintText: 'z. B. Kegelcenter Lichtenberg',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              // Notizen
              TextField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Notizen (optional)',
                  hintText: 'Technik, Stand, Armzug, Gefühl...',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                maxLines: 4,
              ),

              const SizedBox(height: 32),

              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.check),
                label: const Text('Training erstellen'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
