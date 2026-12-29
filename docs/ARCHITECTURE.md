# STUDIA architecture

## Product targets

- Windows 10/11
- macOS
- Linux
- Android
- iOS
- Web (responsive browser client)

## Application layers

1. **Flutter client** — shared adaptive UI and navigation for all targets.
2. **Domain layer** — subjects, topics, assignments, notes, study sessions and solver requests.
3. **Local data** — SQLite is the planned durable database. The first UI foundation currently persists quick notes and tasks using SharedPreferences; this is intentionally temporary and will be migrated.
4. **Native compute** — portable C++20 library for performance-sensitive and reusable algorithms, exposed through a narrow FFI boundary.
5. **AI gateway** — provider-neutral service. API credentials must be stored in platform secure storage, never in source code or browser/local preferences.
6. **Sync service** — authenticated synchronization with conflict handling and offline-first behavior.

## Engineering rules

- Shared business logic must not depend on a specific operating system.
- Platform-specific capabilities live behind adapters.
- Never claim AI, OCR, cloud sync, or file parsing is available until an implementation and integration test exist.
- Validate untrusted files and user input at boundaries.
- Keep secrets out of logs, analytics, crash reports and repository history.
- Use migrations for every persistent schema change.

## Current foundation (0.2.0)

Implemented:
- Flutter app entry point and dark responsive shell.
- Adaptive desktop sidebar / mobile bottom navigation.
- Subject catalogue with live search and subject detail sheets.
- Planner with task creation, editing, completion and deletion.
- Notes with creation, editing and deletion.
- Focus timer with lifecycle-aware countdown, break presets, and persisted session history.
- Local JSON persistence through a repository boundary; legacy 0.1.0 string lists are migrated on first read.
- Overview dashboard with live task/note counts and active task preview.
- Initial standalone C++20 core library with UTF-8 validation utility.

Not implemented yet:
- SQLite domain database and migrations.
- AI provider integration.
- OCR / camera pipeline and document import.
- User accounts and cloud synchronization.
- Production signing, packaging and store releases.
