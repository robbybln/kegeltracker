import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kegeltracker/models/training.dart';
import 'package:kegeltracker/providers/training_provider.dart';
import 'package:kegeltracker/screens/edit_training_screen.dart';

import '../repositories/mock_training_repository.dart';

void main() {
  late MockTrainingRepository mockRepo;

  setUp(() {
    mockRepo = MockTrainingRepository();
  });

  Widget createApp() {
    return ProviderScope(
      overrides: [repositoryProvider.overrideWithValue(mockRepo)],
      child: const MaterialApp(
        home: EditTrainingScreen(trainingId: 'test-id'),
      ),
    );
  }

  group('EditTrainingScreen', () {
    testWidgets('form pre-fills with training metadata', (tester) async {
      mockRepo.trainings.add(Training(
        id: 'test-id',
        date: DateTime(2026, 2, 15),
        location: 'Kegelhalle Musterstadt',
        notes: 'Test-Notiz',
      ));

      await tester.pumpWidget(createApp());
      await tester.pumpAndSettle();

      // Datum should show pre-filled date
      expect(find.text('15.02.2026'), findsOneWidget);

      // Ort should be pre-filled
      expect(find.text('Kegelhalle Musterstadt'), findsOneWidget);

      // Notizen should be pre-filled
      expect(find.text('Test-Notiz'), findsOneWidget);
    });

    testWidgets('save persists changes to mock repository', (tester) async {
      mockRepo.trainings.add(Training(
        id: 'test-id',
        date: DateTime(2026, 2, 15),
        location: 'Alte Halle',
        notes: 'Alte Notiz',
      ));

      await tester.pumpWidget(createApp());
      await tester.pumpAndSettle();

      // Change location
      final locationField = find.widgetWithText(TextField, 'Alte Halle');
      await tester.enterText(locationField, 'Neue Halle');

      // Change notes
      final notesField = find.widgetWithText(TextField, 'Alte Notiz');
      await tester.enterText(notesField, 'Neue Notiz');

      // Tap Speichern
      await tester.tap(find.text('Speichern'));
      await tester.pumpAndSettle();

      // Verify repository was updated
      final updatedTraining = mockRepo.trainings.first;
      expect(updatedTraining.location, 'Neue Halle');
      expect(updatedTraining.notes, 'Neue Notiz');
    });

    testWidgets('cancel/back leaves data unchanged', (tester) async {
      mockRepo.trainings.add(Training(
        id: 'test-id',
        date: DateTime(2026, 2, 15),
        location: 'Original',
        notes: 'Original Notiz',
      ));

      // Set up proper navigation context with a home screen
      await tester.pumpWidget(ProviderScope(
        overrides: [repositoryProvider.overrideWithValue(mockRepo)],
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          const EditTrainingScreen(trainingId: 'test-id'),
                    ),
                  );
                },
                child: const Text('Open Edit'),
              ),
            ),
          ),
        ),
      ));

      // Open edit screen
      await tester.tap(find.text('Open Edit'));
      await tester.pumpAndSettle();

      // Change location
      final locationField = find.widgetWithText(TextField, 'Original');
      await tester.enterText(locationField, 'Geändert');

      // Tap back button
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      // Verify repository was NOT updated
      final training = mockRepo.trainings.first;
      expect(training.location, 'Original');
      expect(training.notes, 'Original Notiz');
    });

    testWidgets('after save, navigation back occurs', (tester) async {
      mockRepo.trainings.add(Training(
        id: 'test-id',
        date: DateTime(2026, 2, 15),
        location: 'Test',
      ));

      await tester.pumpWidget(ProviderScope(
        overrides: [repositoryProvider.overrideWithValue(mockRepo)],
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          const EditTrainingScreen(trainingId: 'test-id'),
                    ),
                  );
                },
                child: const Text('Open Edit'),
              ),
            ),
          ),
        ),
      ));

      // Open edit screen
      await tester.tap(find.text('Open Edit'));
      await tester.pumpAndSettle();

      // Verify we're on edit screen
      expect(find.text('Training bearbeiten'), findsOneWidget);

      // Tap Speichern
      await tester.tap(find.text('Speichern'));
      await tester.pumpAndSettle();

      // Verify we navigated back (edit screen title should be gone)
      expect(find.text('Training bearbeiten'), findsNothing);
      expect(find.text('Open Edit'), findsOneWidget);
    });

    testWidgets('preserves serien and type fields when saving',
        (tester) async {
      mockRepo.trainings.add(Training(
        id: 'test-id',
        date: DateTime(2026, 2, 15),
        location: 'Test',
        serien: const [],
        type: 'test-type',
      ));

      await tester.pumpWidget(createApp());
      await tester.pumpAndSettle();

      // Change location
      final locationField = find.widgetWithText(TextField, 'Test');
      await tester.enterText(locationField, 'Neue Halle');

      // Tap Speichern
      await tester.tap(find.text('Speichern'));
      await tester.pumpAndSettle();

      // Verify serien and type are preserved
      final updatedTraining = mockRepo.trainings.first;
      expect(updatedTraining.serien, isEmpty);
      expect(updatedTraining.type, 'test-type');
    });

    testWidgets('allows empty location and notes', (tester) async {
      mockRepo.trainings.add(Training(
        id: 'test-id',
        date: DateTime(2026, 2, 15),
        location: 'Halle',
        notes: 'Notiz',
      ));

      await tester.pumpWidget(createApp());
      await tester.pumpAndSettle();

      // Clear location
      final locationField = find.widgetWithText(TextField, 'Halle');
      await tester.enterText(locationField, '');

      // Clear notes
      final notesField = find.widgetWithText(TextField, 'Notiz');
      await tester.enterText(notesField, '');

      // Tap Speichern
      await tester.tap(find.text('Speichern'));
      await tester.pumpAndSettle();

      // Verify fields are null (not empty strings)
      final updatedTraining = mockRepo.trainings.first;
      expect(updatedTraining.location, isNull);
      expect(updatedTraining.notes, isNull);
    });
  });
}
