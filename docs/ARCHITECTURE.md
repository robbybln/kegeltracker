# Architektur-Dokumentation
## KegelTracker

**Version:** 1.0.0
**Letzte Aktualisierung:** 28.02.2026

---

## 📋 Inhaltsverzeichnis

1. [Überblick](#überblick)
2. [Technologie-Stack](#technologie-stack)
3. [Projekt-Struktur](#projekt-struktur)
4. [Architektur-Entscheidungen](#architektur-entscheidungen)
5. [Datenmodell](#datenmodell)
6. [State Management](#state-management)
7. [Navigation & Routing](#navigation--routing)
8. [UI/UX Layer](#uiux-layer)
9. [Datenfluss](#datenfluss)
10. [Zukünftige Architektur](#zukünftige-architektur)

---

## 🎯 Überblick

KegelTracker ist eine Flutter-basierte Mobile App zur Verwaltung und Analyse von Kegel-Trainingseinheiten. Die aktuelle Architektur (v1.0.0) ist bewusst einfach gehalten und folgt dem **KISS-Prinzip** (Keep It Simple, Stupid) für einen funktionsfähigen MVP.

### Architektur-Prinzipien
- ✅ **Einfachheit vor Komplexität** - Keine Over-Engineering im MVP
- ✅ **Separation of Concerns** - Models, Screens getrennt
- ✅ **Immutability** - Datenmodelle sind unveränderlich
- ✅ **Declarative UI** - Flutter's deklarativer Ansatz
- ⚠️ **Keine Persistence** - Aktuell nur In-Memory (geplant für v1.1)

---

## 🛠️ Technologie-Stack

### Core Framework
```yaml
Flutter: ^3.9.2
Dart: ^3.9.2
```

### Dependencies
| Package | Version | Zweck |
|---------|---------|-------|
| `flutter` | SDK | Core Framework |
| `cupertino_icons` | ^1.0.8 | iOS-Style Icons |
| `uuid` | ^4.5.1 | Eindeutige IDs für Trainings |

### Dev Dependencies
| Package | Version | Zweck |
|---------|---------|-------|
| `flutter_test` | SDK | Testing Framework |
| `flutter_lints` | ^5.0.0 | Linting Rules |

### UI Framework
- **Material Design 3** (useMaterial3: true)
- Native Flutter Widgets (kein UI-Kit)
- System-basiertes Light/Dark Theme

---

## 📁 Projekt-Struktur

```
kegeltracker/
├── lib/
│   ├── main.dart                      # App Entry Point & Theme Setup
│   ├── models/                        # Data Models (Domain Layer)
│   │   ├── training.dart              # Training Entity
│   │   └── serie.dart                 # Serie Value Object
│   └── screens/                       # UI Layer (Presentation)
│       ├── home_screen.dart           # Training List View
│       ├── new_training_screen.dart   # Training Creation Form
│       └── training_detail_screen.dart # Training Detail View
├── android/                           # Android Platform Code
├── ios/                               # iOS Platform Code
├── test/                              # Unit & Widget Tests (leer)
├── pubspec.yaml                       # Dependencies
├── analysis_options.yaml              # Linting Rules
└── README.md                          # Project Documentation
```

### Verzeichnis-Übersicht

#### `lib/models/`
**Zweck:** Datenmodelle (Domain Layer)
- Enthält unveränderliche (immutable) Datenklassen
- Keine Business-Logik außer einfachen Gettern
- Unabhängig von UI und State Management

#### `lib/screens/`
**Zweck:** UI-Komponenten (Presentation Layer)
- Jeder Screen ist ein eigenständiges Widget
- Verwaltet eigenen State mit StatefulWidget
- Enthält UI-Logik und Navigation

#### `lib/main.dart`
**Zweck:** App-Konfiguration
- MaterialApp-Setup
- Theme-Konfiguration
- Route-Definition
- App-Initialisierung

---

## 🏗️ Architektur-Entscheidungen

### ADR-001: Keine Persistence im MVP
**Status:** ✅ Akzeptiert (vorübergehend)
**Kontext:** MVP soll schnell validiert werden
**Entscheidung:** In-Memory Datenhaltung mit Mock-Daten
**Konsequenzen:**
- ✅ Schnelle Entwicklung
- ✅ Keine Komplexität durch Datenbank
- ❌ Daten gehen beim App-Schließen verloren
- ⚠️ Migration zu SQLite/Hive in v1.1 geplant

---

### ADR-002: Kein State Management Framework
**Status:** ✅ Akzeptiert (vorübergehend)
**Kontext:** Einfache App mit lokaler State-Verwaltung
**Entscheidung:** StatefulWidget mit setState()
**Konsequenzen:**
- ✅ Keine zusätzlichen Dependencies
- ✅ Einfach zu verstehen für Flutter-Anfänger
- ❌ Nicht skalierbar für komplexe Features
- ⚠️ Migration zu Provider/Riverpod bei Wachstum

**Alternative Erwägungen:**
- Provider (offiziell empfohlen, einfach)
- Riverpod (modern, typsicher, testbar)
- Bloc (komplex, aber sehr strukturiert)
- GetX (schnell, aber opinionated)

---

### ADR-003: Material Design 3
**Status:** ✅ Akzeptiert
**Kontext:** Moderne UI mit minimalem Aufwand
**Entscheidung:** Material 3 mit Green Seed Color
**Konsequenzen:**
- ✅ Konsistentes Design System
- ✅ Automatisches Dark Mode Support
- ✅ Zukunftssicher (neuester Standard)
- ✅ Keine Custom Theming nötig

---

### ADR-004: Named Routes (teilweise)
**Status:** ⚠️ Inkonsistent
**Kontext:** Navigation zwischen Screens
**Entscheidung:** Mix aus Named Routes und direktem Navigator.push
**Konsequenzen:**
- ✅ Einfach für einfache Navigation
- ❌ Inkonsistent (HomeScreen + NewTrainingScreen named, DetailScreen nicht)
- ⚠️ Sollte vereinheitlicht werden

**Empfehlung:** Entweder komplett Named Routes oder go_router verwenden

---

## 📊 Datenmodell

### Entity Relationship

```
Training (1) ──── (0..4) Serie
    │
    ├─ id: String (UUID)
    ├─ date: DateTime
    ├─ location: String?
    ├─ serien: List<Serie>
    ├─ notes: String?
    └─ average: double? (computed)
```

### Training Entity

```dart
class Training {
  final String id;              // UUID (Primärschlüssel)
  final DateTime date;          // Trainingsdatum
  final String? location;       // Optional: Trainingsort
  final List<Serie> serien;     // 1-4 Serien
  final String? notes;          // Optional: Technische Notizen

  // Computed Property
  double? get average {
    if (serien.isEmpty) return null;
    final total = serien.fold<int>(
      0,
      (sum, serie) => sum + serie.gesamt
    );
    return total / serien.length;
  }
}
```

**Invarianten:**
- `id` muss eindeutig sein (UUID v4)
- `serien` kann 0-4 Elemente enthalten
- `average` ist null bei 0 Serien

---

### Serie Value Object

```dart
class Serie {
  final int volle;        // Anzahl Volle
  final int abraeumen;    // Anzahl Abräumen

  // Computed Property
  int get gesamt => volle + abraeumen;

  const Serie({
    required this.volle,
    required this.abraeumen,
  });
}
```

**Invarianten:**
- `volle >= 0`
- `abraeumen >= 0`
- `gesamt` ist immer berechnet (kein separates Feld)

---

## 🔄 State Management

### Aktueller Ansatz (v1.0.0)

**Pattern:** Local State mit StatefulWidget

```dart
class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Training> _trainings = [
    // Mock-Daten hardcoded
  ];

  void _addTraining(Training training) {
    setState(() {
      _trainings.insert(0, training);
    });
  }
}
```

**Vorteile:**
- ✅ Einfach und verständlich
- ✅ Keine zusätzlichen Dependencies
- ✅ Built-in Flutter Mechanismus

**Nachteile:**
- ❌ State geht beim Screen-Dispose verloren
- ❌ Keine Persistence
- ❌ Kein Shared State zwischen Screens
- ❌ Schwer testbar

---

### Zukünftiger Ansatz (v1.1+)

**Empfehlung:** Provider oder Riverpod

```dart
// Beispiel mit Provider
class TrainingProvider extends ChangeNotifier {
  List<Training> _trainings = [];

  List<Training> get trainings => _trainings;

  Future<void> loadTrainings() async {
    _trainings = await database.getTrainings();
    notifyListeners();
  }

  Future<void> addTraining(Training training) async {
    await database.insertTraining(training);
    _trainings.insert(0, training);
    notifyListeners();
  }
}
```

---

## 🧭 Navigation & Routing

### Route-Konfiguration

```dart
MaterialApp(
  initialRoute: '/',
  routes: {
    '/': (context) => const HomeScreen(),
    '/new': (context) => const NewTrainingScreen(),
  },
)
```

### Navigationsfluss

```
┌─────────────┐
│ HomeScreen  │ (Start)
└─────┬───────┘
      │
      ├──[FAB]──────────────┐
      │                     ▼
      │            ┌─────────────────────┐
      │            │ NewTrainingScreen   │
      │            └──────┬──────────────┘
      │                   │
      │      [Save]───────┘
      │      (Navigator.pop mit Training)
      │                   │
      ◄───────────────────┘
      │
      └──[Tap Training]────┐
                           ▼
                  ┌──────────────────────┐
                  │ TrainingDetailScreen │
                  └──────────────────────┘
```

### Navigation Code Patterns

**HomeScreen → NewTrainingScreen:**
```dart
Navigator.pushNamed(context, '/new').then((result) {
  if (result != null && result is Training) {
    _addTraining(result);
  }
});
```

**NewTrainingScreen → HomeScreen (mit Daten):**
```dart
Navigator.pop(context, training);
```

**HomeScreen → TrainingDetailScreen:**
```dart
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => TrainingDetailScreen(training: training),
  ),
);
```

---

## 🎨 UI/UX Layer

### Screen-Architektur

Alle Screens folgen diesem Pattern:

```dart
class XxxScreen extends StatefulWidget {
  // Constructor mit optionalen Parametern
  const XxxScreen({super.key, this.param});

  final Type? param;

  @override
  State<XxxScreen> createState() => _XxxScreenState();
}

class _XxxScreenState extends State<XxxScreen> {
  // State-Variablen

  @override
  void initState() {
    super.initState();
    // Initialisierung
  }

  // Helper-Methoden

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(...),
      body: ...,
      floatingActionButton: ...,
    );
  }
}
```

### Theme-System

```dart
// Light Theme
ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: Colors.green,
    brightness: Brightness.light,
  ),
  useMaterial3: true,
)

// Dark Theme
ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: Colors.green,
    brightness: Brightness.dark,
  ),
  useMaterial3: true,
)
```

**Theme Mode:** System (automatisch je nach OS-Einstellung)

---

## 🔄 Datenfluss

### Aktueller Datenfluss (v1.0.0)

```
User Input
    │
    ▼
┌─────────────────┐
│ NewTrainingScreen│
│  (Form State)   │
└────────┬────────┘
         │
         │ [Save Button]
         │ Creates Training Object
         │
         ▼
┌─────────────────┐
│ Navigator.pop   │
│ (return value)  │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│  HomeScreen     │
│  setState()     │
│  _trainings.    │
│  insert(0, t)   │
└─────────────────┘
         │
         ▼
    ListView
    (rebuilt)
```

**Eigenschaften:**
- Unidirektionaler Datenfluss (top-down)
- Kein globaler State
- Navigation als Kommunikationskanal
- setState() triggert UI-Updates

---

### Zukünftiger Datenfluss (mit Persistence)

```
User Input
    │
    ▼
┌─────────────────┐
│  UI Screen      │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│  Provider/      │
│  Repository     │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│  Database       │
│  (SQLite/Hive)  │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ notifyListeners │
└────────┬────────┘
         │
         ▼
    UI Update
```

---

## 🚀 Zukünftige Architektur

### Geplante Änderungen (v1.1 - v2.0)

#### 1. Persistence Layer
```
┌─────────────────────────────────┐
│  Presentation Layer             │
│  (Screens, Widgets)             │
└────────────┬────────────────────┘
             │
┌────────────▼────────────────────┐
│  Business Logic Layer           │
│  (Provider/Riverpod)            │
└────────────┬────────────────────┘
             │
┌────────────▼────────────────────┐
│  Data Layer                     │
│  (Repository Pattern)           │
└────────────┬────────────────────┘
             │
    ┌────────┴────────┐
    ▼                 ▼
┌────────┐      ┌──────────┐
│ Local  │      │ Remote   │
│ DB     │      │ API      │
│(SQLite)│      │(Firebase)│
└────────┘      └──────────┘
```

#### 2. Empfohlene Packages

**State Management:**
- `provider: ^6.x.x` oder `riverpod: ^2.x.x`

**Persistence:**
- `sqflite: ^2.x.x` (SQLite)
- `hive: ^2.x.x` (NoSQL Alternative)
- `path_provider: ^2.x.x` (File Paths)

**Charts & Analytics:**
- `fl_chart: ^0.x.x`
- `syncfusion_flutter_charts: ^x.x.x`

**Backend (optional):**
- `firebase_core: ^2.x.x`
- `cloud_firestore: ^4.x.x`
- `firebase_auth: ^4.x.x`

---

## 📝 Best Practices & Konventionen

### Code-Stil
- Linting mit `flutter_lints`
- Dart Conventions (lowerCamelCase, UpperCamelCase)
- Const Constructors wo möglich
- Immutable Data Models

### Datei-Organisation
- Eine Klasse pro Datei
- Dateiname = Klassenname (snake_case)
- Gruppierung nach Feature/Layer

### Testing (geplant)
```
test/
├── models/
│   ├── training_test.dart
│   └── serie_test.dart
├── screens/
│   └── home_screen_test.dart
└── integration/
    └── app_test.dart
```

---

## 🔍 Architektur-Review Punkte

### ✅ Gut umgesetzt
- Klare Trennung Models/Screens
- Immutable Data Classes
- Material 3 Integration
- Einfache Struktur für MVP

### ⚠️ Verbesserungspotenzial
- State Management (zu basic)
- Keine Persistence
- Inkonsistentes Routing
- Fehlende Tests
- Keine Fehlerbehandlung

### 🎯 Nächste Schritte
1. SQLite/Hive Integration
2. Provider/Riverpod einführen
3. Repository Pattern implementieren
4. Unit Tests schreiben
5. Error Handling hinzufügen

---

**Letzte Aktualisierung:** 28.02.2026
**Maintainer:** Development Team
**Review:** Alle 3 Monate oder bei Major Changes
