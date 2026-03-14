import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kegeltracker/models/training.dart';
import 'package:kegeltracker/models/serie.dart';
import 'package:kegeltracker/providers/training_provider.dart';
import 'package:kegeltracker/screens/home_screen.dart';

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
      child: const MaterialApp(home: HomeScreen()),
    );
  }

  group('HomeScreen', () {
    testWidgets('shows empty state when no trainings exist', (tester) async {
      await tester.pumpWidget(createApp());
      await tester.pumpAndSettle();

      expect(find.text('Erstes Training erfassen'), findsOneWidget);
      expect(find.text('Neues Training starten'), findsOneWidget);
    });

    testWidgets('shows training list with date, location, series count, Schnitt', (tester) async {
      mockRepo.trainings.addAll([
        Training(
          id: 'test-1',
          date: DateTime(2026, 2, 15),
          location: 'Kegelcenter XYZ',
          serien: const [
            Serie(volle: 90, abraeumen: 38),
            Serie(volle: 92, abraeumen: 36),
          ],
        ),
      ]);

      await tester.pumpWidget(createApp());
      await tester.pumpAndSettle();

      // Empty state should NOT be visible
      expect(find.text('Erstes Training erfassen'), findsNothing);

      // Date in DD.MM.YYYY
      expect(find.text('15.02.2026'), findsOneWidget);

      // Location, series count, Schnitt in subtitle
      expect(find.textContaining('Kegelcenter XYZ'), findsOneWidget);
      expect(find.textContaining('Serien: 2'), findsOneWidget);
      expect(find.textContaining('Schnitt:'), findsOneWidget);
    });

    testWidgets('navigates to NewTrainingScreen on FAB tap', (tester) async {
      await tester.pumpWidget(createApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Neues Training'));
      await tester.pumpAndSettle();

      // NewTrainingScreen should be visible
      expect(find.text('Neues Training'), findsWidgets);
    });

    testWidgets('navigates to NewTrainingScreen via empty state button', (tester) async {
      await tester.pumpWidget(createApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Neues Training starten'));
      await tester.pumpAndSettle();

      // Should navigate away from empty state
      expect(find.text('Erstes Training erfassen'), findsNothing);
    });

    testWidgets('navigates to detail screen on training tap', (tester) async {
      mockRepo.trainings.add(
        Training(
          id: 'test-detail',
          date: DateTime(2026, 1, 10),
          location: 'Halle ABC',
          serien: const [],
        ),
      );

      await tester.pumpWidget(createApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('10.01.2026'));
      await tester.pumpAndSettle();

      // TrainingDetailScreen shows SeriesInputForm (form is the empty state)
      expect(find.text('Bestätigen'), findsOneWidget);
    });

    testWidgets('uses German decimal comma for Schnitt', (tester) async {
      mockRepo.trainings.add(
        Training(
          id: 'test-schnitt',
          date: DateTime(2026, 3, 1),
          serien: const [
            Serie(volle: 90, abraeumen: 38), // 128
            Serie(volle: 92, abraeumen: 37), // 129
          ],
        ),
      );

      await tester.pumpWidget(createApp());
      await tester.pumpAndSettle();

      // Average is 128.5 -> should display as 128,5
      expect(find.textContaining('128,5'), findsOneWidget);
    });

    testWidgets('changing training date triggers list re-sort (newest first)',
        (tester) async {
      // Add two trainings with different dates
      mockRepo.trainings.addAll([
        Training(
          id: 'old-training',
          date: DateTime(2026, 1, 10), // Older date
          location: 'Alte Halle',
        ),
        Training(
          id: 'new-training',
          date: DateTime(2026, 3, 1), // Newer date
          location: 'Neue Halle',
        ),
      ]);

      await tester.pumpWidget(createApp());
      await tester.pumpAndSettle();

      // Find all ListTile widgets (training items)
      final listTiles = tester.widgetList<ListTile>(find.byType(ListTile));

      // Verify initial order: newest first
      // First ListTile should be the newer training (2026-03-01)
      expect(
        (listTiles.first.title as Text).data,
        '01.03.2026',
      );

      // Second ListTile should be the older training (2026-01-10)
      expect(
        (listTiles.last.title as Text).data,
        '10.01.2026',
      );

      // Now simulate updating the old training to a future date
      // This would happen via EditTrainingScreen -> updateTraining
      mockRepo.trainings.removeWhere((t) => t.id == 'old-training');
      mockRepo.trainings.add(
        Training(
          id: 'old-training',
          date: DateTime(2026, 3, 15), // Future date (newer than new-training)
          location: 'Alte Halle',
        ),
      );

      // Trigger rebuild by calling provider reload
      final container = ProviderScope.containerOf(
        tester.element(find.byType(HomeScreen)),
      );
      await container.read(trainingProvider.notifier).reload();
      await tester.pumpAndSettle();

      // Verify new order: updated training should now be first
      final updatedListTiles =
          tester.widgetList<ListTile>(find.byType(ListTile));

      expect(
        (updatedListTiles.first.title as Text).data,
        '15.03.2026', // Updated old-training is now first
      );

      expect(
        (updatedListTiles.last.title as Text).data,
        '01.03.2026', // new-training is now second
      );
    });
  });
}
