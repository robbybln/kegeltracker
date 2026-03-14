import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kegeltracker/providers/training_provider.dart';
import 'package:kegeltracker/screens/new_training_screen.dart';

import '../repositories/mock_training_repository.dart';

void main() {
  late MockTrainingRepository mockRepo;

  setUp(() {
    mockRepo = MockTrainingRepository();
  });

  Widget createApp() {
    return ProviderScope(
      overrides: [
        repositoryProvider.overrideWithValue(mockRepo),
      ],
      child: const MaterialApp(home: NewTrainingScreen()),
    );
  }

  group('NewTrainingScreen', () {
    testWidgets('pre-fills today date', (tester) async {
      await tester.pumpWidget(createApp());
      await tester.pumpAndSettle();

      final now = DateTime.now();
      final dd = now.day.toString().padLeft(2, '0');
      final mm = now.month.toString().padLeft(2, '0');
      final expected = 'Datum: $dd.$mm.${now.year}';

      expect(find.text(expected), findsOneWidget);
    });

    testWidgets('shows location and notes fields', (tester) async {
      await tester.pumpWidget(createApp());
      await tester.pumpAndSettle();

      expect(find.text('Bahn / Ort (optional)'), findsOneWidget);
      expect(find.text('Notizen (optional)'), findsOneWidget);
    });

    testWidgets('does NOT show series input fields', (tester) async {
      await tester.pumpWidget(createApp());
      await tester.pumpAndSettle();

      // Series input was removed — these labels should not exist
      expect(find.text('S1 Volle'), findsNothing);
      expect(find.text('S2 Volle'), findsNothing);
      expect(find.text('S3 Volle'), findsNothing);
      expect(find.text('S4 Volle'), findsNothing);
      expect(find.text('Serien'), findsNothing);
    });

    testWidgets('button text is "Training erstellen"', (tester) async {
      await tester.pumpWidget(createApp());
      await tester.pumpAndSettle();

      expect(find.text('Training erstellen'), findsOneWidget);
      expect(find.text('Speichern'), findsNothing);
    });

    testWidgets('creates training and navigates to detail', (tester) async {
      await tester.pumpWidget(createApp());
      await tester.pumpAndSettle();

      // Enter location
      await tester.enterText(
        find.widgetWithText(TextField, 'Bahn / Ort (optional)'),
        'Testbahn',
      );

      // Enter notes
      await tester.enterText(
        find.widgetWithText(TextField, 'Notizen (optional)'),
        'Testnotiz',
      );

      // Tap save
      await tester.tap(find.text('Training erstellen'));
      await tester.pumpAndSettle();

      // Training should be persisted in mock repo
      expect(mockRepo.trainings.length, 1);
      expect(mockRepo.trainings.first.location, 'Testbahn');
      expect(mockRepo.trainings.first.notes, 'Testnotiz');
      expect(mockRepo.trainings.first.serien, isEmpty);

      // Should navigate to detail screen — SeriesInputForm visible (form is the empty state)
      expect(find.text('Bestätigen'), findsOneWidget);
    });

    testWidgets('creates training with empty optional fields', (tester) async {
      await tester.pumpWidget(createApp());
      await tester.pumpAndSettle();

      // Tap save without entering anything
      await tester.tap(find.text('Training erstellen'));
      await tester.pumpAndSettle();

      expect(mockRepo.trainings.length, 1);
      expect(mockRepo.trainings.first.location, isNull);
      expect(mockRepo.trainings.first.notes, isNull);
    });
  });
}
