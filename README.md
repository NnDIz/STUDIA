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

This is not a production release. AI solving, OCR, synchronization, SQLite migrations, native installers and App Store / Play Store packages are not implemented yet.

## iPhone installation (PWA)

The `Deploy STUDIA Web App` workflow builds the Flutter web client for GitHub Pages. Once hosting is available, open the deployed URL in **Safari on iPhone**, tap **Share → Add to Home Screen**, enable **Open as Web App** if shown, then tap **Add**. STUDIA will appear on the Home Screen with its own icon.

A private GitHub repository on the free GitHub plan cannot use GitHub Pages. The repository must either be made public (which exposes source code) or deployed to an external host that supports private repositories. Do not change repository visibility without the owner's approval.

The PWA is an installable web app, not a signed native iOS `.ipa`. Native iOS packaging requires Xcode on macOS and Apple signing; TestFlight / App Store distribution has additional Apple account requirements.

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
