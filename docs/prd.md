# Product Requirements Document (PRD)
## KegelTracker

**Version:** 1.0.0
**Datum:** 28.02.2026
**Status:** MVP / Prototyp
**Plattformen:** iOS, Android

---

## 1. Produktübersicht

### 1.1 Vision
KegelTracker ist eine mobile Anwendung zur Erfassung und Analyse von Kegel-Trainingseinheiten (9-pin-bowling). Die App ermöglicht es Kegelspielern, ihre Leistung systematisch zu dokumentieren und auszuwerten.

### 1.2 Produktziele
- **Einfache Erfassung** von Trainingsdaten direkt beim/nach dem Training
- **Übersichtliche Darstellung** der Trainingshistorie
- **Automatische Berechnung** von Durchschnittswerten
- **Technische Notizen** zur Verbesserung der Wurftechnik

### 1.3 Zielgruppe
- Hobbyspieler und ambitionierte Freizeitsportler im Kegelsport
- Deutschsprachige Nutzer
- Personen, die ihre Trainingsleistung systematisch verbessern möchten
- Altersgruppe: 18-65 Jahre

---

## 2. Funktionale Anforderungen

### 2.1 Core Features (Implementiert)

#### F1: Trainingsverwaltung
**Priorität:** Hoch
**Status:** ✅ Implementiert

- Benutzer können neue Trainingseinheiten anlegen
- Jedes Training enthält:
  - Datum (Pflichtfeld)
  - Ort/Location (Optional)
  - 1-4 Serien mit Messwerten
  - Notizen (Optional)
- Trainings werden automatisch mit UUID versehen
- Chronologische Sortierung (neueste zuerst)

#### F2: Serienerfassung
**Priorität:** Hoch
**Status:** ✅ Implementiert

- Pro Training können bis zu 4 Serien erfasst werden
- Jede Serie erfasst:
  - **Volle:** Anzahl der Würfe mit vollen Kegeln
  - **Abräumen:** Anzahl der erfolgreich abgeräumten Kegel
- Automatische Berechnung der Summe (Gesamt = Volle + Abräumen)
- Validierung: Nur numerische Eingaben erlaubt

#### F3: Statistiken & Berechnungen
**Priorität:** Hoch
**Status:** ✅ Implementiert

- Automatische Berechnung des Durchschnitts über alle Serien
- Anzeige der Einzelwerte pro Serie
- Anzeige der Gesamtwerte in der Übersicht
- Format: "Schnitt: XXX.X Holz"

#### F4: Trainingsdetails
**Priorität:** Mittel
**Status:** ✅ Implementiert

- Detailansicht für jedes Training
- Aufschlüsselung aller Serien mit Einzelwerten
- Anzeige von Datum, Ort und Notizen
- Durchschnittsberechnung prominent dargestellt

### 2.2 Features in Planung (Nicht implementiert)

#### F5: Datenpersistenz
**Priorität:** Kritisch
**Status:** ❌ Nicht implementiert

- **Anforderung:** Trainings müssen dauerhaft gespeichert werden
- **Technologie-Optionen:**
  - SQLite (lokal)
  - Hive (NoSQL lokal)
  - Firebase Firestore (Cloud)
  - SharedPreferences (kleine Datenmengen)
- **Acceptance Criteria:**
  - Daten bleiben nach App-Neustart erhalten
  - Import/Export-Funktion für Backups
  - Keine Datenverluste bei App-Updates

#### F6: Bearbeiten & Löschen
**Priorität:** Hoch
**Status:** ❌ Nicht implementiert

- Trainings nachträglich bearbeiten können
- Trainings löschen mit Sicherheitsabfrage
- Versionshistorie bei Bearbeitungen

#### F7: Erweiterte Statistiken
**Priorität:** Mittel
**Status:** ❌ Nicht implementiert

- Dashboard mit Performance-Trends
- Grafische Darstellung (Line-Charts, Bar-Charts)
- Vergleich zwischen Trainingsperioden
- Best/Worst Performance Highlights
- Fortschrittsanzeige über Zeit

