import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kegeltracker/models/serie.dart';
import 'package:kegeltracker/models/training.dart';
import 'package:kegeltracker/providers/training_provider.dart';

import '../repositories/mock_training_repository.dart';

void main() {
  late MockTrainingRepository mockRepo;
  late ProviderContainer container;

  setUp(() {
    mockRepo = MockTrainingRepository();
    container = ProviderContainer(
      overrides: [
        repositoryProvider.overrideWithValue(mockRepo),
      ],
    );
  });

  tearDown(() {
    container.dispose();
  });

  group('TrainingState', () {
    test('default state has empty trainings and no loading', () {
      const state = TrainingState();
      expect(state.trainings, isEmpty);
      expect(state.isLoading, false);
      expect(state.errorMessage, isNull);
    });

    test('copyWith updates trainings', () {
      const state = TrainingState();
      final updated = state.copyWith(
        trainings: [Training(id: '1', date: DateTime(2026, 1, 1))],
      );
      expect(updated.trainings.length, 1);
      expect(updated.isLoading, false);
    });

    test('copyWith clears errorMessage when passed null', () {
      final state = TrainingState(errorMessage: 'some error');
      final updated = state.copyWith(errorMessage: null);
      expect(updated.errorMessage, isNull);
    });

    test('copyWith preserves other fields', () {
      final state = TrainingState(
        trainings: [Training(id: '1', date: DateTime(2026, 1, 1))],
        isLoading: true,
        errorMessage: 'error',
      );
      final updated = state.copyWith(isLoading: false);
      expect(updated.trainings.length, 1);
      expect(updated.isLoading, false);
      expect(updated.errorMessage, isNull);
    });
  });

  group('TrainingNotifier', () {
    test('initial state loads trainings from repository', () async {
      mockRepo.trainings.add(
        Training(id: '1', date: DateTime(2026, 1, 1)),
      );

      container.read(trainingProvider.notifier);
      // Wait for async load to complete
      await Future<void>.delayed(Duration.zero);

      final state = container.read(trainingProvider);
      expect(state.trainings.length, 1);
      expect(state.isLoading, false);
    });

    test('addTraining adds to repository and reloads', () async {
      final notifier = container.read(trainingProvider.notifier);
      await Future<void>.delayed(Duration.zero);

      final training = Training(id: 'new-1', date: DateTime(2026, 2, 1));
      await notifier.addTraining(training);

      final state = container.read(trainingProvider);
      expect(state.trainings.length, 1);
      expect(state.trainings.first.id, 'new-1');
    });

    test('deleteTraining removes from repository and reloads', () async {
      mockRepo.trainings.add(
        Training(id: 'del-1', date: DateTime(2026, 1, 1)),
      );

      final notifier = container.read(trainingProvider.notifier);
      await Future<void>.delayed(Duration.zero);

      await notifier.deleteTraining('del-1');

      final state = container.read(trainingProvider);
      expect(state.trainings, isEmpty);
    });

    test('updateTraining updates in repository and reloads', () async {
      mockRepo.trainings.add(
        Training(
          id: 'upd-1',
          date: DateTime(2026, 1, 1),
          location: 'Old',
        ),
      );

      final notifier = container.read(trainingProvider.notifier);
      await Future<void>.delayed(Duration.zero);

      await notifier.updateTraining(
        Training(id: 'upd-1', date: DateTime(2026, 1, 1), location: 'New'),
      );

      final state = container.read(trainingProvider);
      expect(state.trainings.first.location, 'New');
    });

    test('sets errorMessage on repository failure', () async {
      final notifier = container.read(trainingProvider.notifier);
      await Future<void>.delayed(Duration.zero);

      mockRepo.shouldThrow = true;
      await notifier.addTraining(
        Training(id: 'fail', date: DateTime(2026, 1, 1)),
      );

      final state = container.read(trainingProvider);
      expect(state.errorMessage, isNotNull);
      expect(state.errorMessage, contains('Mock DB error'));
    });

    test('addSerie adds serie to training', () async {
      mockRepo.trainings.add(
        Training(id: 'serie-1', date: DateTime(2026, 1, 1)),
      );

      final notifier = container.read(trainingProvider.notifier);
      await Future<void>.delayed(Duration.zero);

      await notifier.addSerie(
        'serie-1',
        Serie(volle: 30, abraeumen: 25, sortOrder: 0),
      );

      final state = container.read(trainingProvider);
      expect(state.trainings.first.serien.length, 1);
      expect(state.trainings.first.serien.first.volle, 30);
    });

    test('deleteSerie removes serie from training', () async {
      mockRepo.trainings.add(
        Training(
          id: 'sdel-1',
          date: DateTime(2026, 1, 1),
          serien: [Serie(volle: 30, abraeumen: 25, sortOrder: 0)],
        ),
      );

      final notifier = container.read(trainingProvider.notifier);
      await Future<void>.delayed(Duration.zero);

      await notifier.deleteSerie('sdel-1', 0);

      final state = container.read(trainingProvider);
      expect(state.trainings.first.serien, isEmpty);
    });

    test('reload clears error and reloads', () async {
      final notifier = container.read(trainingProvider.notifier);
      await Future<void>.delayed(Duration.zero);

      mockRepo.shouldThrow = true;
      await notifier.addTraining(
        Training(id: 'fail', date: DateTime(2026, 1, 1)),
      );
      expect(container.read(trainingProvider).errorMessage, isNotNull);

      mockRepo.shouldThrow = false;
      await notifier.reload();

      final state = container.read(trainingProvider);
      expect(state.errorMessage, isNull);
      expect(state.isLoading, false);
    });
  });
}
