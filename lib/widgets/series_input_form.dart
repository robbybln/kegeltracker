import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/serie.dart';

enum SeriesInputMode { create, edit }

class SeriesInputForm extends StatefulWidget {
  final SeriesInputMode mode;
  final Serie? existingSerie;
  final void Function(Serie) onConfirm;
  final VoidCallback? onCancel;

  const SeriesInputForm({
    super.key,
    required this.mode,
    this.existingSerie,
    required this.onConfirm,
    this.onCancel,
  });

  @override
  State<SeriesInputForm> createState() => _SeriesInputFormState();
}

enum _AutoCalcTarget { none, abraeumen, gesamt }

class _SeriesInputFormState extends State<SeriesInputForm> {
  final _volleController = TextEditingController();
  final _gesamtController = TextEditingController();
  final _abraeumenController = TextEditingController();
  final _volleFocusNode = FocusNode();

  _AutoCalcTarget _lastAutoCalcTarget = _AutoCalcTarget.none;
  bool _isUpdating = false;
  bool _showAutoCalc = false;

  String? _volleError;
  String? _gesamtError;
  String? _abraeumenError;

  @override
  void initState() {
    super.initState();

    if (widget.mode == SeriesInputMode.edit && widget.existingSerie != null) {
      final serie = widget.existingSerie!;
      _volleController.text = serie.volle.toString();
      _gesamtController.text = serie.gesamt.toString();
      _abraeumenController.text = serie.abraeumen.toString();
      _lastAutoCalcTarget = _AutoCalcTarget.abraeumen;
      _showAutoCalc = true;
    }

    _volleController.addListener(_onFieldChanged);
    _gesamtController.addListener(_onFieldChanged);
    _abraeumenController.addListener(_onFieldChanged);
  }

  @override
  void dispose() {
    _volleController.removeListener(_onFieldChanged);
    _gesamtController.removeListener(_onFieldChanged);
    _abraeumenController.removeListener(_onFieldChanged);
    _volleController.dispose();
    _gesamtController.dispose();
    _abraeumenController.dispose();
    _volleFocusNode.dispose();
    super.dispose();
  }

  void _onFieldChanged() {
    if (_isUpdating) return;
    _isUpdating = true;

    final volle = int.tryParse(_volleController.text);
    final gesamt = int.tryParse(_gesamtController.text);
    final abraeumen = int.tryParse(_abraeumenController.text);

    // Determine which field to auto-calculate
    if (volle != null && gesamt != null && _lastAutoCalcTarget != _AutoCalcTarget.gesamt) {
      // Path A: Volle + Gesamt → Abräumen
      final calcAbraeumen = gesamt - volle;
      _abraeumenController.removeListener(_onFieldChanged);
      _abraeumenController.text = calcAbraeumen.toString();
      _abraeumenController.addListener(_onFieldChanged);
      _lastAutoCalcTarget = _AutoCalcTarget.abraeumen;
      _showAutoCalc = true;
    } else if (volle != null && abraeumen != null && _lastAutoCalcTarget == _AutoCalcTarget.gesamt) {
      // Path B: Volle + Abräumen → Gesamt (only when user actively chose this direction)
      final calcGesamt = volle + abraeumen;
      _gesamtController.removeListener(_onFieldChanged);
      _gesamtController.text = calcGesamt.toString();
      _gesamtController.addListener(_onFieldChanged);
      _showAutoCalc = true;
    } else if (volle != null && abraeumen != null && gesamt == null &&
               _lastAutoCalcTarget != _AutoCalcTarget.abraeumen) {
      // User typed Volle + Abräumen without Gesamt → auto-calc Gesamt
      // (but NOT when abraeumen was auto-calculated — that's a stale value)
      final calcGesamt = volle + abraeumen;
      _gesamtController.removeListener(_onFieldChanged);
      _gesamtController.text = calcGesamt.toString();
      _gesamtController.addListener(_onFieldChanged);
      _lastAutoCalcTarget = _AutoCalcTarget.gesamt;
      _showAutoCalc = true;
    } else {
      // Clear auto-calculated field when its source is emptied
      if (_lastAutoCalcTarget == _AutoCalcTarget.abraeumen && (volle == null || gesamt == null)) {
        _abraeumenController.removeListener(_onFieldChanged);
        _abraeumenController.clear();
        _abraeumenController.addListener(_onFieldChanged);
        _showAutoCalc = false;
      } else if (_lastAutoCalcTarget == _AutoCalcTarget.gesamt && (volle == null || abraeumen == null)) {
        _gesamtController.removeListener(_onFieldChanged);
        _gesamtController.clear();
        _gesamtController.addListener(_onFieldChanged);
        _showAutoCalc = false;
      }

      if (_volleController.text.isEmpty && _gesamtController.text.isEmpty && _abraeumenController.text.isEmpty) {
        _lastAutoCalcTarget = _AutoCalcTarget.none;
        _showAutoCalc = false;
      }
    }

    // Run validation
    _validateAll();

    _isUpdating = false;
    setState(() {});
  }

