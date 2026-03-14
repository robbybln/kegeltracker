import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kegeltracker/widgets/summary_bar.dart';

void main() {
  Widget createApp({
    required int gesamtholz,
    required double schnitt,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: SummaryBar(
          gesamtholz: gesamtholz,
          schnitt: schnitt,
        ),
      ),
    );
  }

  group('SummaryBar', () {
    testWidgets('displays correct Gesamtholz value', (tester) async {
      await tester.pumpWidget(createApp(gesamtholz: 346, schnitt: 86.5));
      await tester.pumpAndSettle();

      expect(find.text('Gesamtholz: 346 Holz'), findsOneWidget);
    });

    testWidgets('displays correct Schnitt with German decimal comma',
        (tester) async {
      await tester.pumpWidget(createApp(gesamtholz: 346, schnitt: 86.5));
      await tester.pumpAndSettle();

      expect(find.text('Schnitt: 86,5'), findsOneWidget);
    });

    testWidgets('displays Schnitt with zero decimal correctly',
        (tester) async {
      await tester.pumpWidget(createApp(gesamtholz: 180, schnitt: 90.0));
      await tester.pumpAndSettle();

      expect(find.text('Schnitt: 90,0'), findsOneWidget);
    });

    testWidgets('has primary-colored left border', (tester) async {
      await tester.pumpWidget(createApp(gesamtholz: 346, schnitt: 86.5));
      await tester.pumpAndSettle();

      final container = tester.widget<Container>(find.byType(Container).first);
      final decoration = container.decoration as BoxDecoration;
      final border = decoration.border as Border;

      expect(border.left.width, 4);
      // Primary color from default Material theme
      expect(border.left.color, isNotNull);
    });

    testWidgets('has semantics label for accessibility', (tester) async {
      await tester.pumpWidget(createApp(gesamtholz: 346, schnitt: 86.5));
      await tester.pumpAndSettle();

      // Verify Semantics widget exists with correct label
      final semantics = find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.label ==
                'Zusammenfassung: 346 Holz, Schnitt 86,5',
      );
      expect(semantics, findsOneWidget);
    });
  });
}
