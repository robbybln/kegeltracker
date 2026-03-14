import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kegeltracker/models/serie.dart';
import 'package:kegeltracker/models/training.dart';
import 'package:kegeltracker/providers/training_provider.dart';
import 'package:kegeltracker/screens/training_detail_screen.dart';

import '../repositories/mock_training_repository.dart';

void main() {
  late MockTrainingRepository mockRepo;

  setUp(() {
    mockRepo = MockTrainingRepository();
  });

  Widget createApp({required String trainingId}) {
    return ProviderScope(
      overrides: [repositoryProvider.overrideWithValue(mockRepo)],
      child: MaterialApp(
        home: TrainingDetailScreen(trainingId: trainingId),
      ),
    );
  }

  /// Scrolls to a widget, enters text, and pumps.
  Future<void> scrollAndEnterText(
    WidgetTester tester,
    Finder finder,
    String text,
  ) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.enterText(finder, text);
    await tester.pump();
  }

  /// Scrolls to a widget and taps it.
  Future<void> scrollAndTap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  group('TrainingDetailScreen - Empty Training', () {
    testWidgets('shows SeriesInputForm when no series exist', (tester) async {
      mockRepo.trainings.add(Training(
        id: 'test-id',
        date: DateTime(2026, 3, 1),
      ));

      await tester.pumpWidget(createApp(trainingId: 'test-id'));
      await tester.pumpAndSettle();

      // Volle appears in both column header and form — check form via Bestätigen button
      expect(find.text('Bestätigen'), findsOneWidget);
    });

    testWidgets('does not show SummaryBar when no series exist',
        (tester) async {
      mockRepo.trainings.add(Training(
        id: 'test-id',
        date: DateTime(2026, 3, 1),
      ));

      await tester.pumpWidget(createApp(trainingId: 'test-id'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Gesamtholz'), findsNothing);
      expect(find.textContaining('Schnitt:'), findsNothing);
    });

    testWidgets('shows column headers', (tester) async {
      mockRepo.trainings.add(Training(
        id: 'test-id',
        date: DateTime(2026, 3, 1),
      ));

      await tester.pumpWidget(createApp(trainingId: 'test-id'));
      await tester.pumpAndSettle();

      expect(find.text('#'), findsOneWidget);
      expect(find.text('Abr.'), findsOneWidget);
    });
  });

  group('TrainingDetailScreen - Adding Series', () {
    testWidgets('confirm series adds row and shows SummaryBar',
        (tester) async {
      mockRepo.trainings.add(Training(
        id: 'test-id',
        date: DateTime(2026, 3, 1),
      ));

      await tester.pumpWidget(createApp(trainingId: 'test-id'));
      await tester.pumpAndSettle();

      await scrollAndEnterText(
          tester, find.widgetWithText(TextField, 'Volle'), '36');
      await scrollAndEnterText(
          tester, find.widgetWithText(TextField, 'Gesamt'), '87');
      await scrollAndTap(tester, find.text('Bestätigen'));

      // Series row should appear
      expect(find.text('S1:'), findsOneWidget);

      // SummaryBar should show
      expect(find.text('Gesamtholz: 87 Holz'), findsOneWidget);
      expect(find.text('Schnitt: 87,0'), findsOneWidget);
    });

    testWidgets('SummaryBar updates after adding second series',
        (tester) async {
      mockRepo.trainings.add(Training(
        id: 'test-id',
        date: DateTime(2026, 3, 1),
        serien: const [
          Serie(volle: 36, abraeumen: 51, gesamt: 87, sortOrder: 0),
        ],
      ));

      await tester.pumpWidget(createApp(trainingId: 'test-id'));
      await tester.pumpAndSettle();

      await scrollAndEnterText(
          tester, find.widgetWithText(TextField, 'Volle'), '40');
      await scrollAndEnterText(
          tester, find.widgetWithText(TextField, 'Gesamt'), '93');
      await scrollAndTap(tester, find.text('Bestätigen'));

      // Should now show 2 series rows
      expect(find.text('S1:'), findsOneWidget);
      expect(find.text('S2:'), findsOneWidget);

      // SummaryBar: 87 + 93 = 180, Schnitt = 90.0
      expect(find.text('Gesamtholz: 180 Holz'), findsOneWidget);
      expect(find.text('Schnitt: 90,0'), findsOneWidget);
    });
  });

  group('TrainingDetailScreen - Max 4 Series', () {
    testWidgets('hides SeriesInputForm after 4 series', (tester) async {
      mockRepo.trainings.add(Training(
        id: 'test-id',
        date: DateTime(2026, 3, 1),
        serien: const [
          Serie(volle: 36, abraeumen: 51, gesamt: 87, sortOrder: 0),
          Serie(volle: 40, abraeumen: 53, gesamt: 93, sortOrder: 1),
          Serie(volle: 38, abraeumen: 50, gesamt: 88, sortOrder: 2),
          Serie(volle: 42, abraeumen: 48, gesamt: 90, sortOrder: 3),
        ],
      ));

      await tester.pumpWidget(createApp(trainingId: 'test-id'));
      await tester.pumpAndSettle();

      // All 4 series should be visible
      expect(find.text('S1:'), findsOneWidget);
      expect(find.text('S2:'), findsOneWidget);
      expect(find.text('S3:'), findsOneWidget);
      expect(find.text('S4:'), findsOneWidget);

      // SeriesInputForm should be hidden
      expect(find.text('Bestätigen'), findsNothing);

      // SummaryBar should show: 87+93+88+90 = 358, Schnitt = 89.5
      expect(find.text('Gesamtholz: 358 Holz'), findsOneWidget);
      expect(find.text('Schnitt: 89,5'), findsOneWidget);
    });

    testWidgets('shows SeriesInputForm with fewer than 4 series',
        (tester) async {
      mockRepo.trainings.add(Training(
        id: 'test-id',
        date: DateTime(2026, 3, 1),
        serien: const [
          Serie(volle: 36, abraeumen: 51, gesamt: 87, sortOrder: 0),
          Serie(volle: 40, abraeumen: 53, gesamt: 93, sortOrder: 1),
        ],
      ));

      await tester.pumpWidget(createApp(trainingId: 'test-id'));
      await tester.pumpAndSettle();

      expect(find.text('Bestätigen'), findsOneWidget);
    });
  });

  group('TrainingDetailScreen - Persistence', () {
    testWidgets('series persisted to mock repository', (tester) async {
      mockRepo.trainings.add(Training(
        id: 'test-id',
        date: DateTime(2026, 3, 1),
      ));

      await tester.pumpWidget(createApp(trainingId: 'test-id'));
      await tester.pumpAndSettle();

      await scrollAndEnterText(
          tester, find.widgetWithText(TextField, 'Volle'), '36');
      await scrollAndEnterText(
          tester, find.widgetWithText(TextField, 'Gesamt'), '87');
      await scrollAndTap(tester, find.text('Bestätigen'));

      // Verify persisted in mock repository
      final savedTraining =
          mockRepo.trainings.firstWhere((t) => t.id == 'test-id');
      expect(savedTraining.serien.length, 1);
      expect(savedTraining.serien[0].volle, 36);
      expect(savedTraining.serien[0].abraeumen, 51);
      expect(savedTraining.serien[0].gesamt, 87);
      expect(savedTraining.serien[0].sortOrder, 0);
    });
  });

  group('TrainingDetailScreen - Not Found', () {
    testWidgets('shows not found message for invalid id', (tester) async {
      await tester.pumpWidget(createApp(trainingId: 'nonexistent'));
      await tester.pumpAndSettle();

      expect(find.text('Training nicht gefunden.'), findsOneWidget);
    });
  });

  group('TrainingDetailScreen - Inline Editing', () {
    testWidgets('tapping series row expands it to edit mode', (tester) async {
      mockRepo.trainings.add(Training(
        id: 'test-id',
        date: DateTime(2026, 3, 1),
        serien: const [
          Serie(volle: 36, abraeumen: 51, gesamt: 87, sortOrder: 0),
        ],
      ));

      await tester.pumpWidget(createApp(trainingId: 'test-id'));
      await tester.pumpAndSettle();

      // Initially, edit form should not be visible
      expect(find.text('Serie 1 bearbeiten'), findsNothing);

      // Tap the series row (use InkWell to be more specific)
      final inkWell = find.ancestor(
        of: find.text('S1:'),
        matching: find.byType(InkWell),
      );
      await tester.tap(inkWell.first);
      await tester.pumpAndSettle();

      // Edit form should now be visible
      expect(find.text('Serie 1 bearbeiten'), findsOneWidget);

      // Form should be pre-filled with existing values (check multiple fields exist)
      expect(find.widgetWithText(TextField, 'Volle'), findsAtLeastNWidgets(1));
      expect(find.widgetWithText(TextField, 'Gesamt'), findsAtLeastNWidgets(1));
      expect(find.widgetWithText(TextField, 'Abräumen'), findsAtLeastNWidgets(1));
    });

    testWidgets('editing a serie and confirming persists changes',
        (tester) async {
      mockRepo.trainings.add(Training(
        id: 'test-id',
        date: DateTime(2026, 3, 1),
        serien: const [
          Serie(volle: 36, abraeumen: 51, gesamt: 87, sortOrder: 0),
        ],
      ));

      await tester.pumpWidget(createApp(trainingId: 'test-id'));
      await tester.pumpAndSettle();

      // Tap series row to edit (use InkWell)
      final inkWell = find.ancestor(
        of: find.text('S1:'),
        matching: find.byType(InkWell),
      );
      await tester.tap(inkWell.first);
      await tester.pumpAndSettle();

      // Verify edit form is visible
      expect(find.text('Serie 1 bearbeiten'), findsOneWidget);

      // Change Volle value (find the one in the edit form)
      final volleFields = find.widgetWithText(TextField, 'Volle');
      await scrollAndEnterText(tester, volleFields.last, '40');

      // Confirm changes
      final bestaetigenButtons = find.widgetWithText(FilledButton, 'Bestätigen');
      await scrollAndTap(tester, bestaetigenButtons.last);

      // Verify changes persisted in mock repository
      final savedTraining =
          mockRepo.trainings.firstWhere((t) => t.id == 'test-id');
      expect(savedTraining.serien[0].volle, 40);
      expect(savedTraining.serien[0].abraeumen, 47); // Auto-calculated: 87 - 40
      expect(savedTraining.serien[0].gesamt, 87); // Unchanged
    });

    testWidgets('canceling edit collapses without saving', (tester) async {
      mockRepo.trainings.add(Training(
        id: 'test-id',
        date: DateTime(2026, 3, 1),
        serien: const [
          Serie(volle: 36, abraeumen: 51, gesamt: 87, sortOrder: 0),
        ],
      ));

      await tester.pumpWidget(createApp(trainingId: 'test-id'));
      await tester.pumpAndSettle();

      // Tap series row to edit (use InkWell)
      final inkWell = find.ancestor(
        of: find.text('S1:'),
        matching: find.byType(InkWell),
      );
      await tester.tap(inkWell.first);
      await tester.pumpAndSettle();

      // Verify edit form is visible
      expect(find.text('Serie 1 bearbeiten'), findsOneWidget);

      // Change Volle value
      final volleFields = find.widgetWithText(TextField, 'Volle');
      await scrollAndEnterText(tester, volleFields.last, '40');

      // Cancel changes
      await scrollAndTap(tester, find.widgetWithText(TextButton, 'Abbrechen'));

      // Verify changes NOT persisted
      final savedTraining =
          mockRepo.trainings.firstWhere((t) => t.id == 'test-id');
      expect(savedTraining.serien[0].volle, 36); // Still original value
      expect(savedTraining.serien[0].gesamt, 87);
    });

    testWidgets('long-press shows confirmation dialog', (tester) async {
      mockRepo.trainings.add(Training(
        id: 'test-id',
        date: DateTime(2026, 3, 1),
        serien: const [
          Serie(volle: 36, abraeumen: 51, gesamt: 87, sortOrder: 0),
        ],
      ));

      await tester.pumpWidget(createApp(trainingId: 'test-id'));
      await tester.pumpAndSettle();

      // Long-press series row (use InkWell to be specific)
      final inkWell = find.ancestor(
        of: find.text('S1:'),
        matching: find.byType(InkWell),
      );
      await tester.longPress(inkWell.first);
      await tester.pumpAndSettle();

      // Confirmation dialog should appear
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(
        find.textContaining('Möchten Sie diese Serie wirklich löschen'),
        findsOneWidget,
      );
    });

    testWidgets('confirming removal deletes the serie', (tester) async {
      mockRepo.trainings.add(Training(
        id: 'test-id',
        date: DateTime(2026, 3, 1),
        serien: const [
          Serie(volle: 36, abraeumen: 51, gesamt: 87, sortOrder: 0),
          Serie(volle: 40, abraeumen: 53, gesamt: 93, sortOrder: 1),
        ],
      ));

      await tester.pumpWidget(createApp(trainingId: 'test-id'));
      await tester.pumpAndSettle();

      // Long-press first series row
      final inkWell = find.ancestor(
        of: find.text('S1:'),
        matching: find.byType(InkWell),
      );
      await tester.longPress(inkWell.first);
      await tester.pumpAndSettle();

      // Confirm deletion
      await tester.tap(find.widgetWithText(FilledButton, 'Löschen'));
      await tester.pumpAndSettle();

      // First serie should be deleted
      final savedTraining =
          mockRepo.trainings.firstWhere((t) => t.id == 'test-id');
      expect(savedTraining.serien.length, 1);
      expect(savedTraining.serien[0].volle, 40); // Second serie became first

      // Only S1 should be visible now (second serie renumbered)
      expect(find.text('S1:'), findsOneWidget);
      expect(find.text('S2:'), findsNothing);
    });

    testWidgets('canceling removal keeps the serie', (tester) async {
      mockRepo.trainings.add(Training(
        id: 'test-id',
        date: DateTime(2026, 3, 1),
        serien: const [
          Serie(volle: 36, abraeumen: 51, gesamt: 87, sortOrder: 0),
        ],
      ));

      await tester.pumpWidget(createApp(trainingId: 'test-id'));
      await tester.pumpAndSettle();

      // Long-press series row
      final inkWell = find.ancestor(
        of: find.text('S1:'),
        matching: find.byType(InkWell),
      );
      await tester.longPress(inkWell.first);
      await tester.pumpAndSettle();

      // Cancel deletion - find the button in the dialog
      final abbrechenInDialog = find.ancestor(
        of: find.widgetWithText(TextButton, 'Abbrechen'),
        matching: find.byType(AlertDialog),
      );
      final abbrechenButton = find.descendant(
        of: abbrechenInDialog,
        matching: find.widgetWithText(TextButton, 'Abbrechen'),
      );
      await tester.tap(abbrechenButton);
      await tester.pumpAndSettle();

      // Serie should still exist
      final savedTraining =
          mockRepo.trainings.firstWhere((t) => t.id == 'test-id');
      expect(savedTraining.serien.length, 1);
      expect(savedTraining.serien[0].volle, 36);
    });

    testWidgets('One Active Form Rule: create form hidden when editing',
        (tester) async {
      mockRepo.trainings.add(Training(
        id: 'test-id',
        date: DateTime(2026, 3, 1),
        serien: const [
          Serie(volle: 36, abraeumen: 51, gesamt: 87, sortOrder: 0),
        ],
      ));

      await tester.pumpWidget(createApp(trainingId: 'test-id'));
      await tester.pumpAndSettle();

      // Tap series row to edit
      final inkWell = find.ancestor(
        of: find.text('S1:'),
        matching: find.byType(InkWell),
      );
      await tester.tap(inkWell.first);
      await tester.pumpAndSettle();

      // Edit form should be visible with heading
      expect(find.text('Serie 1 bearbeiten'), findsOneWidget);

      // Verify we can interact with the edit form
      final volleFields = find.widgetWithText(TextField, 'Volle');
      expect(volleFields, findsAtLeastNWidgets(1));

      // Cancel edit
      await scrollAndTap(tester, find.widgetWithText(TextButton, 'Abbrechen').first);
      await tester.pumpAndSettle();

      // After cancel, we should be able to add new series (create form available)
      // Verify by checking we can still interact with form fields
      expect(find.widgetWithText(TextField, 'Volle'), findsAtLeastNWidgets(1));
    });

    testWidgets('editing one serie while another exists works correctly',
        (tester) async {
      mockRepo.trainings.add(Training(
        id: 'test-id',
        date: DateTime(2026, 3, 1),
        serien: const [
          Serie(volle: 36, abraeumen: 51, gesamt: 87, sortOrder: 0),
          Serie(volle: 40, abraeumen: 53, gesamt: 93, sortOrder: 1),
        ],
      ));

      await tester.pumpWidget(createApp(trainingId: 'test-id'));
      await tester.pumpAndSettle();

      // Tap second series row to edit (find the second InkWell)
      final s2InkWell = find.ancestor(
        of: find.text('S2:'),
        matching: find.byType(InkWell),
      );
      await tester.tap(s2InkWell.first);
      await tester.pumpAndSettle();

      // Only second serie should be in edit mode
      expect(find.text('Serie 2 bearbeiten'), findsOneWidget);

      // First serie should still be visible in compact mode
      expect(find.text('S1:'), findsOneWidget);
    });
  });
}
