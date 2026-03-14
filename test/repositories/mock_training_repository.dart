import 'package:kegeltracker/models/serie.dart';
import 'package:kegeltracker/models/training.dart';
import 'package:kegeltracker/repositories/training_repository.dart';

class MockTrainingRepository implements TrainingRepository {
  final List<Training> trainings = [];
  bool shouldThrow = false;

  @override
  Future<List<Training>> getAllTrainings() async {
    if (shouldThrow) throw Exception('Mock DB error');
    return List.unmodifiable(trainings);
  }

  @override
  Future<void> insertTraining(Training training) async {
    if (shouldThrow) throw Exception('Mock DB error');
    trainings.add(training);
  }

  @override
  Future<void> updateTraining(Training training) async {
    if (shouldThrow) throw Exception('Mock DB error');
    final index = trainings.indexWhere((t) => t.id == training.id);
    if (index == -1) throw Exception('Training not found');
    trainings[index] = training;
  }

  @override
  Future<void> deleteTraining(String id) async {
    if (shouldThrow) throw Exception('Mock DB error');
    trainings.removeWhere((t) => t.id == id);
  }

  @override
  Future<void> insertSerie(String trainingId, Serie serie) async {
    if (shouldThrow) throw Exception('Mock DB error');
    final index = trainings.indexWhere((t) => t.id == trainingId);
    if (index == -1) throw Exception('Training not found');
    final training = trainings[index];
    trainings[index] = Training(
      id: training.id,
      date: training.date,
      location: training.location,
      notes: training.notes,
      type: training.type,
      serien: [...training.serien, serie],
    );
  }

  @override
  Future<void> updateSerie(String trainingId, Serie serie) async {
    if (shouldThrow) throw Exception('Mock DB error');
    final index = trainings.indexWhere((t) => t.id == trainingId);
    if (index == -1) throw Exception('Training not found');
    final training = trainings[index];
    final updatedSerien = training.serien.map((s) {
      return s.sortOrder == serie.sortOrder ? serie : s;
    }).toList();
    trainings[index] = Training(
      id: training.id,
      date: training.date,
      location: training.location,
      notes: training.notes,
      type: training.type,
      serien: updatedSerien,
    );
  }

  @override
  Future<void> deleteSerie(String trainingId, int sortOrder) async {
    if (shouldThrow) throw Exception('Mock DB error');
    final index = trainings.indexWhere((t) => t.id == trainingId);
    if (index == -1) throw Exception('Training not found');
    final training = trainings[index];
    trainings[index] = Training(
      id: training.id,
      date: training.date,
      location: training.location,
      notes: training.notes,
      type: training.type,
      serien: training.serien.where((s) => s.sortOrder != sortOrder).toList(),
    );
  }
}
