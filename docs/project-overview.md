# Project Overview
## KegelTracker

**Type:** Mobile Application (Flutter)
**Version:** 1.0.0 (MVP)
**Status:** Active Development
**Last Updated:** 2026-02-28

---

## Executive Summary

KegelTracker is a Flutter-based mobile application for tracking and analyzing 9-pin bowling (Kegeln) training sessions. It enables bowlers to systematically document their performance by recording series data (Volle/Abraeumen) and automatically calculating averages. The app targets German-speaking recreational to semi-competitive bowlers aged 18-65.

The current release (v1.0.0) is an MVP with core training capture functionality but no data persistence — all data is held in memory and lost when the app closes. Persistence via SQLite/Hive is planned for v1.1.

---

## Technology Stack Summary

| Category | Technology | Version |
|---|---|---|
| Framework | Flutter | >= 3.9.2 |
| Language | Dart | >= 3.9.2 |
| UI System | Material Design 3 | Built-in |
| State Management | StatefulWidget / setState | Built-in |
| Navigation | Named Routes + MaterialPageRoute | Built-in |
| ID Generation | uuid | ^4.5.1 |
| Icons | cupertino_icons | ^1.0.8 |
| Linting | flutter_lints | ^5.0.0 |

---

## Architecture Classification

- **Repository Type:** Monolith (single cohesive codebase)
- **Architecture Pattern:** Simple MVC / Screen-based
  - `models/` — Pure immutable data classes with computed getters
  - `screens/` — UI + local state (StatefulWidget with setState)
  - `main.dart` — App configuration, theming, routing
- **Entry Point:** `lib/main.dart`
- **Theme:** Material 3, seed color `Colors.green`, system-based light/dark mode

---

## Key Features (v1.0.0)

1. **Training Management** — Create new training sessions with date, location, notes
2. **Series Capture** — Up to 4 series per training (Volle + Abraeumen)
3. **Automatic Calculations** — Total per series, average per training
4. **Training List** — Chronological overview with key metrics
5. **Detail View** — Full breakdown of all series
6. **Material Design 3** — Modern UI with automatic light/dark mode
7. **German Localization** — DD.MM.YYYY format, German labels and terminology

---

## Known Limitations

- No data persistence (in-memory only)
- No edit/delete functionality
- No advanced statistics or charts
- No search/filter capabilities
- No export functionality
- Mock data hardcoded on app start (2 demo trainings)

---

## Planned Evolution (Roadmap)

| Phase | Version | Target | Key Features |
|---|---|---|---|
| Foundation | v1.1.0 | Q2 2026 | SQLite/Hive, edit/delete, unit tests |
| Enhancement | v1.2.0 | Q3 2026 | Statistics dashboard, charts, search/filter |
| Expansion | v2.0.0 | Q4 2026 | Firebase cloud sync, export (CSV/PDF) |
| Premium | v2.5.0 | Q1 2027 | Premium features, AI suggestions, team management |

---

## Documentation Links

- [Project Documentation Index](./index.md)
- [Product Requirements Document](./prd.md)
- [Architecture](./ARCHITECTURE.md)
- [Source Tree Analysis](./source-tree-analysis.md)
- [Component Inventory](./component-inventory.md)
- [Data Models](./data-models.md)
- [Development Guide](./development-guide.md)
- [Contributing Guide](./CONTRIBUTING.md)
- [Changelog](./CHANGELOG.md)
