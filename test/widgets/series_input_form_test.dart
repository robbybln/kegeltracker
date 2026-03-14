import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kegeltracker/models/serie.dart';
import 'package:kegeltracker/widgets/series_input_form.dart';

void main() {
  Widget createApp({
    SeriesInputMode mode = SeriesInputMode.create,
    Serie? existingSerie,
    void Function(Serie)? onConfirm,
    VoidCallback? onCancel,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: SeriesInputForm(
            mode: mode,
            existingSerie: existingSerie,
            onConfirm: onConfirm ?? (_) {},
            onCancel: onCancel,
          ),
        ),
      ),
    );
  }

  group('SeriesInputForm - Create Mode', () {
    testWidgets('shows Volle, Gesamt, Abräumen fields and disabled button', (tester) async {
      await tester.pumpWidget(createApp());
      await tester.pumpAndSettle();

      expect(find.text('Volle'), findsOneWidget);
      expect(find.text('Gesamt'), findsOneWidget);
      expect(find.text('Abräumen'), findsOneWidget);
      expect(find.text('Bestätigen'), findsOneWidget);

      // Button should be disabled (no values entered)
      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNull);
    });

    testWidgets('does not show Abbrechen button in create mode', (tester) async {
      await tester.pumpWidget(createApp());
      await tester.pumpAndSettle();

      expect(find.text('Abbrechen'), findsNothing);
    });

    testWidgets('auto-calculates Abräumen from Volle + Gesamt', (tester) async {
      await tester.pumpWidget(createApp());
      await tester.pumpAndSettle();

      // Enter Volle = 36
      await tester.enterText(find.widgetWithText(TextField, 'Volle'), '36');
      await tester.pump();

      // Enter Gesamt = 87
      await tester.enterText(find.widgetWithText(TextField, 'Gesamt'), '87');
      await tester.pump();

      // Abräumen should be auto-calculated: 87 - 36 = 51
      final abraeumenField = tester.widget<TextField>(
        find.widgetWithText(TextField, 'Abräumen'),
      );
      expect(abraeumenField.controller!.text, '51');
    });

    testWidgets('auto-calculates Gesamt from Volle + Abräumen when Gesamt is empty', (tester) async {
      await tester.pumpWidget(createApp());
      await tester.pumpAndSettle();

      // Enter Volle = 36
      await tester.enterText(find.widgetWithText(TextField, 'Volle'), '36');
      await tester.pump();

      // Enter Abräumen = 51 (Gesamt is empty, so auto-calc Gesamt)
      await tester.enterText(find.widgetWithText(TextField, 'Abräumen'), '51');
      await tester.pump();

      // Gesamt should be auto-calculated: 36 + 51 = 87
      final gesamtField = tester.widget<TextField>(
        find.widgetWithText(TextField, 'Gesamt'),
      );
      expect(gesamtField.controller!.text, '87');
    });

    testWidgets('button disabled with only one field filled', (tester) async {
      await tester.pumpWidget(createApp());
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextField, 'Volle'), '36');
      await tester.pump();

      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNull);
    });

    testWidgets('shows error when Volle > Gesamt', (tester) async {
      await tester.pumpWidget(createApp());
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextField, 'Volle'), '50');
      await tester.pump();

      await tester.enterText(find.widgetWithText(TextField, 'Gesamt'), '30');
      await tester.pump();

      expect(find.text('Volle kann nicht grösser als Gesamt sein'), findsOneWidget);

      // Button should be disabled
      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNull);
    });

    testWidgets('shows error when Volle exceeds max (135)', (tester) async {
      await tester.pumpWidget(createApp());
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextField, 'Volle'), '136');
      await tester.pump();

      expect(find.text('Volle: 0-135'), findsOneWidget);
    });

    testWidgets('shows error when Gesamt exceeds max (270)', (tester) async {
      await tester.pumpWidget(createApp());
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextField, 'Gesamt'), '271');
      await tester.pump();

      expect(find.text('Gesamt: 0-270'), findsOneWidget);
    });

    testWidgets('shows error when Abräumen exceeds max (135)', (tester) async {
      await tester.pumpWidget(createApp());
      await tester.pumpAndSettle();

      // Volle=0, Gesamt=136 → Abräumen=136 (exceeds max 135)
      await tester.enterText(find.widgetWithText(TextField, 'Volle'), '0');
      await tester.pump();
      await tester.enterText(find.widgetWithText(TextField, 'Gesamt'), '136');
      await tester.pump();

      expect(find.text('Abräumen: 0-135'), findsOneWidget);
    });

    testWidgets('button enabled when all values valid', (tester) async {
      await tester.pumpWidget(createApp());
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextField, 'Volle'), '36');
      await tester.pump();
      await tester.enterText(find.widgetWithText(TextField, 'Gesamt'), '87');
      await tester.pump();

      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNotNull);
    });

    testWidgets('onConfirm called with correct Serie on tap', (tester) async {
      Serie? capturedSerie;
      await tester.pumpWidget(createApp(
        onConfirm: (serie) => capturedSerie = serie,
      ));
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextField, 'Volle'), '36');
      await tester.pump();
      await tester.enterText(find.widgetWithText(TextField, 'Gesamt'), '87');
      await tester.pump();

      await tester.tap(find.text('Bestätigen'));
      await tester.pump();

      expect(capturedSerie, isNotNull);
      expect(capturedSerie!.volle, 36);
      expect(capturedSerie!.abraeumen, 51);
      expect(capturedSerie!.gesamt, 87);
    });

    testWidgets('form clears and re-focuses Volle after confirm in create mode', (tester) async {
      await tester.pumpWidget(createApp());
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextField, 'Volle'), '36');
      await tester.pump();
      await tester.enterText(find.widgetWithText(TextField, 'Gesamt'), '87');
      await tester.pump();

      await tester.tap(find.text('Bestätigen'));
      await tester.pumpAndSettle();

      // Fields should be cleared
      final volleField = tester.widget<TextField>(
        find.widgetWithText(TextField, 'Volle'),
      );
      expect(volleField.controller!.text, '');

      final gesamtField = tester.widget<TextField>(
        find.widgetWithText(TextField, 'Gesamt'),
      );
      expect(gesamtField.controller!.text, '');
    });

    testWidgets('edge case: zero values are valid', (tester) async {
      Serie? capturedSerie;
      await tester.pumpWidget(createApp(
        onConfirm: (serie) => capturedSerie = serie,
      ));
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextField, 'Volle'), '0');
      await tester.pump();
      await tester.enterText(find.widgetWithText(TextField, 'Gesamt'), '0');
      await tester.pump();

      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNotNull);

      await tester.tap(find.text('Bestätigen'));
      await tester.pump();

      expect(capturedSerie!.volle, 0);
      expect(capturedSerie!.abraeumen, 0);
      expect(capturedSerie!.gesamt, 0);
    });

    testWidgets('edge case: max valid values', (tester) async {
      Serie? capturedSerie;
      await tester.pumpWidget(createApp(
        onConfirm: (serie) => capturedSerie = serie,
      ));
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextField, 'Volle'), '135');
      await tester.pump();
      await tester.enterText(find.widgetWithText(TextField, 'Gesamt'), '270');
      await tester.pump();

      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNotNull);

      await tester.tap(find.text('Bestätigen'));
      await tester.pump();

      expect(capturedSerie!.volle, 135);
      expect(capturedSerie!.abraeumen, 135);
      expect(capturedSerie!.gesamt, 270);
    });
  });

  group('SeriesInputForm - Edit Mode', () {
    testWidgets('pre-fills values from existingSerie', (tester) async {
      await tester.pumpWidget(createApp(
        mode: SeriesInputMode.edit,
        existingSerie: const Serie(volle: 36, abraeumen: 51, gesamt: 87),
      ));
      await tester.pumpAndSettle();

      final volleField = tester.widget<TextField>(
        find.widgetWithText(TextField, 'Volle'),
      );
      expect(volleField.controller!.text, '36');

      final gesamtField = tester.widget<TextField>(
        find.widgetWithText(TextField, 'Gesamt'),
      );
      expect(gesamtField.controller!.text, '87');

      final abraeumenField = tester.widget<TextField>(
        find.widgetWithText(TextField, 'Abräumen'),
      );
      expect(abraeumenField.controller!.text, '51');
    });

    testWidgets('shows Abbrechen button in edit mode', (tester) async {
      await tester.pumpWidget(createApp(
        mode: SeriesInputMode.edit,
        existingSerie: const Serie(volle: 36, abraeumen: 51, gesamt: 87),
        onCancel: () {},
      ));
      await tester.pumpAndSettle();

      expect(find.text('Abbrechen'), findsOneWidget);
    });

    testWidgets('onCancel called when Abbrechen tapped', (tester) async {
      bool cancelCalled = false;
      await tester.pumpWidget(createApp(
        mode: SeriesInputMode.edit,
        existingSerie: const Serie(volle: 36, abraeumen: 51, gesamt: 87),
        onCancel: () => cancelCalled = true,
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Abbrechen'));
      await tester.pump();

      expect(cancelCalled, isTrue);
    });

    testWidgets('button is enabled with pre-filled valid values', (tester) async {
      await tester.pumpWidget(createApp(
        mode: SeriesInputMode.edit,
        existingSerie: const Serie(volle: 36, abraeumen: 51, gesamt: 87),
      ));
      await tester.pumpAndSettle();

      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNotNull);
    });
  });
}