#### F8: Suche & Filterung
**Priorität:** Mittel
**Status:** ❌ Nicht implementiert

- Suche nach Datum, Ort, Notizen
- Filter nach Zeitraum (Woche, Monat, Jahr)
- Sortierung (Datum, Durchschnitt, Ort)

#### F9: Export & Sharing
**Priorität:** Niedrig
**Status:** ❌ Nicht implementiert

- Export als CSV/Excel
- PDF-Berichte generieren
- Social Sharing (optional)
- Screenshot-Funktion

#### F10: Multi-User Support
**Priorität:** Niedrig
**Status:** ❌ Nicht implementiert

- Mehrere Nutzerprofile in einer App
- Cloud-Sync über Accounts
- Authentifizierung (Firebase Auth, OAuth)

---

## 3. Technische Architektur

### 3.1 Tech Stack

| Komponente | Technologie | Version |
|------------|-------------|---------|
| Framework | Flutter | 3.9.2+ |
| Sprache | Dart | 3.9.2+ |
| UI Framework | Material Design 3 | ✓ |
| State Management | StatefulWidget (lokal) | Built-in |
| Routing | Named Routes | Built-in |
| ID-Generierung | uuid | 4.5.1 |

### 3.2 Projektstruktur

```
kegeltracker/
├── lib/
│   ├── main.dart                 # App-Einstiegspunkt & Theme-Setup
│   ├── models/
│   │   ├── training.dart         # Training-Datenmodell
│   │   └── serie.dart            # Serie-Datenmodell
│   └── screens/
│       ├── home_screen.dart      # Hauptbildschirm (Liste)
│       ├── new_training_screen.dart   # Neues Training anlegen
│       └── training_detail_screen.dart # Detailansicht
├── android/                      # Android-Konfiguration
├── ios/                          # iOS-Konfiguration
├── pubspec.yaml                  # Dependencies
└── analysis_options.yaml         # Linting-Regeln
```

### 3.3 Datenmodell

#### Training
```dart
class Training {
  final String id;              // UUID (Primärschlüssel)
  final DateTime date;          // Trainingsdatum
  final String? location;       // Ort (Optional)
  final List<Serie> serien;     // 1-4 Serien
  final String? notes;          // Notizen (Optional)

  double? get average;          // Berechneter Durchschnitt
}
```

#### Serie
```dart
class Serie {
  final int volle;        // Anzahl Volle
  final int abraeumen;    // Anzahl Abräumen

  int get gesamt;         // volle + abraeumen
}
```

### 3.4 State Management

**Aktueller Ansatz:**
- Lokaler State in StatefulWidget
- Manuelle setState()-Aufrufe
- Keine globale State-Verwaltung

**Empfehlung für Skalierung:**
- **Provider** (einfach, Flutter-Standard)
- **Riverpod** (moderner, typsicher)
- **Bloc** (komplex, aber testbar)

### 3.5 Navigation

**Routen:**
- `/` → HomeScreen (Startbildschirm)
- `/new` → NewTrainingScreen
- TrainingDetailScreen via MaterialPageRoute (nicht benannt)

**Navigationsfluss:**
1. HomeScreen → FAB → NewTrainingScreen
2. NewTrainingScreen → Save → Pop mit Training-Objekt → HomeScreen
3. HomeScreen → Tap Training → TrainingDetailScreen

---

## 4. User Interface & Design

### 4.1 Design-System

**Theme:**
- Material Design 3
- Seed Color: `Colors.green`
- Light & Dark Mode Support (automatisch basierend auf System)
- Deutsche Beschriftungen

**Typografie:**
- Standard Material 3 Typography
- Keine Custom Fonts

**Icons:**
- Material Icons (cupertino_icons für iOS)
- Verwendete Icons: add, chevron_right, event, calendar_today, check

### 4.2 Screens

#### Screen 1: Home Screen
**Zweck:** Übersicht aller Trainings

