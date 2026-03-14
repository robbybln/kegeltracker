import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/training.dart';
import '../models/serie.dart';
import '../repositories/training_repository.dart';
import '../repositories/sqlite_training_repository.dart';

class TrainingState {
  const TrainingState({
    this.trainings = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  final List<Training> trainings;
  final bool isLoading;
  final String? errorMessage;

  TrainingState copyWith({
    List<Training>? trainings,
    bool? isLoading,
    String? errorMessage,
  }) {
    return TrainingState(
      trainings: trainings ?? this.trainings,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage, // Intentionally nullable — pass null to clear
    );
  }
}

class TrainingNotifier extends Notifier<TrainingState> {
  @override
  TrainingState build() {
    Future.microtask(_loadTrainings);
    return const TrainingState();
  }

  Future<void> _loadTrainings() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final repo = ref.read(repositoryProvider);
      final trainings = await repo.getAllTrainings();
      state = state.copyWith(trainings: trainings, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> addTraining(Training training) async {
    try {
      final repo = ref.read(repositoryProvider);
      await repo.insertTraining(training);
      await _loadTrainings();
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    }
  }

  Future<void> updateTraining(Training training) async {
    try {
      final repo = ref.read(repositoryProvider);
      await repo.updateTraining(training);
      await _loadTrainings();
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    }
  }

  Future<void> deleteTraining(String id) async {
    try {
      final repo = ref.read(repositoryProvider);
      await repo.deleteTraining(id);
      await _loadTrainings();
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    }
  }

  Future<void> addSerie(String trainingId, Serie serie) async {
    try {
      final repo = ref.read(repositoryProvider);
      await repo.insertSerie(trainingId, serie);
      await _loadTrainings();
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    }
  }

  Future<void> updateSerie(String trainingId, Serie serie) async {
    try {
      final repo = ref.read(repositoryProvider);
      await repo.updateSerie(trainingId, serie);
      await _loadTrainings();
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    }
  }

  Future<void> deleteSerie(String trainingId, int sortOrder) async {
    try {
      final repo = ref.read(repositoryProvider);
      await repo.deleteSerie(trainingId, sortOrder);
      await _loadTrainings();
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    }
  }

  Future<void> reload() async {
    await _loadTrainings();
  }
}

final trainingProvider =
    NotifierProvider<TrainingNotifier, TrainingState>(TrainingNotifier.new);

final repositoryProvider = Provider<TrainingRepository>((ref) {
  return SqliteTrainingRepository();
});
