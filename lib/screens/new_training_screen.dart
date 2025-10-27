import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../models/training.dart';
import '../models/serie.dart';

class NewTrainingScreen extends StatefulWidget {
  const NewTrainingScreen({super.key});

  @override
  State<NewTrainingScreen> createState() => _NewTrainingScreenState();
}

class _NewTrainingScreenState extends State<NewTrainingScreen> {
  final _formKey = GlobalKey<FormState>();

  DateTime _date = DateTime.now();
  final _locationController = TextEditingController();
  final _notesController = TextEditingController();

  // Controller je Serie
  final _s1Volle = TextEditingController();
  final _s1Abr = TextEditingController();
  final _s2Volle = TextEditingController();
  final _s2Abr = TextEditingController();
  final _s3Volle = TextEditingController();
  final _s3Abr = TextEditingController();
  final _s4Volle = TextEditingController();
  final _s4Abr = TextEditingController();

  @override
  void dispose() {
    _locationController.dispose();
    _notesController.dispose();
    _s1Volle.dispose();
    _s1Abr.dispose();
    _s2Volle.dispose();
    _s2Abr.dispose();
    _s3Volle.dispose();
    _s3Abr.dispose();
    _s4Volle.dispose();
    _s4Abr.dispose();
    super.dispose();
  }

  String _formatDate(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    final yyyy = d.year.toString();
    return '$dd.$mm.$yyyy';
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

  Serie? _serieFrom(String volleText, String abrText) {
    if (volleText.trim().isEmpty && abrText.trim().isEmpty) {
      return null; // Serie leer -> ignorieren
    }

    final volle = int.tryParse(volleText.trim());
    final abr = int.tryParse(abrText.trim());

    if (volle == null || abr == null) {
      // Validierung machen wir über validator, hier gehen wir davon aus:
      // Wenn wir hier sind, sind beide Zahlen.
      return null;
    }

    return Serie(volle: volle, abraeumen: abr);
  }

  void _save() {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    final serien = <Serie>[];

    final maybe1 = _serieFrom(_s1Volle.text, _s1Abr.text);
    final maybe2 = _serieFrom(_s2Volle.text, _s2Abr.text);
    final maybe3 = _serieFrom(_s3Volle.text, _s3Abr.text);
    final maybe4 = _serieFrom(_s4Volle.text, _s4Abr.text);

    if (maybe1 != null) serien.add(maybe1);
    if (maybe2 != null) serien.add(maybe2);
    if (maybe3 != null) serien.add(maybe3);
    if (maybe4 != null) serien.add(maybe4);

    final training = Training(
      id: const Uuid().v4(),
      date: _date,
      location: _locationController.text.trim().isEmpty
          ? null
          : _locationController.text.trim(),
      serien: serien,
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
    );

    Navigator.of(context).pop(training);
  }

  Widget _buildSerieRow(
    String label,
    TextEditingController volleCtrl,
    TextEditingController abrCtrl,
  ) {
    return Row(
      children: [
        Expanded(
          child: TextFormField(
            controller: volleCtrl,
            decoration: InputDecoration(
              labelText: '$label Volle',
              border: const OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
            validator: (value) {
              final v = value?.trim() ?? '';
              // darf leer sein, dann ignorieren wir die Serie
              if (v.isEmpty) return null;
              if (int.tryParse(v) == null) {
                return 'Zahl';
              }
              return null;
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TextFormField(
            controller: abrCtrl,
            decoration: const InputDecoration(
              labelText: 'Abräumen',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
            validator: (value) {
              final v = value?.trim() ?? '';
              if (v.isEmpty) return null;
              if (int.tryParse(v) == null) {
                return 'Zahl';
              }
              return null;
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Neues Training'),
        actions: [
          IconButton(
            onPressed: _save,
            icon: const Icon(Icons.check),
            tooltip: 'Speichern',
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Datum Zeile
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
            TextFormField(
              controller: _locationController,
              decoration: const InputDecoration(
                labelText: 'Bahn / Ort (optional)',
                hintText: 'z. B. Kegelcenter Lichtenberg',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),

            const Text(
              'Serien',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            _buildSerieRow('S1', _s1Volle, _s1Abr),
            const SizedBox(height: 12),
            _buildSerieRow('S2', _s2Volle, _s2Abr),
            const SizedBox(height: 12),
            _buildSerieRow('S3', _s3Volle, _s3Abr),
            const SizedBox(height: 12),
            _buildSerieRow('S4', _s4Volle, _s4Abr),

            const SizedBox(height: 24),

            TextFormField(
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
              label: const Text('Speichern'),
            ),
          ],
        ),
      ),
    );
  }
}
