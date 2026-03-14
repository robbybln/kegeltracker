# Data Models
## KegelTracker

**Generated:** 2026-02-28
**Storage:** In-Memory only (v1.0.0) — SQLite/Hive planned for v1.1

---

## Entity Relationship Diagram

```
Training (1) ──────── (0..4) Serie
    │                          │
    ├─ id: String (UUID)       ├─ volle: int
    ├─ date: DateTime          ├─ abraeumen: int
    ├─ location: String?       └─ gesamt: int (computed)
    ├─ serien: List<Serie>
    ├─ notes: String?
    └─ average: double? (computed)
```

---

## Training Entity

**File:** `lib/models/training.dart`
**Type:** Mutable class (note: `const` constructor not used due to mutable `List<Serie>`)

### Fields

| Field | Type | Required | Description |
|---|---|---|---|
| `id` | `String` | Yes | UUID v4, unique identifier |
| `date` | `DateTime` | Yes | Training date |
| `location` | `String?` | No | Training venue / lane |
| `serien` | `List<Serie>` | Yes (default: `[]`) | 0-4 series per training |
| `notes` | `String?` | No | Free-text technical notes |

### Computed Properties

| Property | Type | Logic |
|---|---|---|
| `average` | `double?` | `null` if no series; otherwise sum of all `serie.gesamt` / count of series |

### Code

```dart
class Training {
  final String id;
  final DateTime date;
  final String? location;
  final List<Serie> serien;
  final String? notes;

  Training({
    required this.id,
    required this.date,
    this.location,
    this.serien = const [],
    this.notes,
  });

  double? get average {
    if (serien.isEmpty) return null;
    final sum = serien.fold<int>(0, (acc, s) => acc + s.gesamt);
    return sum / serien.length;
  }
}
```

### Invariants
- `id` must be a valid UUID v4 string
- `serien` can contain 0-4 elements
- `average` returns `null` when `serien` is empty

---

## Serie Value Object

**File:** `lib/models/serie.dart`
**Type:** Immutable class with `const` constructor

### Fields

| Field | Type | Required | Description |
|---|---|---|---|
| `volle` | `int` | Yes | Number of "Volle" (strikes — all pins knocked down at once) |
| `abraeumen` | `int` | Yes | Number of "Abraeumen" (spares — remaining pins cleared) |

### Computed Properties

| Property | Type | Logic |
|---|---|---|
| `gesamt` | `int` | `volle + abraeumen` (total score for the series) |

### Code

```dart
class Serie {
  final int volle;
  final int abraeumen;

  const Serie({required this.volle, required this.abraeumen});

  int get gesamt => volle + abraeumen;
}
```

### Invariants
- `volle >= 0`
- `abraeumen >= 0`
- `gesamt` is always computed, never stored separately

---

## Data Storage (Current)

Training data is currently stored as a `List<Training>` in `_HomeScreenState`:

```dart
final List<Training> _trainings = [
  // 2 hardcoded mock trainings for demo
];
```

**Characteristics:**
- In-memory only — lost on app close
- No serialization/deserialization
- No database schema or migrations
- Mock data initialized on first app start

---

## Future Data Architecture (v1.1)

Planned migration to persistent storage:

| Option | Type | Pros | Cons |
|---|---|---|---|
| SQLite (sqflite) | Relational | Structured queries, familiar SQL | More setup, migrations needed |
| Hive | NoSQL | Fast, simple API, no native deps | Limited query capabilities |

### Planned Schema (SQLite)

```sql
CREATE TABLE trainings (
  id TEXT PRIMARY KEY,
  date TEXT NOT NULL,
  location TEXT,
  notes TEXT
);

CREATE TABLE serien (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  training_id TEXT NOT NULL,
  volle INTEGER NOT NULL,
  abraeumen INTEGER NOT NULL,
  sort_order INTEGER NOT NULL,
  FOREIGN KEY (training_id) REFERENCES trainings(id) ON DELETE CASCADE
);
```

---

## Domain Glossary

| German Term | English | Description |
|---|---|---|
| Volle | Strikes | All pins knocked down in one throw |
| Abraeumen | Spares | Remaining pins successfully cleared |
| Serie | Round/Set | One round of bowling (1-4 per training) |
| Gesamt | Total | Sum of Volle + Abraeumen for a series |
| Schnitt | Average | Mean of all Gesamt values across series |
| Holz | Pins | Colloquial term for pins (e.g., "128 Holz") |
