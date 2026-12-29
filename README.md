# STUDIA

**STUDIA** is a cross-platform study workspace designed for Windows, macOS, Linux, Android, iOS and the web.

The goal is to bring subjects, explanations, problem solving, notes, assignments, exam preparation and study progress into one coherent application.

## Technology

- Flutter / Dart — shared adaptive application UI.
- C++20 — portable compute core for performance-sensitive algorithms.
- SQLite — planned primary local database.
- Provider-neutral AI gateway — planned AI integrations.
- Platform secure storage — planned credential protection.

## Current status

**Foundation 0.1.0 — early development.**

The current app shell includes:
- Responsive desktop and mobile navigation.
- Subject catalogue.
- Solver screen scaffold (AI execution is not connected yet).
- Planner and notes with local on-device persistence.
- Initial C++20 core library.
- CI workflow for Dart analysis/tests and C++ compilation.

This is not a production release. AI solving, OCR, synchronization, SQLite migrations, installers and mobile store packages are not implemented yet.

## Run locally

Install the Flutter stable SDK, then generate the native runner projects once:

```bash
flutter create --platforms=android,ios,windows,linux,macos,web .
flutter pub get
flutter run
```

The generated platform folders contain the standard Flutter launchers; keep project-specific native changes small and documented.

Build for a supported target after enabling that platform in your Flutter installation:

```bash
flutter build windows
flutter build linux
flutter build macos
flutter build apk
flutter build ios
flutter build web
```

Some targets require their native toolchains (Visual Studio on Windows, Xcode on macOS, Android SDK for Android).

## Native core

```bash
cmake -S native/core -B build/native
cmake --build build/native --config Release
```

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) for boundaries and implementation status.
