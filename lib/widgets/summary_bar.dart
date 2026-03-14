import 'package:flutter/material.dart';

class SummaryBar extends StatelessWidget {
  final int gesamtholz;
  final double schnitt;

  const SummaryBar({
    super.key,
    required this.gesamtholz,
    required this.schnitt,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final schnittFormatted = schnitt.toStringAsFixed(1).replaceAll('.', ',');

    return Semantics(
      label: 'Zusammenfassung: $gesamtholz Holz, Schnitt $schnittFormatted',
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(color: colorScheme.primary, width: 4),
          ),
          color: colorScheme.surfaceContainerLowest,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Gesamtholz: $gesamtholz Holz',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Schnitt: $schnittFormatted',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
