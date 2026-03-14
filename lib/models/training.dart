import 'serie.dart';

class Training {
  final String id;
  final DateTime date;
  final String? location;
  final List<Serie> serien;
  final String? notes;
  final String? type;

  const Training({
    required this.id,
    required this.date,
    this.location,
    this.serien = const [],
    this.notes,
    this.type,
  });

  // Schnitt (Durchschnitt) über alle Serien, basierend auf gesamt
  double? get average {
    if (serien.isEmpty) return null;
    final sum = serien.fold<int>(0, (acc, s) => acc + s.gesamt);
    return sum / serien.length;
  }
}
