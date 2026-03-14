# Changelog

Alle wichtigen Änderungen an diesem Projekt werden in dieser Datei dokumentiert.

Das Format basiert auf [Keep a Changelog](https://keepachangelog.com/de/1.0.0/),
und dieses Projekt folgt [Semantic Versioning](https://semver.org/lang/de/).

## [Unreleased]

### Geplant
- Datenpersistenz mit SQLite/Hive
- Trainings bearbeiten und löschen
- Erweiterte Statistiken mit Charts
- Suche und Filterung
- Export-Funktionen (CSV, PDF)

## [1.0.0] - 2026-02-28

### Added
- ✨ Initiales Release des KegelTracker MVP
- ✅ Trainingsverwaltung: Neue Trainings anlegen mit Datum, Ort und Notizen
- ✅ Serienerfassung: Bis zu 4 Serien pro Training (Volle + Abräumen)
- ✅ Automatische Berechnungen: Gesamt pro Serie und Durchschnitt pro Training
- ✅ HomeScreen: Übersicht aller Trainings in chronologischer Reihenfolge
- ✅ NewTrainingScreen: Formular zum Erfassen neuer Trainings
- ✅ TrainingDetailScreen: Detailansicht mit Serien-Breakdown
- ✅ Material Design 3 Theme mit Light/Dark Mode Support
- ✅ Deutsche Lokalisierung (DD.MM.YYYY Datumsformat)
- ✅ UUID-basierte ID-Generierung für Trainings
- ✅ Formular-Validierung für numerische Eingaben
- 📱 Android & iOS Support

### Technical
- Flutter SDK 3.9.2+
- Dart 3.9.2+
- Dependencies: uuid (^4.5.1), cupertino_icons (^1.0.8)
- Linting: flutter_lints (^5.0.0)

### Known Limitations
- ⚠️ Keine Datenpersistenz: Daten gehen beim App-Schließen verloren
- ⚠️ Mock-Daten: 2 Demo-Trainings beim ersten Start
- ⚠️ Keine Bearbeitungs-/Löschfunktionen
- ⚠️ Keine Statistik-Auswertungen oder Grafiken
- ⚠️ Keine Suche/Filter-Funktionen

---

## Legende

- `Added` - Neue Features
- `Changed` - Änderungen an bestehenden Features
- `Deprecated` - Features, die bald entfernt werden
- `Removed` - Entfernte Features
- `Fixed` - Bug Fixes
- `Security` - Sicherheits-Fixes
- `Technical` - Technische Änderungen (Dependencies, Refactoring)

---

[Unreleased]: https://github.com/yourusername/kegeltracker/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/yourusername/kegeltracker/releases/tag/v1.0.0
