import 'package:sqflite/sqflite.dart';

import '../models/serie.dart';
import '../models/training.dart';
import 'training_repository.dart';

class SqliteTrainingRepository implements TrainingRepository {
  Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = '$dbPath/kegeltracker.db';
    return openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE trainings (
            id TEXT PRIMARY KEY,
            date TEXT NOT NULL,
            location TEXT,
            notes TEXT,
            type TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE series (
            training_id TEXT NOT NULL,
            sort_order INTEGER NOT NULL,
            volle INTEGER NOT NULL,
            abraeumen INTEGER NOT NULL,
            gesamt INTEGER NOT NULL,
            PRIMARY KEY (training_id, sort_order),
            FOREIGN KEY (training_id) REFERENCES trainings(id) ON DELETE CASCADE
          )
        ''');
      },
    );
  }

  @override
  Future<List<Training>> getAllTrainings() async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT t.id, t.date, t.location, t.notes, t.type,
             s.sort_order, s.volle, s.abraeumen, s.gesamt
      FROM trainings t
      LEFT JOIN series s ON t.id = s.training_id
      ORDER BY t.date DESC, t.id, s.sort_order
    ''');

    final Map<String, Training> trainingMap = {};

    for (final row in rows) {
      final id = row['id'] as String;

      if (!trainingMap.containsKey(id)) {
        trainingMap[id] = _mapToTraining(row, []);
      }

      if (row['sort_order'] != null) {
        final serie = _mapToSerie(row);
        final existing = trainingMap[id]!;
        trainingMap[id] = Training(
          id: existing.id,
          date: existing.date,
          location: existing.location,
          notes: existing.notes,
          type: existing.type,
          serien: [...existing.serien, serie],
        );
      }
    }

    return trainingMap.values.toList();
  }

  @override
  Future<void> insertTraining(Training training) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.insert('trainings', {
        'id': training.id,
        'date': training.date.toIso8601String(),
        'location': training.location,
        'notes': training.notes,
        'type': training.type,
      });

      for (final serie in training.serien) {
        await txn.insert('series', {
          'training_id': training.id,
          'sort_order': serie.sortOrder,
          'volle': serie.volle,
          'abraeumen': serie.abraeumen,
          'gesamt': serie.gesamt,
        });
      }
    });
  }

  @override
  Future<void> updateTraining(Training training) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.update(
        'trainings',
        {
          'date': training.date.toIso8601String(),
          'location': training.location,
          'notes': training.notes,
          'type': training.type,
        },
        where: 'id = ?',
        whereArgs: [training.id],
      );
    });
  }

  @override
  Future<void> deleteTraining(String id) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('trainings', where: 'id = ?', whereArgs: [id]);
    });
  }

  @override
  Future<void> insertSerie(String trainingId, Serie serie) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.insert('series', {
        'training_id': trainingId,
        'sort_order': serie.sortOrder,
        'volle': serie.volle,
        'abraeumen': serie.abraeumen,
        'gesamt': serie.gesamt,
      });
    });
  }

  @override
  Future<void> updateSerie(String trainingId, Serie serie) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.update(
        'series',
        {
          'volle': serie.volle,
          'abraeumen': serie.abraeumen,
          'gesamt': serie.gesamt,
        },
        where: 'training_id = ? AND sort_order = ?',
        whereArgs: [trainingId, serie.sortOrder],
      );
    });
  }

  @override
  Future<void> deleteSerie(String trainingId, int sortOrder) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete(
        'series',
        where: 'training_id = ? AND sort_order = ?',
        whereArgs: [trainingId, sortOrder],
      );
    });
  }

  Training _mapToTraining(Map<String, Object?> row, List<Serie> serien) {
    return Training(
      id: row['id'] as String,
      date: DateTime.parse(row['date'] as String),
      location: row['location'] as String?,
      notes: row['notes'] as String?,
      type: row['type'] as String?,
      serien: serien,
    );
  }

  Serie _mapToSerie(Map<String, Object?> row) {
    return Serie(
      volle: row['volle'] as int,
      abraeumen: row['abraeumen'] as int,
      gesamt: row['gesamt'] as int,
      sortOrder: row['sort_order'] as int,
    );
  }
}
