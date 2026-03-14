import 'package:flutter_test/flutter_test.dart';
import 'package:kegeltracker/models/serie.dart';
import 'package:kegeltracker/models/training.dart';

void main() {
  group('Training construction', () {
    test('creates training with required fields', () {
      final training = Training(
        id: 'test-1',
        date: DateTime(2026, 2, 28),
      );
      expect(training.id, 'test-1');
      expect(training.date, DateTime(2026, 2, 28));
      expect(training.location, isNull);
      expect(training.notes, isNull);
      expect(training.type, isNull);
      expect(training.serien, isEmpty);
    });

    test('creates training with all fields', () {
      final training = Training(
        id: 'test-2',
        date: DateTime(2026, 1, 15),
        location: 'Kegelhalle München',
        notes: 'Gutes Training',
        type: 'wettkampf',
        serien: [
          Serie(volle: 30, abraeumen: 25, sortOrder: 0),
        ],
      );
      expect(training.location, 'Kegelhalle München');
      expect(training.notes, 'Gutes Training');
      expect(training.type, 'wettkampf');
      expect(training.serien.length, 1);
    });
  });

  group('Training.average', () {
    test('returns null when no serien', () {
      final training = Training(id: '1', date: DateTime(2026, 1, 1));
      expect(training.average, isNull);
    });

    test('calculates average for single serie', () {
      final training = Training(
        id: '1',
        date: DateTime(2026, 1, 1),
        serien: [Serie(volle: 30, abraeumen: 20, gesamt: 50)],
      );
      expect(training.average, 50.0);
    });

    test('calculates average for multiple serien', () {
      final training = Training(
        id: '1',
        date: DateTime(2026, 1, 1),
        serien: [
          Serie(volle: 30, abraeumen: 20, gesamt: 50, sortOrder: 0),
          Serie(volle: 40, abraeumen: 30, gesamt: 70, sortOrder: 1),
          Serie(volle: 35, abraeumen: 25, gesamt: 60, sortOrder: 2),
        ],
      );
      expect(training.average, 60.0);
    });

    test('handles non-integer average', () {
      final training = Training(
        id: '1',
        date: DateTime(2026, 1, 1),
        serien: [
          Serie(volle: 30, abraeumen: 20, gesamt: 50, sortOrder: 0),
          Serie(volle: 30, abraeumen: 21, gesamt: 51, sortOrder: 1),
        ],
      );
      expect(training.average, 50.5);
    });
  });

  group('Training default serien', () {
    test('default serien is empty unmodifiable list', () {
      final training = Training(id: '1', date: DateTime(2026, 1, 1));
      expect(training.serien, isA<List<Serie>>());
      expect(training.serien, isEmpty);
    });
  });
}
