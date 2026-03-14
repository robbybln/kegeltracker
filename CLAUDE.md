# Claude AI Assistant Guide
## KegelTracker Projekt

Diese Datei enthält wichtige Informationen und Richtlinien für AI-Assistenten (wie Claude), die an diesem Projekt arbeiten.

---

## 🎯 Projektübersicht

**KegelTracker** ist eine Flutter Mobile App zur Verwaltung von Kegel-Trainingseinheiten (9-pin Bowling).

### Kernziele
- Einfache Erfassung von Trainingsdaten
- Automatische Berechnung von Statistiken (Durchschnitt, Gesamt)
- Deutsche Lokalisierung und Terminologie
- Minimalistischer, fokussierter Feature-Set

### Zielgruppe
- Deutschsprachige Kegler
- Hobbysportler bis ambitionierte Freizeitsportler
- Altersgruppe: 18-65 Jahre

---

## 📚 Wichtige Dokumentation

**Lies diese Dateien zuerst, bevor du Änderungen vornimmst:**

1. **[README.md](README.md)** - Projektübersicht, Setup, Features
2. **[docs/prd.md](docs/prd.md)** - Product Requirements Document (vollständige Feature-Specs)
3. **[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)** - Technische Architektur-Entscheidungen
4. **[docs/CHANGELOG.md](docs/CHANGELOG.md)** - Versionshistorie
5. **[docs/CONTRIBUTING.md](docs/CONTRIBUTING.md)** - Code-Konventionen & Git-Workflow

---

## 🏗️ Architektur-Prinzipien

### 1. KISS (Keep It Simple, Stupid)
- **Bevorzuge einfache Lösungen** gegenüber komplexen
- Keine Over-Engineering im MVP
- Nur notwendige Dependencies hinzufügen

### 2. Immutability First
- Alle Data Models sind `const` und unveränderlich
- Nutze `copyWith()` für Updates (wenn nötig)
- Keine mutable State in Models

### 3. Separation of Concerns
```
lib/
├── models/      # Pure Data (keine Business-Logik außer Gettern)
├── screens/     # UI + lokaler State
└── main.dart    # App-Konfiguration
```

**Zukünftig (v1.1+):**
```
lib/
├── models/      # Domain Models
├── providers/   # State Management (Provider/Riverpod)
├── repositories/# Data Layer (DB Access)
├── screens/     # Presentation Layer
└── widgets/     # Reusable UI Components
```

### 4. Material Design 3
- **Immer** Material 3 Widgets verwenden
- Theme-Farben über `Theme.of(context).colorScheme` referenzieren
- Keine hardcoded Colors/Sizes

---

## 🚫 Einschränkungen & Limitierungen

### Aktuell NICHT implementieren (v1.0.0)
- ❌ **Keine Datenpersistenz** - Kommt in v1.1
- ❌ **Kein State Management** (Provider/Bloc) - Nur lokaler State mit `setState()`
- ❌ **Keine API/Backend-Integration** - Nur lokale Daten
- ❌ **Keine Tests** - Test-Infrastruktur kommt in v1.1
- ❌ **Keine erweiterten Features** (Charts, Export, etc.) - Siehe Roadmap

### Geplant für v1.1+
- ✅ SQLite oder Hive für Persistence
- ✅ Provider/Riverpod für State Management
- ✅ Repository Pattern für Data Layer
- ✅ Unit & Widget Tests

---

## 💻 Code-Stil & Konventionen

