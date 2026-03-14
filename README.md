# KegelTracker

Eine Flutter-App zur Erfassung und Analyse von Kegel-Trainingseinheiten (9-Pin Bowling). Entwickelt fuer deutschsprachige Kegler, die ihre Trainingsdaten systematisch dokumentieren und auswerten moechten.

---

## Features

### Trainingsverwaltung
- Trainings mit Datum, Ort und Notizen anlegen
- Trainings nachtraeglich bearbeiten (Datum, Ort, Notizen)
- Chronologische Trainingshistorie mit Schnitt-Anzeige
- Empty State mit Hinweis bei leerer Liste

### Serienerfassung
- Bis zu 4 Serien pro Training erfassen (Volle + Abraeumen)
- **Bidirektionale Auto-Berechnung:**
  - Volle + Gesamt eingeben -> Abraeumen wird berechnet
  - Volle + Abraeumen eingeben -> Gesamt wird berechnet
- Inline-Editing: Serie antippen zum Bearbeiten, nochmal tippen zum Zuklappen
- Serie entfernen per Long-Press mit Bestaetigungsdialog
- One Active Form Rule: immer nur ein Formular gleichzeitig sichtbar

### Statistiken
- Gesamtholz und Schnitt pro Training (SummaryBar)
- Schnitt-Anzeige in der Trainingsliste

### Technisch
- Persistente Speicherung mit SQLite (sqflite)
- State Management mit Riverpod 3.x (Notifier Pattern)
- Material Design 3 mit Light/Dark Mode
- Deutsches Datumsformat (DD.MM.YYYY)
- Accessibility-Labels fuer Screenreader
- Reduce-Motion-Unterstuetzung fuer Animationen

---

## Voraussetzungen

- Flutter SDK >= 3.9.2
- Dart SDK >= 3.9.2
- Android Studio oder VS Code mit Flutter-Plugin

## Installation und Start

```bash
git clone <repo-url>
cd kegeltracker
flutter pub get
flutter run
```

Weitere Startoptionen:
```bash
flutter run -d chrome      # Web
flutter run -d windows      # Windows Desktop
flutter run -d <device-id>  # Bestimmtes Geraet
```

---

## Projektstruktur

```
lib/
  main.dart                          # App-Konfiguration, Theme, Routing
  models/
    serie.dart                       # Serie Value Object (Volle, Abraeumen, Gesamt)
    training.dart                    # Training Entity (Datum, Ort, Serien, Notizen)
  repositories/
    training_repository.dart         # Abstrakte Repository-Schnittstelle
    sqlite_training_repository.dart  # SQLite-Implementierung mit sqflite
  providers/
    training_provider.dart           # Riverpod Notifier fuer Trainings-State
  screens/
    home_screen.dart                 # Trainingsliste mit FAB
    new_training_screen.dart         # Neues Training anlegen
    training_detail_screen.dart      # Detailansicht mit Serien-Editing
    edit_training_screen.dart        # Training-Metadaten bearbeiten
  widgets/
    series_input_form.dart           # Formular fuer Serien (Create + Edit Mode)
    series_row.dart                  # Kompakte Serienanzeige mit Expand/Collapse
    summary_bar.dart                 # Gesamtholz + Schnitt Anzeige
    empty_state_view.dart            # Platzhalter bei leerer Liste

test/
  models/                            # Unit Tests fuer Datenmodelle
  repositories/                      # Mock-Repository fuer Tests
  providers/                         # Provider-Tests
  screens/                           # Widget Tests fuer alle Screens
  widgets/                           # Widget Tests fuer wiederverwendbare Widgets
```

### Architektur

```
UI (Screens/Widgets)
       |
   Riverpod Provider (TrainingNotifier)
       |
   Repository (TrainingRepository)
       |
   SQLite (sqflite)
```

- **Models** sind immutable mit `const` Constructors
- **Repository Pattern** mit abstrakter Schnittstelle fuer Testbarkeit
- **Notifier Pattern** (Riverpod 3.x) - `build()` laedt initial, State-Aenderungen ueber Methoden
- **Separation of Concerns**: UI kennt nur Provider, Provider kennt nur Repository

---

## Technologie-Stack

| Komponente | Technologie | Version |
|---|---|---|
| Framework | Flutter | >= 3.9.2 |
| Sprache | Dart | >= 3.9.2 |
| UI | Material Design 3 | - |
| State Management | flutter_riverpod | ^3.0.0 |
| Datenbank | sqflite | ^2.4.2 |
| Dateipfade | path_provider | ^2.1.5 |
| ID-Generierung | uuid | ^4.5.1 |
| Linting | flutter_lints | ^5.0.0 |

---

## Entwicklung

### Code-Qualitaet

```bash
flutter format .        # Code formatieren
flutter analyze         # Linting pruefen
dart fix --apply        # Auto-Fixes anwenden
```

### Tests

```bash
flutter test                              # Alle Tests
flutter test test/models/                 # Nur Model-Tests
flutter test test/widgets/                # Nur Widget-Tests
flutter test --coverage                   # Mit Coverage-Report
```

### Build

```bash
flutter build apk --debug      # Android Debug
flutter build apk --release    # Android Release
flutter build windows           # Windows Desktop
```

---

## Kegelterminologie

| Begriff | Bedeutung |
|---|---|
| **Volle** | Wurf auf alle 9 aufgestellten Kegel |
| **Abraeumen** | Wurf auf die stehen gebliebenen Kegel |
| **Gesamt** | Volle + Abraeumen einer Serie |
| **Serie** | Ein Durchgang im Training (1-4 pro Training) |
| **Schnitt** | Durchschnitt aller Serien-Gesamt-Werte |
| **Holz** | Umgangssprachlich fuer Kegel (z.B. "128 Holz") |

### Wertebereiche

- Volle: 0-135
- Abraeumen: 0-135
- Gesamt: 0-270 (= Volle + Abraeumen)
- Max. 4 Serien pro Training

---

## Dokumentation

- [Product Requirements (PRD)](docs/prd.md)
- [Architektur-Entscheidungen](docs/ARCHITECTURE.md)
- [Changelog](docs/CHANGELOG.md)
- [Contributing Guide](docs/CONTRIBUTING.md)

---

## Status

In aktiver Entwicklung. Aktuelle Version: v1.1 (Persistenz + Editing).
