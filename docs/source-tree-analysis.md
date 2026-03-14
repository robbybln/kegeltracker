# Source Tree Analysis
## KegelTracker

**Generated:** 2026-02-28
**Scan Level:** Deep

---

## Annotated Directory Tree

```
kegeltracker/
├── lib/                                # Application source code
│   ├── main.dart                       # [ENTRY POINT] App config, theme, routes
│   ├── models/                         # Domain Layer - Pure data classes
│   │   ├── serie.dart                  # Serie value object (volle, abraeumen, gesamt)
│   │   └── training.dart               # Training entity (id, date, location, serien, notes, average)
│   └── screens/                        # Presentation Layer - UI screens
│       ├── home_screen.dart            # [MAIN SCREEN] Training list, navigation hub
│       ├── new_training_screen.dart    # Training creation form (4 series, date picker)
│       └── training_detail_screen.dart # Read-only training detail view
│
├── test/                               # Test directory (currently empty)
│
├── android/                            # Android platform configuration
│   ├── app/
│   │   ├── build.gradle.kts            # App-level build config
│   │   └── src/main/                   # Android manifest, main activity
│   ├── build.gradle.kts                # Project-level build config
│   ├── gradle.properties               # Gradle properties
│   ├── settings.gradle.kts             # Gradle settings
│   └── gradlew / gradlew.bat          # Gradle wrapper
│
├── ios/                                # iOS platform configuration
│   ├── Runner/                         # iOS app target
│   └── Runner.xcworkspace/             # Xcode workspace
│
├── web/                                # Web platform configuration
│   ├── index.html                      # Web entry point
│   ├── manifest.json                   # PWA manifest
│   └── favicon.png                     # Web favicon
│
├── windows/                            # Windows desktop configuration
│   └── CMakeLists.txt                  # CMake build config
│
├── linux/                              # Linux desktop configuration
│   └── CMakeLists.txt                  # CMake build config
│
├── macos/                              # macOS desktop configuration
│
├── docs/                               # Project documentation
│   ├── index.md                        # Documentation master index
│   ├── prd.md                          # Product Requirements Document
│   ├── ARCHITECTURE.md                 # Technical architecture
│   ├── CHANGELOG.md                    # Version history
│   ├── CONTRIBUTING.md                 # Contribution guidelines
│   ├── project-overview.md             # Project overview (generated)
│   ├── source-tree-analysis.md         # This file
│   ├── component-inventory.md          # UI components catalog
│   ├── data-models.md                  # Data model documentation
│   └── development-guide.md            # Development setup guide
│
├── _bmad/                              # BMAD Method configuration
│
├── pubspec.yaml                        # Dart/Flutter dependencies
├── pubspec.lock                        # Locked dependency versions
├── analysis_options.yaml               # Dart linting rules
├── CLAUDE.md                           # AI assistant guidelines
├── README.md                           # Project README
└── kegeltracker.iml                    # IntelliJ module file
```

---

## Critical Folders

### `lib/` — Application Source
The entire application logic lives in 6 Dart files organized into two subdirectories:

| Folder | Purpose | File Count |
|---|---|---|
| `lib/models/` | Immutable domain data classes | 2 files |
| `lib/screens/` | StatefulWidget UI screens | 3 files |
| `lib/main.dart` | App entry point and configuration | 1 file |

**Total:** 6 source files (~370 lines of Dart code)

### `test/` — Tests
Currently empty. Test infrastructure is planned for v1.1.

### Platform Directories
Standard Flutter platform directories (`android/`, `ios/`, `web/`, `windows/`, `linux/`, `macos/`) contain auto-generated platform configuration. No custom native code has been added.

---

## Entry Points

| Entry Point | File | Description |
|---|---|---|
| **App Main** | `lib/main.dart` | `void main() => runApp(KegelTrackerApp())` |
| **Home Route** | `lib/screens/home_screen.dart` | Route `/` — initial screen |
| **New Training Route** | `lib/screens/new_training_screen.dart` | Route `/new` — training creation |

---

## File Size Overview

| File | Lines | Purpose |
|---|---|---|
| `main.dart` | 44 | App config, theme, routes |
| `home_screen.dart` | 114 | Training list + navigation |
| `new_training_screen.dart` | 251 | Training form with validation |
| `training_detail_screen.dart` | 119 | Detail view + _SerieRow widget |
| `training.dart` | 24 | Training entity |
| `serie.dart` | 8 | Serie value object |
| **Total** | **560** | |
