import 'package:flutter_test/flutter_test.dart';
import 'package:kegeltracker/models/serie.dart';

void main() {
  group('Serie construction', () {
    test('creates serie with explicit gesamt', () {
      final serie = Serie(volle: 30, abraeumen: 25, gesamt: 55);
      expect(serie.volle, 30);
      expect(serie.abraeumen, 25);
      expect(serie.gesamt, 55);
      expect(serie.sortOrder, 0);
    });

    test('calculates gesamt from volle + abraeumen when omitted', () {
      final serie = Serie(volle: 40, abraeumen: 35);
      expect(serie.gesamt, 75);
    });

    test('uses provided sortOrder', () {
      final serie = Serie(volle: 30, abraeumen: 20, sortOrder: 2);
      expect(serie.sortOrder, 2);
    });

    test('zero values are valid', () {
      final serie = Serie(volle: 0, abraeumen: 0);
      expect(serie.gesamt, 0);
    });

    test('max values are valid', () {
      final serie = Serie(volle: 135, abraeumen: 135, gesamt: 270);
      expect(serie.gesamt, 270);
    });
  });

  group('Serie.validate', () {
    test('returns null for valid values', () {
      expect(Serie.validate(volle: 30, abraeumen: 25, gesamt: 55), isNull);
    });

    test('returns null for zero values', () {
      expect(Serie.validate(volle: 0, abraeumen: 0, gesamt: 0), isNull);
    });

    test('returns null for max values', () {
      expect(Serie.validate(volle: 135, abraeumen: 135, gesamt: 270), isNull);
    });

    test('returns error for negative volle', () {
      final result = Serie.validate(volle: -1, abraeumen: 0, gesamt: -1);
      expect(result, isNotNull);
      expect(result, contains('Volle'));
    });

    test('returns error for volle exceeding max', () {
      final result = Serie.validate(volle: 136, abraeumen: 0, gesamt: 136);
      expect(result, isNotNull);
      expect(result, contains('Volle'));
    });

    test('returns error for negative abraeumen', () {
      final result = Serie.validate(volle: 0, abraeumen: -1, gesamt: -1);
      expect(result, isNotNull);
      expect(result, contains('Abraeumen'));
    });

    test('returns error for abraeumen exceeding max', () {
      final result = Serie.validate(volle: 0, abraeumen: 136, gesamt: 136);
      expect(result, isNotNull);
      expect(result, contains('Abraeumen'));
    });

    test('returns error for gesamt exceeding max', () {
      final result = Serie.validate(volle: 135, abraeumen: 135, gesamt: 271);
      expect(result, isNotNull);
      expect(result, contains('Gesamt'));
    });

    test('returns error when gesamt does not equal volle + abraeumen', () {
      final result = Serie.validate(volle: 30, abraeumen: 25, gesamt: 60);
      expect(result, isNotNull);
      expect(result, contains('Gesamt'));
    });
  });

  group('Validation constants', () {
    test('maxVolle is 135', () => expect(maxVolle, 135));
    test('maxAbraeumen is 135', () => expect(maxAbraeumen, 135));
    test('maxGesamt is 270', () => expect(maxGesamt, 270));
    test('maxSeriesCount is 4', () => expect(maxSeriesCount, 4));
  });
}