**Komponenten:**
- AppBar: "Meine Trainings"
- ListView: Training-Cards
  - Datum (DD.MM.YYYY)
  - Ort (falls vorhanden)
  - Serien-Totals (z.B. "128 / 131 / 126")
  - Durchschnitt (z.B. "Schnitt: 128.3 Holz")
- FloatingActionButton: "Neues Training"
- Empty State: Platzhalter bei keinen Daten

**Interaktionen:**
- Tap auf Training → Detailansicht
- Tap auf FAB → Neues Training anlegen

#### Screen 2: New Training Screen
**Zweck:** Neues Training erfassen

**Formularfelder:**
1. Datum (DatePicker, Pflicht)
2. Ort (TextField, Optional)
3. Serie 1-4 (je 2 Felder: Volle + Abräumen, Optional)
4. Notizen (TextArea, Multiline, Optional)

**Validierung:**
- Numerische Eingaben für Volle/Abräumen
- Leere Serien werden übersprungen
- Mindestens 1 Serie muss ausgefüllt sein

**Aktionen:**
- Speichern (AppBar-Button + unterer Button)
- Abbrechen (Back-Button)

#### Screen 3: Training Detail Screen
**Zweck:** Vollständige Trainingsdetails

**Anzeige:**
- Header: Datum, Ort, Event-Icon
- Serien-Aufschlüsselung:
  - S1: Volle / Abräumen = Gesamt
  - S2: ...
  - S3: ...
  - S4: ...
- Durchschnitt prominent
- Notizen-Sektion (falls vorhanden)

---

## 5. Use Cases & User Stories

### UC1: Neues Training erfassen
**Actor:** Kegler
**Precondition:** App ist geöffnet
**Trigger:** Benutzer möchte ein Training dokumentieren

**Main Flow:**
1. Benutzer öffnet HomeScreen
2. Benutzer tippt auf FAB "Neues Training"
3. System öffnet NewTrainingScreen mit heutigem Datum
4. Benutzer gibt Ort ein (z.B. "Sportpark West")
5. Benutzer gibt Werte für 3 Serien ein:
   - S1: Volle=25, Abräumen=103 → Gesamt=128
   - S2: Volle=28, Abräumen=103 → Gesamt=131
   - S3: Volle=23, Abräumen=103 → Gesamt=126
6. Benutzer gibt Notiz ein: "Stand verbessert, Armführung noch etwas unsicher"
7. Benutzer tippt "Speichern"
8. System erstellt Training-Objekt mit UUID
9. System kehrt zu HomeScreen zurück
10. System zeigt neues Training an erster Stelle

**Postcondition:** Training ist in der Liste sichtbar

---

### UC2: Trainingshistorie ansehen
**Actor:** Kegler
**Precondition:** Mindestens 1 Training erfasst
**Trigger:** Benutzer möchte vergangene Trainings ansehen

**Main Flow:**
1. Benutzer öffnet App
2. System zeigt HomeScreen mit Liste der Trainings
3. Benutzer scrollt durch Liste
4. System zeigt für jedes Training:
   - Datum
   - Ort
   - Serien-Summen
   - Durchschnitt

**Postcondition:** Benutzer hat Überblick über Trainingshistorie

---

### UC3: Training-Details einsehen
**Actor:** Kegler
**Precondition:** Training existiert in der Liste
**Trigger:** Benutzer möchte Details zu einem Training sehen

**Main Flow:**
1. Benutzer tippt auf ein Training in der Liste
2. System öffnet TrainingDetailScreen
3. System zeigt:
   - Datum und Ort
   - Breakdown aller Serien (Volle, Abräumen, Gesamt)
   - Durchschnitt
   - Notizen
4. Benutzer liest die Informationen
5. Benutzer tippt "Zurück"
6. System kehrt zu HomeScreen zurück

**Postcondition:** Benutzer hat detaillierte Informationen erhalten

---

## 6. Nicht-funktionale Anforderungen

