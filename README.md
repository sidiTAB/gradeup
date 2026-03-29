# GradeUp

A GPA strategy app for Turkish university students. Built with Flutter.

## Features
- GPA calculator using the Turkish grading scale (AA-FF)
- Rescue Plan: set a target GPA and see what grades you need
- Impact Ranker: see which courses affect your GPA the most
- Works offline, no account needed

## Turkish Grading Scale
AA (4.0), BA (3.5), BB (3.0), CB (2.5), CC (2.0), DC (1.5), DD (1.0), FD (0.5), FF (0.0)

## How to Run

### Local
```
flutter pub get
flutter run
```

### Docker
```
docker build -t gradeup .
docker run gradeup
```

### APK
```
flutter build apk --release
```

The APK will be at `build/app/outputs/flutter-apk/app-release.apk`

## Project Structure
```
lib/
  main.dart              — App entry point, state management
  models/                — Course, GradingScale
  screens/               — All 7 screens
  widgets/               — Reusable UI components
  utils/                 — GPA calculator, storage, constants
  theme/                 — Colors, theme
```

## Tech Stack
- Flutter / Dart
- setState for state management
- SharedPreferences for local storage
- CustomPainter for the GPA ring
- No backend, fully offline
