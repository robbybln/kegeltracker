# KegelTracker 🎳

Eine Flutter-App zur Erfassung und Analyse von Kegel-Trainingseinheiten (9-pin Bowling).

[![Flutter Version](https://img.shields.io/badge/Flutter-3.9.2+-blue.svg)](https://flutter.dev/)
[![Dart Version](https://img.shields.io/badge/Dart-3.9.2+-blue.svg)](https://dart.dev/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

---

## 📱 Über das Projekt

KegelTracker hilft Kegelspielern dabei, ihre Trainingseinheiten systematisch zu dokumentieren und ihre Leistung zu analysieren. Die App erfasst wichtige Metriken wie "Volle" und "Abräumen" über mehrere Serien hinweg und berechnet automatisch Durchschnittswerte.

### ✨ Features (v1.0.0)

- ✅ **Trainingsverwaltung:** Neue Trainings mit Datum, Ort und Notizen anlegen
- ✅ **Serienerfassung:** Bis zu 4 Serien pro Training (Volle + Abräumen)
- ✅ **Automatische Berechnungen:** Gesamt pro Serie und Durchschnitt pro Training
- ✅ **Übersichtliche Liste:** Chronologische Darstellung aller Trainings
- ✅ **Detailansicht:** Vollständige Breakdown aller Serien
- ✅ **Material Design 3:** Modernes UI mit Light/Dark Mode
- ✅ **Deutsche Lokalisierung:** DD.MM.YYYY Format und deutsche Beschriftungen

### 🚧 In Entwicklung

- ⏳ **Datenpersistenz:** SQLite/Hive Integration (v1.1)
- ⏳ **Bearbeiten & Löschen:** Trainings nachträglich ändern
- ⏳ **Statistiken:** Grafische Auswertungen und Trends
- ⏳ **Suche & Filter:** Trainings nach Kriterien filtern
- ⏳ **Export:** CSV/PDF Export-Funktionen

---

## 🚀 Quick Start

### Voraussetzungen

- **Flutter SDK:** >= 3.9.2
- **Dart SDK:** >= 3.9.2
- **Android Studio** / **VS Code** mit Flutter-Plugin
- **Git**

### Installation

1. **Repository klonen:**
   ```bash
   git clone https://github.com/yourusername/kegeltracker.git
   cd kegeltracker
   ```

2. **Dependencies installieren:**
   ```bash
   flutter pub get
   ```

3. **App starten:**
   ```bash
   # Verfügbare Geräte anzeigen
   flutter devices

   # App auf einem Gerät starten
   flutter run

   # Für Chrome (Web)
   flutter run -d chrome

   # Für Windows Desktop
   flutter run -d windows
   ```

### Schnellstart ohne Installation

```bash
# Direktes Starten auf verbundenem Gerät
flutter pub get && flutter run
```

---

## 📸 Screenshots

<!-- TODO: Screenshots hinzufügen -->

| Home Screen | Neues Training | Training Details |
|-------------|----------------|------------------|
| ![Home](docs/screenshots/home.png) | ![New](docs/screenshots/new_training.png) | ![Details](docs/screenshots/details.png) |

---

## 🏗️ Projektstruktur

```
kegeltracker/
├── lib/
│   ├── main.dart                      # App Entry Point
│   ├── models/                        # Datenmodelle
│   │   ├── training.dart              # Training Entity
│   │   └── serie.dart                 # Serie Value Object
│   └── screens/                       # UI Screens
│       ├── home_screen.dart           # Trainingsübersicht
│       ├── new_training_screen.dart   # Training erfassen
│       └── training_detail_screen.dart # Detailansicht
├── android/                           # Android-Konfiguration
├── ios/                               # iOS-Konfiguration
├── test/                              # Tests
├── docs/                              # Dokumentation & Screenshots
│   ├── prd.md                         # Product Requirements Document
│   ├── ARCHITECTURE.md                # Technische Architektur
│   ├── CHANGELOG.md                   # Versionshistorie
│   └── CONTRIBUTING.md                # Contribution Guidelines
└── README.md                          # Dieses Dokument
```

Mehr Details: siehe [ARCHITECTURE.md](docs/ARCHITECTURE.md)

---

## 🛠️ Technologie-Stack

| Komponente | Technologie |
|------------|-------------|
| **Framework** | Flutter 3.9.2+ |
| **Sprache** | Dart 3.9.2+ |
| **UI** | Material Design 3 |
| **State Management** | StatefulWidget (MVP) |
| **ID-Generierung** | uuid ^4.5.1 |
| **Linting** | flutter_lints ^5.0.0 |

Geplant für v1.1+:
- **Database:** SQLite / Hive
- **State Management:** Provider / Riverpod
- **Charts:** fl_chart

---

## 📖 Dokumentation

- **[PRD](docs/prd.md)** - Product Requirements Document
- **[ARCHITECTURE](docs/ARCHITECTURE.md)** - Technische Architektur & Design Decisions
- **[CHANGELOG](docs/CHANGELOG.md)** - Versionshistorie
- **[CONTRIBUTING](docs/CONTRIBUTING.md)** - Contribution Guidelines & Code Conventions

---

## 🧪 Testing

```bash
# Unit Tests ausführen
flutter test

# Spezifischen Test ausführen
flutter test test/models/training_test.dart

# Test Coverage generieren
flutter test --coverage

# Coverage anzeigen (lcov erforderlich)
genhtml coverage/lcov.info -o coverage/html
```

**Aktueller Status:** Tests werden in v1.1 hinzugefügt

---

## 🔧 Entwicklung

### Code formatieren

```bash
# Alle Dart-Dateien formatieren
flutter format .

# Spezifische Datei
flutter format lib/main.dart
```

### Linting

```bash
# Analyse ausführen
flutter analyze

# Mit Auto-Fix
dart fix --apply
```

### Build erstellen

```bash
# Android APK (Debug)
flutter build apk --debug

# Android APK (Release)
flutter build apk --release

# iOS (nur auf macOS)
flutter build ios --release

# Windows Desktop
flutter build windows
```

---

## 🗺️ Roadmap

### v1.1.0 - Foundation (Q2 2026)
- [ ] SQLite/Hive Integration
- [ ] Bearbeiten & Löschen von Trainings
- [ ] Unit Tests (80% Coverage)
- [ ] Integration Tests
- [ ] Error Handling & Logging

### v1.2.0 - Enhancement (Q3 2026)
- [ ] Statistik-Dashboard
- [ ] Grafische Auswertungen (Charts)
- [ ] Suche & Filterung
- [ ] Performance-Optimierungen

### v2.0.0 - Expansion (Q4 2026)
- [ ] Cloud-Backup & Sync (Firebase)
- [ ] Multi-Device-Support
- [ ] Export-Funktionen (CSV, PDF)
- [ ] Social Sharing

Vollständige Roadmap: siehe [prd.md](docs/prd.md#8-roadmap--zukünftige-features)

---

## 🤝 Contributing

Beiträge sind willkommen! Bitte lies die [CONTRIBUTING.md](docs/CONTRIBUTING.md) für Details zum Entwicklungsprozess und Code-Konventionen.

### Schnell-Guide

1. Fork das Repository
2. Erstelle einen Feature-Branch (`git checkout -b feature/AmazingFeature`)
3. Committe deine Änderungen (`git commit -m 'feat: add amazing feature'`)
4. Pushe zum Branch (`git push origin feature/AmazingFeature`)
5. Erstelle einen Pull Request

---

## 📜 Lizenz

Dieses Projekt ist lizenziert unter der MIT License - siehe [LICENSE](LICENSE) für Details.

---

## 👨‍💻 Autor

**Dein Name**
- GitHub: [@yourusername](https://github.com/yourusername)
- Email: your.email@example.com

---

## 🙏 Danksagungen

- Flutter Team für das großartige Framework
- Material Design Team für das Design System
- Alle Contributors die zum Projekt beitragen

---

## 📞 Support

- **Bug Reports:** [GitHub Issues](https://github.com/yourusername/kegeltracker/issues)
- **Feature Requests:** [GitHub Discussions](https://github.com/yourusername/kegeltracker/discussions)
- **Dokumentation:** Siehe [docs/](docs/)

---

## 📊 Projekt-Status

![GitHub last commit](https://img.shields.io/github/last-commit/yourusername/kegeltracker)
![GitHub issues](https://img.shields.io/github/issues/yourusername/kegeltracker)
![GitHub pull requests](https://img.shields.io/github/issues-pr/yourusername/kegeltracker)

**Aktueller Status:** 🚧 In aktiver Entwicklung (MVP)

**Version:** 1.0.0
**Release Date:** 28.02.2026

---

<p align="center">Made with ❤️ and Flutter</p>