### 6.1 Performance
- **NFR-P1:** App startet in unter 3 Sekunden
- **NFR-P2:** Bildschirmwechsel erfolgen in unter 300ms
- **NFR-P3:** Formular-Eingaben reagieren in Echtzeit (< 100ms)

### 6.2 Usability
- **NFR-U1:** Intuitive Bedienung ohne Tutorial
- **NFR-U2:** Eingabe eines Trainings in unter 2 Minuten
- **NFR-U3:** Deutsche Sprache, kulturell angepasst (DD.MM.YYYY)
- **NFR-U4:** Barrierefreiheit (Accessibility) für Screenreader

### 6.3 Zuverlässigkeit
- **NFR-R1:** Keine Datenverluste bei App-Abstürzen (→ erfordert Persistenz)
- **NFR-R2:** Validierung verhindert fehlerhafte Dateneingabe
- **NFR-R3:** Fehlerbehandlung bei ungültigen Eingaben

### 6.4 Wartbarkeit
- **NFR-M1:** Klare Code-Struktur (Models, Screens getrennt)
- **NFR-M2:** Linting-Regeln (flutter_lints)
- **NFR-M3:** Kommentierte Businesslogik
- **NFR-M4:** Unit-Tests für Berechnungen (geplant)

### 6.5 Portabilität
- **NFR-PO1:** Lauffähig auf iOS 12+ und Android 5.0+
- **NFR-PO2:** Responsive Design für verschiedene Bildschirmgrößen
- **NFR-PO3:** Dark Mode & Light Mode Support

---

## 7. Einschränkungen & Bekannte Limitierungen

### 7.1 Aktuelle Einschränkungen (v1.0.0)

#### Kritisch
- ❌ **Keine Datenpersistenz:** Alle Daten gehen beim App-Schließen verloren
- ❌ **Keine Bearbeitungsfunktion:** Trainings können nicht nachträglich geändert werden
- ❌ **Keine Löschfunktion:** Fehlerhafte Trainings können nicht entfernt werden

#### Hoch
- ❌ **Nur Mock-Daten:** Beim ersten Start sind 2 Demo-Trainings vorhanden (hardcoded)
- ❌ **Keine Offline-Speicherung:** Cloud-Sync nicht verfügbar
- ❌ **Kein Backup/Restore:** Datenverlust bei Deinstallation

#### Mittel
- ❌ **Keine erweiterten Statistiken:** Keine Trend-Analysen oder Grafiken
- ❌ **Keine Suche/Filter:** Schwierig bei vielen Trainings
- ❌ **Keine Mehrsprachigkeit:** Nur Deutsch
- ❌ **Keine Export-Funktion:** Daten können nicht exportiert werden

#### Niedrig
- ❌ **Keine Tests:** Unit-Tests und Integration-Tests fehlen
- ❌ **Keine Animationen:** UI wirkt statisch
- ❌ **Keine Push-Benachrichtigungen:** Keine Erinnerungen an Trainings

### 7.2 Technische Schulden
- State Management: Sollte auf Provider/Riverpod migriert werden
- Routing: Inkonsistente Nutzung von Named Routes
- Validation: Fehlt teilweise bei Formularen
- Error Handling: Keine globale Fehlerbehandlung

---

## 8. Roadmap & Zukünftige Features

### Phase 1: Foundation (v1.1.0) - Q2 2026
**Ziel:** Produktionsreife Basis-App

- [ ] SQLite/Hive-Integration für Datenpersistenz
- [ ] Bearbeiten & Löschen von Trainings
- [ ] Unit-Tests für Berechnungslogik
- [ ] Integration-Tests für User Flows
- [ ] Fehlerbehandlung & Logging

**Erfolgskriterien:**
- Keine Datenverluste
- 80% Code Coverage bei Tests
- < 5 Bugs im Beta-Testing

---

### Phase 2: Enhancement (v1.2.0) - Q3 2026
**Ziel:** Verbesserte User Experience

