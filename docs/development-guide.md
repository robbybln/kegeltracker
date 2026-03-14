# Development Guide
## KegelTracker

**Generated:** 2026-02-28

---

## Prerequisites

| Requirement | Version | Notes |
|---|---|---|
| Flutter SDK | >= 3.9.2 | [Install Flutter](https://docs.flutter.dev/get-started/install) |
| Dart SDK | >= 3.9.2 | Bundled with Flutter |
| Android Studio | Latest | For Android emulator + Flutter plugin |
| VS Code | Latest | Alternative IDE with Flutter extension |
| Git | Latest | Version control |
| Xcode | Latest | macOS only, for iOS builds |

---

## Environment Setup

### 1. Install Flutter

Follow the official [Flutter installation guide](https://docs.flutter.dev/get-started/install) for your platform.

### 2. Clone Repository

```bash
git clone <repository-url>
cd kegeltracker
```

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Verify Setup

```bash
flutter doctor
```

---

## Running the App

```bash
# List available devices
flutter devices

# Run on default device
flutter run

# Run on specific platforms
flutter run -d chrome        # Web
flutter run -d windows       # Windows Desktop
flutter run -d <device-id>   # Specific device/emulator
```

### Hot Reload / Hot Restart

- **Hot Reload:** Press `r` in terminal (preserves state)
- **Hot Restart:** Press `R` in terminal (resets state)

---

## Build Commands

```bash
# Android APK (Debug)
flutter build apk --debug

# Android APK (Release)
flutter build apk --release

# iOS (macOS only)
flutter build ios --release

# Windows Desktop
flutter build windows

# Web
flutter build web
```

---

## Code Quality

### Formatting

```bash
# Format all Dart files
flutter format .

# Format specific file
flutter format lib/main.dart
```

### Linting

```bash
# Run static analysis
flutter analyze

# Auto-fix lint issues
dart fix --apply
```

**Linting Configuration:** `analysis_options.yaml` uses `package:flutter_lints/flutter.yaml` recommended rules.

---

## Testing

```bash
# Run all tests
flutter test

# Run specific test file
flutter test test/models/training_test.dart

# Run with coverage
flutter test --coverage

# Generate HTML coverage report (requires lcov)
genhtml coverage/lcov.info -o coverage/html
```

**Current Status:** Test directory exists but is empty. Tests planned for v1.1.

---

## Project Dependencies

### Runtime Dependencies

| Package | Version | Purpose |
|---|---|---|
| `flutter` | SDK | Core framework |
| `cupertino_icons` | ^1.0.8 | iOS-style icons |
| `uuid` | ^4.5.1 | UUID v4 generation for training IDs |

### Dev Dependencies

| Package | Version | Purpose |
|---|---|---|
| `flutter_test` | SDK | Testing framework |
| `flutter_lints` | ^5.0.0 | Recommended lint rules |

### Adding Dependencies

```bash
# Add runtime dependency
flutter pub add <package_name>

# Add dev dependency
flutter pub add --dev <package_name>

# Update dependencies
flutter pub upgrade
```

---

## Common Development Tasks

### Create a New Screen

1. Create file `lib/screens/my_screen.dart`
2. Follow the StatefulWidget pattern from `CLAUDE.md`
3. Add route to `main.dart` if using named routes
4. Use `Theme.of(context).colorScheme` for colors
5. All user-facing text must be in German

### Create a New Model

1. Create file `lib/models/my_model.dart`
2. Use `final` fields (immutable)
3. Use `const` constructor where possible
4. Add computed getters for derived values
5. No business logic beyond simple getters

### Navigation

```dart
// Named route
Navigator.pushNamed(context, '/new');

// Direct push with parameter
Navigator.push(
  context,
  MaterialPageRoute(builder: (ctx) => MyScreen(param: value)),
);

// Return value
Navigator.pop(context, result);
```

---

## Clean Build

```bash
# Clean all build artifacts
flutter clean

# Reinstall dependencies
flutter pub get
```

---

## Environment Variables

No environment variables are currently required. No `.env` files exist.

---

## Contribution Workflow

See [CONTRIBUTING.md](./CONTRIBUTING.md) for full details.

**Quick summary:**
1. Create feature branch from `main`
2. Make changes following code conventions
3. Run `flutter format .` and `flutter analyze`
4. Commit using Conventional Commits format
5. Create Pull Request
