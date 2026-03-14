import 'package:flutter/material.dart';

import '../models/serie.dart';
import 'series_input_form.dart';

class SeriesRow extends StatefulWidget {
  final int index;
  final Serie serie;
  final bool isEven;
  final bool isEditing;
  final VoidCallback? onTap;
  final VoidCallback? onEditCancel;
  final void Function(Serie)? onEditConfirm;
  final VoidCallback? onLongPress;

  const SeriesRow({
    super.key,
    required this.index,
    required this.serie,
    required this.isEven,
    this.isEditing = false,
    this.onTap,
    this.onEditCancel,
    this.onEditConfirm,
    this.onLongPress,
  });

  @override
  State<SeriesRow> createState() => _SeriesRowState();
}

class _SeriesRowState extends State<SeriesRow> {
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final useReducedMotion = MediaQuery.of(context).disableAnimations;

    final tabularStyle = TextStyle(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final boldTabularStyle = TextStyle(
      fontWeight: FontWeight.bold,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    final compactView = Semantics(
      label: 'Serie ${widget.index}: ${widget.serie.volle} Volle, ${widget.serie.abraeumen} Abräumen, ${widget.serie.gesamt} Gesamt. Tippen zum Bearbeiten',
      button: widget.onTap != null,
      child: InkWell(
        onTap: widget.onTap,
        onLongPress: widget.onLongPress,
        child: Container(
          color: widget.isEven
              ? colorScheme.surface
              : colorScheme.surfaceContainerLowest,
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
          child: Row(
            children: [
              SizedBox(
                width: 40,
                child: Text('S${widget.index}:', style: boldTabularStyle),
              ),
              Expanded(child: Text('${widget.serie.volle}', style: tabularStyle)),
              Expanded(child: Text('${widget.serie.abraeumen}', style: tabularStyle)),
              Expanded(child: Text('${widget.serie.gesamt}', style: tabularStyle)),
            ],
          ),
        ),
      ),
    );

    final editingView = Container(
      color: colorScheme.primaryContainer.withValues(alpha: 0.3),
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Serie ${widget.index} bearbeiten',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          SeriesInputForm(
            mode: SeriesInputMode.edit,
            existingSerie: widget.serie,
            onConfirm: widget.onEditConfirm ?? (_) {},
            onCancel: widget.onEditCancel,
          ),
        ],
      ),
    );

    return AnimatedCrossFade(
      firstChild: compactView,
      secondChild: editingView,
      crossFadeState: widget.isEditing
          ? CrossFadeState.showSecond
          : CrossFadeState.showFirst,
      duration: useReducedMotion
          ? Duration.zero
          : const Duration(milliseconds: 200),
    );
  }
}