- [ ] Erweiterte Statistik-Ansicht
- [ ] Grafische Darstellung (Charts)
- [ ] Suche & Filterung
- [ ] Performance-Optimierungen
- [ ] Animationen & Transitions

**Erfolgskriterien:**
- User Retention > 60% nach 30 Tagen
- App-Store-Rating > 4.2 Sterne
- Durchschnittliche Session-Dauer > 3 Minuten

---

### Phase 3: Expansion (v2.0.0) - Q4 2026
**Ziel:** Cloud-Features & Social

- [ ] Firebase-Integration
- [ ] Cloud-Backup & Sync
- [ ] Multi-Device-Support
- [ ] Export-Funktionen (CSV, PDF)
- [ ] Teilen von Erfolgen (Social Sharing)
- [ ] In-App-Tipps & Tutorials

**Erfolgskriterien:**
- 1.000+ aktive Nutzer
- Cloud-Sync-Erfolgsrate > 95%
- Export-Feature-Nutzung > 20% der User

---

### Phase 4: Premium (v2.5.0) - Q1 2027
**Ziel:** Monetarisierung & Advanced Features

- [ ] Premium-Account mit erweiterten Features
- [ ] Trainingsplan-Vorschläge (KI-basiert)
- [ ] Video-Analyse-Integration
- [ ] Wettkampfmodus
- [ ] Team-Management (Vereine)
- [ ] Coach-Dashboard

**Erfolgskriterien:**
- 10% Conversion zu Premium
- ARR > 10.000 EUR
- NPS > 50

---

## 9. Metriken & Erfolgsmessung

### 9.1 Business Metrics
- **Downloads:** Anzahl App-Installationen
- **DAU/MAU:** Daily/Monthly Active Users
- **Retention:** 7-Tage, 30-Tage Retention-Rate
- **Session-Länge:** Durchschnittliche Nutzungsdauer pro Session
- **Training-Frequency:** Durchschnittliche Trainings pro Nutzer/Woche

### 9.2 Technical Metrics
- **Crash-Free Rate:** > 99%
- **App-Startup-Time:** < 3 Sekunden
- **API-Response-Time:** < 500ms (wenn Backend implementiert)
- **Battery Drain:** < 2% pro Stunde aktiver Nutzung

### 9.3 User Experience Metrics
- **NPS (Net Promoter Score):** Ziel > 40
- **App-Store-Rating:** Ziel > 4.5 Sterne
- **Customer Support Tickets:** < 5% der User
- **Feature-Adoption-Rate:** > 70% für neue Features

---

## 10. Anhänge

### 10.1 Glossar

| Begriff | Definition |
|---------|------------|
| **Volle** | Anzahl der Würfe, bei denen alle Kegel auf einmal getroffen werden |
| **Abräumen** | Anzahl der Würfe, bei denen die restlichen Kegel erfolgreich abgeräumt werden |
| **Serie** | Eine Runde/Durchgang beim Kegeltraining (typisch 1-4 Serien pro Training) |
| **Gesamt** | Summe aus Volle + Abräumen für eine Serie |
| **Schnitt** | Durchschnitt aller Gesamt-Werte über alle Serien eines Trainings |
| **Holz** | Umgangssprachliche Bezeichnung für Kegel (z.B. "128 Holz") |

### 10.2 Referenzen
- [Flutter Documentation](https://docs.flutter.dev)
- [Material Design 3](https://m3.material.io)
- [Dart Language](https://dart.dev)

### 10.3 Änderungshistorie

| Version | Datum | Autor | Änderungen |
|---------|-------|-------|------------|
| 1.0.0 | 28.02.2026 | Claude | Initiale PRD-Erstellung basierend auf Codebase-Analyse |

---

## 11. Approval & Sign-off

**Erstellt von:** Claude (Automated Analysis)
**Review benötigt von:**
- [ ] Product Owner
- [ ] Tech Lead
- [ ] UX Designer
- [ ] QA Lead

**Status:** ✅ Draft | ⏳ Review | ❌ Approved

---

**Ende des Dokuments**