### Dart Style Guide
Folge [Effective Dart](https://dart.dev/guides/language/effective-dart/style).

#### Naming Conventions
```dart
// Classes, Enums: UpperCamelCase
class Training { }
class TrainingDetailScreen extends StatelessWidget { }

// Variables, Functions: lowerCamelCase
String userName;
void calculateAverage() { }

// Private: Prefix mit _
class _HomeScreenState extends State<HomeScreen> { }
String _privateField;

// Constants: lowerCamelCase
const maxSeriesCount = 4;
const defaultPadding = 16.0;

// Files: snake_case
training_detail_screen.dart
```

#### Import Order
```dart
// 1. Dart Core
import 'dart:async';

// 2. Flutter
import 'package:flutter/material.dart';

// 3. External Packages
import 'package:uuid/uuid.dart';

// 4. Internal (relative imports)
import '../models/training.dart';
import 'home_screen.dart';
```

### Widget Structure
```dart
class MyWidget extends StatelessWidget {
  const MyWidget({
    super.key,
    required this.title,
    this.subtitle,
  });

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    // Immer Theme.of(context) verwenden
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      color: colorScheme.surface,
      child: Text(
        title,
        style: theme.textTheme.titleLarge,
      ),
    );
  }
}
```

### StatefulWidget Pattern
```dart
class MyScreen extends StatefulWidget {
  const MyScreen({super.key});

  @override
  State<MyScreen> createState() => _MyScreenState();
}

class _MyScreenState extends State<MyScreen> {
  // Controllers als late
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    // IMMER dispose aufrufen
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(/* ... */);
  }
}
```

### Immutable Models
```dart
class Training {
  const Training({
    required this.id,
    required this.date,
    this.location,
    required this.serien,
    this.notes,
  });

  final String id;
  final DateTime date;
  final String? location;
  final List<Serie> serien;
  final String? notes;

  // Getter für berechnete Werte
  double? get average {
    if (serien.isEmpty) return null;
    final total = serien.fold<int>(0, (sum, s) => sum + s.gesamt);
    return total / serien.length;
  }
}
```

---

## 📝 Commit Message Konventionen

**Format:** Conventional Commits

```
<type>(<scope>): <subject>

<body>

<footer>
```

### Types
- `feat`: Neues Feature
- `fix`: Bug Fix
- `docs`: Dokumentation
- `style`: Formatierung (kein Code-Change)
- `refactor`: Code-Refactoring
- `perf`: Performance
- `test`: Tests
- `chore`: Build, Dependencies

### Beispiele
```bash
feat(training): add edit functionality
fix(home): correct average calculation
docs: update README with new features
refactor(models): use freezed for immutability
test(training): add unit tests for average
chore(deps): upgrade flutter to 3.10
```

---

## 🎨 UI/UX Guidelines

### Deutsche Terminologie
**Verwende IMMER deutsche Begriffe:**
- ✅ "Volle" (nicht "Strikes")
- ✅ "Abräumen" (nicht "Spares")
- ✅ "Gesamt" (nicht "Total")
- ✅ "Schnitt" (nicht "Average")
- ✅ "Holz" (nicht "Pins") - z.B. "128 Holz"
- ✅ "Serie" (nicht "Round" oder "Set")

### Datumsformat
```dart
// IMMER deutsches Format: DD.MM.YYYY
final dateStr = '${date.day.toString().padLeft(2, '0')}.'
                '${date.month.toString().padLeft(2, '0')}.'
                '${date.year}';
```

### Material Design 3
```dart
// Theme-Farben verwenden
final colorScheme = Theme.of(context).colorScheme;

Container(
  color: colorScheme.primaryContainer,
  child: Text(
    'Text',
    style: Theme.of(context).textTheme.titleMedium?.copyWith(
      color: colorScheme.onPrimaryContainer,
    ),
  ),
)
```

### Spacing & Layout
```dart
// Konsistente Spacing-Werte
const double spacingXS = 4.0;
const double spacingS = 8.0;
const double spacingM = 16.0;
const double spacingL = 24.0;
const double spacingXL = 32.0;

// Nutze SizedBox für Spacing
SizedBox(height: spacingM)
SizedBox(width: spacingS)
```

---

## 🔄 State Management (Aktuell)

### Lokaler State mit setState()
```dart
class _HomeScreenState extends State<HomeScreen> {
  List<Training> _trainings = [];

  void _addTraining(Training training) {
    setState(() {
      _trainings.insert(0, training);
    });
  }

  void _removeTraining(String id) {
    setState(() {
      _trainings.removeWhere((t) => t.id == id);
    });
  }
}
```

### Navigation
```dart
// Named Routes für Haupt-Screens
Navigator.pushNamed(context, '/new');

// MaterialPageRoute für parametrisierte Screens
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => TrainingDetailScreen(training: training),
  ),
);

// Mit Rückgabewert
final result = await Navigator.pushNamed(context, '/new');
if (result != null && result is Training) {
  _addTraining(result);
}
```

---

## ✅ Do's

### Allgemein
- ✅ Lies IMMER die relevante Dokumentation, bevor du Code änderst
- ✅ Formatiere Code mit `flutter format .` vor dem Commit
- ✅ Prüfe Linting mit `flutter analyze`
- ✅ Verwende `const` Constructors wo immer möglich
- ✅ Nutze Trailing Commas bei Listen/Maps für bessere Formatierung
- ✅ Bevorzuge `final` über `var`
- ✅ Nutze null-safety (`String?`, `required`, etc.)

### UI/UX
- ✅ Verwende IMMER deutsche Beschriftungen
- ✅ Nutze Material 3 Widgets
- ✅ Respektiere Dark Mode (über Theme)
- ✅ Teste auf verschiedenen Bildschirmgrößen

### Code-Qualität
- ✅ Schreibe klare, selbsterklärende Namen
- ✅ Kommentiere komplexe Logik (aber nicht offensichtlichen Code)
- ✅ Halte Funktionen kurz und fokussiert (< 50 Zeilen)
- ✅ Extrahiere wiederverwendbare Widgets

---

## 🚫 Don'ts

### Allgemein
- ❌ NIEMALS Datenpersistenz in v1.0.0 implementieren (kommt in v1.1)
- ❌ KEINE zusätzlichen Dependencies ohne Absprache
- ❌ KEINE Breaking Changes ohne Dokumentation
- ❌ KEINE hardcoded Strings (außer Keys/IDs)
- ❌ KEINE Magic Numbers (nutze named constants)

### UI/UX
- ❌ KEINE englischen Beschriftungen
- ❌ KEINE hardcoded Colors (nutze Theme)
- ❌ KEINE hardcoded Font Sizes (nutze TextTheme)
- ❌ KEINE inkonsistenten Spacing-Werte

### Code-Stil
- ❌ KEINE mutable State in Models
- ❌ KEINE `var` (nutze explizite Typen oder `final`)
- ❌ KEINE ungenutzten Imports
- ❌ KEINE ignorierten Linter-Warnings

---

## 🐛 Debugging & Testing

### Debug-Tipps
```dart
// Nutze debugPrint statt print
debugPrint('Training added: ${training.id}');

// Nutze assert für Development Checks
assert(serien.length <= 4, 'Max 4 Serien erlaubt');

// Nutze try-catch für kritische Operationen
try {
  final training = Training(/* ... */);
} catch (e) {
  debugPrint('Error creating training: $e');
}
```

### Validierung
```dart
// IMMER Input validieren
TextFormField(
  validator: (value) {
    if (value == null || value.isEmpty) {
      return 'Bitte Zahl eingeben';
    }
    if (int.tryParse(value) == null) {
      return 'Zahl';
    }
    return null;
  },
)
```

---

## 📦 Dependencies Management

### Vor dem Hinzufügen einer Dependency
1. **Prüfe Notwendigkeit:** Ist das wirklich nötig?
2. **Prüfe Alternativen:** Gibt es eine einfachere Lösung?
3. **Prüfe Package:**
   - Pub.dev Score (> 130)
   - Maintenance (letztes Update < 6 Monate)
   - Popularity & Likes
   - Lizenz (MIT, BSD, Apache 2.0)
4. **Dokumentiere Grund:** In Commit Message oder PR

### Aktuelle Dependencies
```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8  # iOS Icons
  uuid: ^4.5.1             # Unique IDs

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^5.0.0    # Linting Rules
```

---

## 🎯 Feature-Entwicklung Workflow

### 1. Vor der Implementierung
1. Lies [docs/prd.md](docs/prd.md) - Ist das Feature dokumentiert?
2. Prüfe Roadmap - Ist es für diese Version geplant?
3. Lies [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) - Passt es zur Architektur?

### 2. Während der Implementierung
1. Erstelle Feature-Branch: `git checkout -b feature/name`
2. Implementiere in kleinen, logischen Commits
3. Teste manuell auf verschiedenen Geräten
4. Formatiere & Lint: `flutter format . && flutter analyze`

### 3. Nach der Implementierung
1. Aktualisiere [docs/CHANGELOG.md](docs/CHANGELOG.md)
2. Aktualisiere [README.md](README.md) (falls nötig)
3. Erstelle PR mit klarer Beschreibung
4. Review-Feedback einarbeiten

---

## 🔍 Code Review Checklist

### Vor dem Commit
- [ ] Code formatiert (`flutter format .`)
- [ ] Keine Linting-Errors (`flutter analyze`)
- [ ] Manuelle Tests durchgeführt
- [ ] Deutsche Beschriftungen verwendet
- [ ] Keine hardcoded Werte
- [ ] `const` wo möglich verwendet
- [ ] Imports organisiert

### Vor dem Push
- [ ] Commit Messages folgen Conventional Commits
- [ ] CHANGELOG.md aktualisiert
- [ ] Keine Debug-Prints oder TODOs
- [ ] Keine auskommentierten Code-Blöcke

---

## 📖 Glossar

| Begriff | Englisch | Bedeutung |
|---------|----------|-----------|
| **Volle** | Strikes | Alle Kegel auf einmal getroffen |
| **Abräumen** | Spares | Restliche Kegel erfolgreich abgeräumt |
| **Serie** | Round/Set | Ein Durchgang beim Training (typisch 1-4 pro Training) |
| **Gesamt** | Total | Summe aus Volle + Abräumen |
| **Schnitt** | Average | Durchschnitt aller Serien-Gesamt-Werte |
| **Holz** | Pins | Umgangssprachlich für Kegel (z.B. "128 Holz") |

---

## 🚀 Quick Commands

```bash
# Setup
flutter pub get

# Run
flutter run
flutter run -d chrome
flutter run -d windows

# Code Quality
flutter format .
flutter analyze
dart fix --apply

# Build
flutter build apk --debug
flutter build apk --release

# Clean
flutter clean
```

---

## 📞 Fragen & Hilfe

**Bei Unklarheiten:**
1. Prüfe die Dokumentation in `docs/`
2. Schau in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) nach Design Decisions
3. Prüfe [docs/prd.md](docs/prd.md) für Feature-Specs
4. Frage den Projektowner

**Nie raten - lieber fragen!**

---

## 🔄 Update-Richtlinien

### Diese Datei aktualisieren, wenn:
- Neue Architektur-Entscheidungen getroffen werden
- Code-Konventionen sich ändern
- Neue wichtige Dependencies hinzugefügt werden
- Workflows sich ändern

**Letzte Aktualisierung:** 28.02.2026
**Version:** 1.0.0

---

**Happy Coding! 🎳**
