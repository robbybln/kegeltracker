# Component Inventory
## KegelTracker

**Generated:** 2026-02-28
**Scan Level:** Deep

---

## Summary

| Category | Count |
|---|---|
| Full Screens | 3 |
| Reusable Widgets | 1 |
| Total Components | 4 |

---

## Screens

### 1. HomeScreen

**File:** `lib/screens/home_screen.dart`
**Type:** `StatefulWidget`
**Route:** `/` (initial route)

**Purpose:** Main training list view and navigation hub.

**State:**
- `_trainings` — `List<Training>` with 2 hardcoded demo entries

**UI Elements:**
- `AppBar` — Title: "Meine Trainings"
- `ListView.separated` — Training list with dividers
- `ListTile` — Per-training row showing date, location, series totals, average
- `FloatingActionButton.extended` — "Neues Training" button
- Empty state `Center(Text(...))` when no trainings exist

**Navigation:**
- FAB tap → pushes `NewTrainingScreen`, receives `Training` result
- ListTile tap → pushes `TrainingDetailScreen` with training parameter

**Helper Methods:**
- `_formatDate(DateTime)` — formats to DD.MM.YYYY
- `_openNewTraining()` — navigates to new training form, handles result
- `_openDetail(Training)` — navigates to detail screen

---

### 2. NewTrainingScreen

**File:** `lib/screens/new_training_screen.dart`
**Type:** `StatefulWidget`
**Route:** `/new`

**Purpose:** Form to create a new training entry.

**State:**
- `_date` — `DateTime` (default: today)
- `_locationController` — `TextEditingController`
- `_notesController` — `TextEditingController`
- 8 `TextEditingController`s for 4 series (volle + abraeumen each)
- `_formKey` — `GlobalKey<FormState>`

**UI Elements:**
- `AppBar` — Title: "Neues Training", check icon for save
- Date row with `TextButton.icon` for date picker
- Location `TextFormField` (optional, `OutlineInputBorder`)
- "Serien" section header
- 4x `_buildSerieRow()` — paired volle/abraeumen fields (S1-S4)
- Notes `TextFormField` (multiline, 4 lines)
- `FilledButton.icon` — "Speichern" at bottom

**Validation:**
- Numeric-only validation on series fields
- Empty series are skipped (not required)
- Form validation via `_formKey.currentState?.validate()`

**Actions:**
- Save → creates `Training` with UUID, pops with result
- Date picker → `showDatePicker` dialog

**Helper Methods:**
- `_formatDate(DateTime)` — DD.MM.YYYY format
- `_pickDate()` — shows date picker dialog
- `_serieFrom(String, String)` — parses text inputs into `Serie?`
- `_save()` — validates form, builds Training, navigates back
- `_buildSerieRow(label, volleCtrl, abrCtrl)` — builds a series input row

**Lifecycle:**
- `dispose()` — disposes all 10 TextEditingControllers

---

### 3. TrainingDetailScreen

**File:** `lib/screens/training_detail_screen.dart`
**Type:** `StatelessWidget`
**Route:** Direct push (not named)

**Purpose:** Read-only detail view of a training session.

**Parameters:**
- `training` — `Training` (required)

**UI Elements:**
- `AppBar` — Title: "Training"
- Header `ListTile` with `CircleAvatar` (event icon), date, location
- `Divider` separators
- "Serien" section with `_SerieRow` widgets
- Average display: "Schnitt: XXX.X Holz"
- "Notizen" section with training notes

**Helper Methods:**
- `_formatDate(DateTime)` — DD.MM.YYYY format

---

## Reusable Widgets

### _SerieRow

**File:** `lib/screens/training_detail_screen.dart` (private, co-located)
**Type:** `StatelessWidget`
**Visibility:** Private (file-scoped)

**Purpose:** Displays a single series row in the detail view.

**Parameters:**
- `index` — `int` (series number, 1-based)
- `serie` — `Serie`

**Renders:**
```
S1: Volle 92  Abr. 36  Gesamt 128
```

---

## Design System Elements

### Theme
- Material Design 3 (`useMaterial3: true`)
- Seed Color: `Colors.green`
- Auto light/dark mode via `ThemeMode.system`
- Colors accessed via `Theme.of(context).colorScheme`

### Common Patterns
- `const` constructors used throughout
- `OutlineInputBorder` for all text fields
- `SizedBox` for consistent spacing (8, 12, 16, 24, 32)
- `Scaffold` + `AppBar` pattern on every screen
- German labels on all user-facing text

### Input Components Used
- `TextFormField` with `OutlineInputBorder`
- `showDatePicker` for date selection
- `FilledButton.icon` for primary action
- `TextButton.icon` for secondary actions
- `IconButton` in AppBar
- `FloatingActionButton.extended`

### Display Components Used
- `ListView` / `ListView.separated`
- `ListTile` for list items and headers
- `CircleAvatar` for icons
- `Divider` for section separation
- `Row` for horizontal layouts

---

## Component Dependencies

```
HomeScreen
├── imports: Training, Serie, Uuid
├── imports: NewTrainingScreen (navigation)
└── imports: TrainingDetailScreen (navigation)

NewTrainingScreen
├── imports: Training, Serie, Uuid
└── creates: Training (returned via Navigator.pop)

TrainingDetailScreen
├── imports: Training, Serie
└── contains: _SerieRow (private widget)
```
