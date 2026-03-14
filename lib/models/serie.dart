/// Validation constants for 9-pin bowling series (15 throws × 9 pins)
const int maxVolle = 135;
const int maxAbraeumen = 135;
const int maxGesamt = 270;
const int maxSeriesCount = 4;

class Serie {
  final int volle;
  final int abraeumen;
  final int gesamt;
  final int sortOrder;

  const Serie({
    required this.volle,
    required this.abraeumen,
    int? gesamt,
    this.sortOrder = 0,
  }) : gesamt = gesamt ?? (volle + abraeumen);

  /// Validates that all serie values are within valid ranges
  /// and consistent (gesamt == volle + abraeumen).
  /// Returns null if valid, error message string if invalid.
  static String? validate({
    required int volle,
    required int abraeumen,
    required int gesamt,
  }) {
    if (volle < 0 || volle > maxVolle) {
      return 'Volle muss zwischen 0 und $maxVolle liegen';
    }
    if (abraeumen < 0 || abraeumen > maxAbraeumen) {
      return 'Abraeumen muss zwischen 0 und $maxAbraeumen liegen';
    }
    if (gesamt < 0 || gesamt > maxGesamt) {
      return 'Gesamt muss zwischen 0 und $maxGesamt liegen';
    }
    if (gesamt != volle + abraeumen) {
      return 'Gesamt muss gleich Volle + Abraeumen sein';
    }
    return null;
  }
}