  void _validateAll() {
    _volleError = null;
    _gesamtError = null;
    _abraeumenError = null;

    final volle = int.tryParse(_volleController.text);
    final gesamt = int.tryParse(_gesamtController.text);
    final abraeumen = int.tryParse(_abraeumenController.text);

    if (volle != null && (volle < 0 || volle > maxVolle)) {
      _volleError = 'Volle: 0-$maxVolle';
    }

    if (gesamt != null && (gesamt < 0 || gesamt > maxGesamt)) {
      _gesamtError = 'Gesamt: 0-$maxGesamt';
    }

    if (abraeumen != null && (abraeumen < 0 || abraeumen > maxAbraeumen)) {
      _abraeumenError = 'Abräumen: 0-$maxAbraeumen';
    }

    // Consistency check: Volle > Gesamt
    if (volle != null && gesamt != null && volle > gesamt) {
      _abraeumenError = 'Volle kann nicht grösser als Gesamt sein';
    }
  }

  bool get _isValid {
    final volle = int.tryParse(_volleController.text);
    final gesamt = int.tryParse(_gesamtController.text);
    final abraeumen = int.tryParse(_abraeumenController.text);

    if (volle == null || gesamt == null || abraeumen == null) return false;
    if (_volleError != null || _gesamtError != null || _abraeumenError != null) return false;

    // Final consistency check
    return gesamt == volle + abraeumen;
  }

  void _onConfirm() {
    final volle = int.tryParse(_volleController.text)!;
    final gesamt = int.tryParse(_gesamtController.text)!;
    final abraeumen = int.tryParse(_abraeumenController.text)!;

    final serie = Serie(
      volle: volle,
      abraeumen: abraeumen,
      gesamt: gesamt,
    );

    widget.onConfirm(serie);

    if (widget.mode == SeriesInputMode.create) {
      _volleController.removeListener(_onFieldChanged);
      _gesamtController.removeListener(_onFieldChanged);
      _abraeumenController.removeListener(_onFieldChanged);

      _volleController.clear();
      _gesamtController.clear();
      _abraeumenController.clear();

      _lastAutoCalcTarget = _AutoCalcTarget.none;
      _showAutoCalc = false;
      _volleError = null;
      _gesamtError = null;
      _abraeumenError = null;

      _volleController.addListener(_onFieldChanged);
      _gesamtController.addListener(_onFieldChanged);
      _abraeumenController.addListener(_onFieldChanged);

      _volleFocusNode.requestFocus();
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final useReducedMotion = MediaQuery.of(context).disableAnimations;

    final autoCalcDuration = useReducedMotion
        ? Duration.zero
        : const Duration(milliseconds: 150);

    final isAutoCalcAbraeumen = _lastAutoCalcTarget == _AutoCalcTarget.abraeumen;
    final isAutoCalcGesamt = _lastAutoCalcTarget == _AutoCalcTarget.gesamt;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Volle field
          TextField(
            controller: _volleController,
            focusNode: _volleFocusNode,
            autofocus: widget.mode == SeriesInputMode.create,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              labelText: 'Volle',
              border: const OutlineInputBorder(),
              errorText: _volleError,
            ),
          ),
          const SizedBox(height: 12),

          // Gesamt field
          AnimatedScale(
            scale: isAutoCalcGesamt && _showAutoCalc ? 1.0 : (isAutoCalcGesamt ? 0.8 : 1.0),
            duration: isAutoCalcGesamt ? autoCalcDuration : Duration.zero,
            child: AnimatedOpacity(
              opacity: isAutoCalcGesamt && !_showAutoCalc ? 0.0 : 1.0,
              duration: isAutoCalcGesamt ? autoCalcDuration : Duration.zero,
              child: TextField(
                controller: _gesamtController,
                readOnly: isAutoCalcGesamt,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: 'Gesamt',
                  border: const OutlineInputBorder(),
                  errorText: _gesamtError,
                  filled: isAutoCalcGesamt,
                  fillColor: isAutoCalcGesamt ? colorScheme.secondaryContainer : null,
                  hintText: isAutoCalcGesamt && _gesamtController.text.isEmpty ? '--' : null,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Abräumen field (auto-calculated by default)
          AnimatedScale(
            scale: isAutoCalcAbraeumen && _showAutoCalc ? 1.0 : (isAutoCalcAbraeumen ? 0.8 : 1.0),
            duration: isAutoCalcAbraeumen ? autoCalcDuration : Duration.zero,
            child: AnimatedOpacity(
              opacity: isAutoCalcAbraeumen && !_showAutoCalc ? 0.0 : 1.0,
              duration: isAutoCalcAbraeumen ? autoCalcDuration : Duration.zero,
              child: TextField(
                controller: _abraeumenController,
                readOnly: isAutoCalcAbraeumen,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: 'Abräumen',
                  border: const OutlineInputBorder(),
                  errorText: _abraeumenError,
                  filled: isAutoCalcAbraeumen,
                  fillColor: isAutoCalcAbraeumen ? colorScheme.secondaryContainer : null,
                  hintText: isAutoCalcAbraeumen && _abraeumenController.text.isEmpty ? '--' : null,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Buttons
          FilledButton(
            onPressed: _isValid ? _onConfirm : null,
            child: const Text('Bestätigen'),
          ),
          if (widget.mode == SeriesInputMode.edit && widget.onCancel != null) ...[
            const SizedBox(height: 8),
            TextButton(
              onPressed: widget.onCancel,
              child: const Text('Abbrechen'),
            ),
          ],
        ],
      ),
    );
  }
}
