# Project Documentation Index
## KegelTracker

**Generated:** 2026-02-28
**Scan Level:** Deep
**Workflow Version:** 1.2.0

---

## Project Overview

- **Type:** Monolith (single cohesive Flutter mobile application)
- **Primary Language:** Dart
- **Framework:** Flutter >= 3.9.2
- **Architecture:** Simple MVC / Screen-based (Models + Screens + Entry Point)
- **Version:** 1.0.0 (MVP)

### Quick Reference

- **Tech Stack:** Flutter 3.9.2+ / Dart 3.9.2+ / Material Design 3
- **Entry Point:** `lib/main.dart`
- **Architecture Pattern:** StatefulWidget with setState(), immutable models
- **Theme:** Material 3, seed `Colors.green`, system light/dark mode
- **Source Files:** 6 Dart files (~560 lines)
- **Dependencies:** uuid, cupertino_icons

---

## Generated Documentation

- [Project Overview](./project-overview.md) — Executive summary, tech stack, architecture classification
- [Architecture](./ARCHITECTURE.md) — Technical architecture decisions, data model, state management, navigation
- [Source Tree Analysis](./source-tree-analysis.md) — Annotated directory tree, critical folders, entry points
- [Component Inventory](./component-inventory.md) — UI screens and reusable widgets catalog
- [Data Models](./data-models.md) — Training and Serie entities, relationships, domain glossary
- [Development Guide](./development-guide.md) — Setup, build, test, and common development tasks

---

## Existing Documentation

- [Product Requirements Document (PRD)](./prd.md) — Full feature specifications, use cases, roadmap, NFRs
- [Contributing Guide](./CONTRIBUTING.md) — Code conventions, git workflow, PR process, testing guidelines
- [Changelog](./CHANGELOG.md) — Version history (currently v1.0.0)
- [README](../README.md) — Project overview, quick start, screenshots placeholder
- [CLAUDE.md](../CLAUDE.md) — AI assistant guidelines, code style, do's and don'ts

---

## Getting Started

1. **Prerequisites:** Flutter SDK >= 3.9.2, Dart >= 3.9.2
2. **Install dependencies:** `flutter pub get`
3. **Run the app:** `flutter run` (or `flutter run -d chrome` for web)
4. **Code quality:** `flutter format . && flutter analyze`

For detailed setup instructions, see the [Development Guide](./development-guide.md).

---

## Architecture at a Glance

```
lib/
├── main.dart           # App config, theme (Material 3 green), routes
├── models/
│   ├── serie.dart      # Serie(volle, abraeumen) → gesamt
│   └── training.dart   # Training(id, date, location, serien, notes) → average
└── screens/
    ├── home_screen.dart           # ListView of trainings, FAB to add new
    ├── new_training_screen.dart   # Form: date, location, 4x series, notes
    └── training_detail_screen.dart # Detail view with _SerieRow widget
```

**Navigation Flow:**
```
HomeScreen (/) ──[FAB]──→ NewTrainingScreen (/new) ──[Save]──→ pop(Training)
      │
      └──[Tap]──→ TrainingDetailScreen (push with param)
```

**Data Flow:** User input → Form validation → Training object → Navigator.pop → setState → ListView rebuild
