import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kegeltracker/main.dart';
import 'package:kegeltracker/providers/training_provider.dart';

import 'repositories/mock_training_repository.dart';

void main() {
  testWidgets('App smoke test — renders home screen', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [repositoryProvider.overrideWithValue(MockTrainingRepository())],
        child: const KegelTrackerApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Meine Trainings'), findsOneWidget);
  });
}
