import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/training.dart';
import '../providers/training_provider.dart';

class EditTrainingScreen extends ConsumerStatefulWidget {
  final String trainingId;

  const EditTrainingScreen({super.key, required this.trainingId});

  @override
  ConsumerState<EditTrainingScreen> createState() =>
      _EditTrainingScreenState();
}

class _EditTrainingScreenState extends ConsumerState<EditTrainingScreen> {
  late TextEditingController _locationController;
  late TextEditingController _notesController;
  late DateTime _selectedDate;
  Training? _currentTraining;

  @override
  void initState() {
    super.initState();
    // Initialize with empty values - will be updated in build
    _locationController = TextEditingController();
    _notesController = TextEditingController();
    _selectedDate = DateTime.now();
  }

  void _initializeControllers(Training training) {
    if (_currentTraining?.id == training.id) return; // Already initialized

    _currentTraining = training;
    _selectedDate = training.date;
    _locationController.text = training.location ?? '';
    _notesController.text = training.notes ?? '';
  }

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

  Future<void> _selectDate(BuildContext context) async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      locale: const Locale('de', 'DE'),
    );

    if (selectedDate != null) {
      setState(() {
        _selectedDate = selectedDate;
      });
    }
  }

  void _saveTraining() {
    if (_currentTraining == null) return;

    final updatedTraining = Training(
      id: widget.trainingId,
      date: _selectedDate,
      location: _locationController.text.trim().isEmpty
          ? null
          : _locationController.text.trim(),
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      serien: _currentTraining!.serien, // IMPORTANT: preserve existing series
      type: _currentTraining!.type, // IMPORTANT: preserve type field
    );

    ref.read(trainingProvider.notifier).updateTraining(updatedTraining);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(trainingProvider);
    final training = state.trainings
        .where((t) => t.id == widget.trainingId)
        .firstOrNull;

    if (training == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Training bearbeiten')),
        body: const Center(child: Text('Training nicht gefunden.')),
      );
    }

    // Initialize controllers with training data
    _initializeControllers(training);

    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Training bearbeiten'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Datum field (tap to open DatePicker)
                const Text(
                  'Datum',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () => _selectDate(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: colorScheme.outline),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.calendar_today,
                            color: colorScheme.onSurface),
                        const SizedBox(width: 16),
                        Text(
                          _formatDate(_selectedDate),
                          style: const TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Ort field
                const Text(
                  'Ort',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _locationController,
                  keyboardType: TextInputType.text,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'Kegelhalle (optional)',
                  ),
                ),

                const SizedBox(height: 24),

                // Notizen field
                const Text(
                  'Notizen',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _notesController,
                  keyboardType: TextInputType.multiline,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'Notizen (optional)',
                  ),
                ),

                const Spacer(),

                // Speichern button (full-width, thumb-zone)
                FilledButton(
                  onPressed: _saveTraining,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text('Speichern', style: TextStyle(fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
