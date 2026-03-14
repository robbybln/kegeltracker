import '../models/training.dart';
import '../models/serie.dart';

abstract class TrainingRepository {
  Future<List<Training>> getAllTrainings();
  Future<void> insertTraining(Training training);
  Future<void> updateTraining(Training training);
  Future<void> deleteTraining(String id);
  Future<void> insertSerie(String trainingId, Serie serie);
  Future<void> updateSerie(String trainingId, Serie serie);
  Future<void> deleteSerie(String trainingId, int sortOrder);
}
