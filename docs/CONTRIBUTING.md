# Contributing Guide
## KegelTracker

Vielen Dank für dein Interesse, zu KegelTracker beizutragen! 🎉

Dieses Dokument beschreibt die Richtlinien und Best Practices für die Mitarbeit an diesem Projekt.

---

## 📋 Inhaltsverzeichnis

1. [Code of Conduct](#code-of-conduct)
2. [Erste Schritte](#erste-schritte)
3. [Entwicklungsumgebung](#entwicklungsumgebung)
4. [Code-Konventionen](#code-konventionen)
5. [Git Workflow](#git-workflow)
6. [Pull Request Prozess](#pull-request-prozess)
7. [Testing](#testing)
8. [Commit Messages](#commit-messages)

---

## 🤝 Code of Conduct

- Sei respektvoll und konstruktiv
- Akzeptiere konstruktive Kritik
- Fokussiere auf das Beste für die Community
- Zeige Empathie gegenüber anderen Community-Mitgliedern

---

## 🚀 Erste Schritte

### Voraussetzungen

- **Flutter SDK:** >= 3.9.2
- **Dart SDK:** >= 3.9.2
- **IDE:** VS Code, Android Studio oder IntelliJ IDEA
- **Git:** Aktuelle Version

### Repository klonen

```bash
git clone https://github.com/yourusername/kegeltracker.git
cd kegeltracker
```

### Dependencies installieren

```bash
flutter pub get
```

### App starten

```bash
# Verfügbare Geräte anzeigen
flutter devices

# App auf einem Gerät starten
flutter run

# Für spezifisches Gerät
flutter run -d <device-id>

# Für Chrome (Web)
flutter run -d chrome
```

---

## 🛠️ Entwicklungsumgebung

### Empfohlene VS Code Extensions

```json
{
  "recommendations": [
    "dart-code.dart-code",
    "dart-code.flutter",
    "alexisvt.flutter-snippets",
    "nash.awesome-flutter-snippets",
    "mikael.angular-beastcode"
  ]
}
```

### VS Code Settings

```json
{
  "dart.lineLength": 80,
  "editor.formatOnSave": true,
  "editor.rulers": [80],
  "dart.debugExternalPackageLibraries": false,
  "dart.debugSdkLibraries": false
}
```

### Android Studio / IntelliJ Setup

1. Flutter Plugin installieren
2. Dart Plugin installieren
3. File > Settings > Editor > Code Style > Dart
   - Line length: 80

---

## 📐 Code-Konventionen

### Dart Style Guide

Wir folgen dem [Effective Dart Style Guide](https://dart.dev/guides/language/effective-dart/style).

#### Wichtigste Regeln

**Naming Conventions:**
```dart
// Classes, Enums, Typedefs: UpperCamelCase
class Training { }
enum TrainingType { }

// Variables, Functions, Parameters: lowerCamelCase
String userName;
void calculateAverage() { }

// Private members: Prefix mit _
class _TrainingScreenState { }
String _privateVariable;

// Constants: lowerCamelCase
const maxSeriesCount = 4;

// Files: snake_case
// training_detail_screen.dart
```

**Imports:**
```dart
// Dart imports
import 'dart:async';

// Flutter imports
import 'package:flutter/material.dart';

// Third-party packages
import 'package:uuid/uuid.dart';

// Local imports
import '../models/training.dart';
import '../screens/home_screen.dart';
```

**Formatting:**
```dart
// IMMER const verwenden wo möglich
const SizedBox(height: 16);
const Padding(padding: EdgeInsets.all(8.0));

// Trailing commas bei Listen/Maps
ListView(
  children: [
    Text('Item 1'),
    Text('Item 2'),
  ],  // <-- Trailing comma
);

// Line length: 80 Zeichen
// Nutze flutter format für automatische Formatierung
```

### Widget-Struktur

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
    return Container(
      // Widget tree
    );
  }
}
```

### State Management Pattern

```dart
class MyScreen extends StatefulWidget {
  const MyScreen({super.key});

  @override
  State<MyScreen> createState() => _MyScreenState();
}

class _MyScreenState extends State<MyScreen> {
  // State variables
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // UI
    );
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

  // Computed properties als Getter
  double? get average {
    if (serien.isEmpty) return null;
    final total = serien.fold<int>(0, (sum, s) => sum + s.gesamt);
    return total / serien.length;
  }

  // CopyWith für Updates (bei Bedarf)
  Training copyWith({
    String? id,
    DateTime? date,
    String? location,
    List<Serie>? serien,
    String? notes,
  }) {
    return Training(
      id: id ?? this.id,
      date: date ?? this.date,
      location: location ?? this.location,
      serien: serien ?? this.serien,
      notes: notes ?? this.notes,
    );
  }
}
```

---

## 🔀 Git Workflow

### Branch-Strategie

Wir verwenden **Git Flow**:

```
main
  ├── develop
  │     ├── feature/add-statistics
  │     ├── feature/edit-training
  │     ├── bugfix/fix-date-format
  │     └── refactor/improve-state-management
  │
  └── hotfix/critical-bug
```

**Branch-Typen:**
- `main` - Production-ready Code
- `develop` - Integration Branch
- `feature/*` - Neue Features
- `bugfix/*` - Bug Fixes
- `refactor/*` - Code Refactoring
- `hotfix/*` - Kritische Fixes für Production
- `chore/*` - Build, Dependencies, Docs

### Branch erstellen

```bash
# Von develop abzweigen
git checkout develop
git pull origin develop

# Feature Branch erstellen
git checkout -b feature/add-statistics

# Arbeiten und committen
git add .
git commit -m "feat: add statistics screen"

# Pushen
git push origin feature/add-statistics
```

---

## 📝 Commit Messages

Wir verwenden **Conventional Commits**.

### Format

```
<type>(<scope>): <subject>

<body>

<footer>
```

### Types

- `feat`: Neues Feature
- `fix`: Bug Fix
- `docs`: Dokumentation
- `style`: Formatierung, Semicolons, etc. (kein Code-Change)
- `refactor`: Code-Refactoring
- `perf`: Performance-Verbesserung
- `test`: Tests hinzufügen/ändern
- `chore`: Build, Dependencies, Tools
- `ci`: CI/CD Änderungen

### Beispiele

```bash
# Feature
git commit -m "feat(training): add edit functionality"

# Bug Fix
git commit -m "fix(home): correct average calculation"

# Dokumentation
git commit -m "docs: update README with setup instructions"

# Refactoring
git commit -m "refactor(models): use freezed for immutability"

# Tests
git commit -m "test(training): add unit tests for average calculation"

# Chore
git commit -m "chore(deps): upgrade flutter to 3.10"
```

### Breaking Changes

```bash
git commit -m "feat(api)!: change training model structure

BREAKING CHANGE: Training now requires 'createdAt' field"
```

---

## 🔄 Pull Request Prozess

### Vor dem PR

1. **Code formatieren:**
   ```bash
   flutter format .
   ```

2. **Linting prüfen:**
   ```bash
   flutter analyze
   ```

3. **Tests ausführen (wenn vorhanden):**
   ```bash
   flutter test
   ```

4. **Build testen:**
   ```bash
   flutter build apk --debug
   ```

### PR erstellen

1. **Fork & Clone** (falls External Contributor)
2. **Branch erstellen** (siehe Git Workflow)
3. **Änderungen committen** (siehe Commit Messages)
4. **Pushen** zum Fork/Origin
5. **PR auf GitHub erstellen**

### PR-Template

```markdown
## Beschreibung
Kurze Beschreibung der Änderungen

## Art der Änderung
- [ ] Bug Fix
- [ ] Neues Feature
- [ ] Breaking Change
- [ ] Dokumentation

## Checklist
- [ ] Code folgt den Style Guidelines
- [ ] Self-review durchgeführt
- [ ] Kommentare hinzugefügt (komplexe Bereiche)
- [ ] Dokumentation aktualisiert
- [ ] Keine neuen Warnings
- [ ] Tests hinzugefügt (falls relevant)
- [ ] Tests bestehen

## Screenshots (falls UI-Änderungen)
[Screenshots hier einfügen]

## Getestet auf
- [ ] Android
- [ ] iOS
- [ ] Web
```

### Review-Prozess

1. **Automated Checks:**
   - Linting (flutter analyze)
   - Tests (flutter test)
   - Build (flutter build)

2. **Code Review:**
   - Mindestens 1 Approval erforderlich
   - Review-Kommentare addressieren
   - Bei Bedarf Force-Push vermeiden (neue Commits)

3. **Merge:**
   - Squash Merge (clean history)
   - Delete branch after merge

---

## 🧪 Testing

### Unit Tests

```dart
// test/models/training_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:kegeltracker/models/training.dart';
import 'package:kegeltracker/models/serie.dart';

void main() {
  group('Training', () {
    test('calculates average correctly', () {
      final training = Training(
        id: '123',
        date: DateTime.now(),
        serien: [
          const Serie(volle: 25, abraeumen: 103),
          const Serie(volle: 28, abraeumen: 103),
        ],
        notes: null,
      );

      expect(training.average, 129.5);
    });

    test('average is null when no series', () {
      final training = Training(
        id: '123',
        date: DateTime.now(),
        serien: [],
        notes: null,
      );

      expect(training.average, null);
    });
  });
}
```

### Widget Tests

```dart
// test/screens/home_screen_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:kegeltracker/screens/home_screen.dart';

void main() {
  testWidgets('HomeScreen shows training list', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: HomeScreen()),
    );

    expect(find.text('Meine Trainings'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
```

### Tests ausführen

```bash
# Alle Tests
flutter test

# Spezifischer Test
flutter test test/models/training_test.dart

# Mit Coverage
flutter test --coverage
```

---

## 📦 Dependencies hinzufügen

```bash
# Dependency hinzufügen
flutter pub add <package_name>

# Dev Dependency hinzufügen
flutter pub add --dev <package_name>

# Specific Version
flutter pub add <package_name>:<version>

# pubspec.yaml aktualisieren
flutter pub get
```

**Wichtig:**
- Prüfe Lizenz und Maintenance-Status
- Bevorzuge offizielle/populäre Packages
- Dokumentiere Grund für neue Dependency im PR

---

## 🐛 Bug Reports

### Template

```markdown
**Beschreibung:**
Kurze, klare Beschreibung des Bugs

**Steps to Reproduce:**
1. Öffne Screen X
2. Tippe auf Button Y
3. Beobachte Fehler Z

**Expected behavior:**
Was sollte passieren

**Actual behavior:**
Was tatsächlich passiert

**Screenshots:**
[Falls relevant]

**Environment:**
- Flutter version: 3.9.2
- Dart version: 3.9.2
- Device: Pixel 5 (Android 13)
- OS: Android 13
```

---

## 💡 Feature Requests

### Template

```markdown
**Problem:**
Welches Problem soll gelöst werden?

**Proposed Solution:**
Wie könnte es gelöst werden?

**Alternatives:**
Alternativen erwogen?

**Additional Context:**
Screenshots, Mockups, Links
```

---

## 📞 Kontakt & Fragen

- **Issues:** [GitHub Issues](https://github.com/yourusername/kegeltracker/issues)
- **Discussions:** [GitHub Discussions](https://github.com/yourusername/kegeltracker/discussions)
- **Email:** your.email@example.com

---

## 📄 Lizenz

Indem du zu diesem Projekt beiträgst, stimmst du zu, dass deine Beiträge unter der gleichen Lizenz wie das Projekt lizenziert werden.

---

**Vielen Dank für deine Beiträge! 🚀**
