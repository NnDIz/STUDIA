# STUDIA architecture

## Product definition

STUDIA is a universal study solver and AI learning assistant, not a timetable, habit tracker or focus timer.

It should support:
- STEM: mathematics, physics, chemistry, electrical engineering.
- Computing: programming, algorithms, databases, operating systems and networks.
- Languages and humanities: translation, grammar, writing, history and text analysis.
- Academic deliverables: lab work, practical assignments, reports and exam preparation.

The product must prefer explainable, step-by-step assistance and clearly distinguish generated answers from source material.

## Targets

- Windows 10/11
- macOS
- Linux
- Android
- iOS
- Web / installable PWA

## Product modules

1. **Solver** — central task composer, subject selection, response mode, attachments and AI conversation.
2. **Subjects** — discipline-specific workflows and tools.
3. **Knowledge library** — searchable formulas, definitions, examples and reference notes.
4. **History** — saved requests, solutions, favorites and re-openable conversations.

Planner and focus-timer functionality is outside the core product scope.

## Application layers

1. **Flutter client** — shared adaptive UI for all targets.
2. **Domain layer** — solver request, subject, attachment, solution step, conversation and reference entry.
3. **Local data** — SQLite target for durable history, favorites and offline library. Current preview uses SharedPreferences for a small local request-history store.
4. **AI gateway** — provider-neutral service with model capability metadata, streaming responses, cancellation and safe error handling.
5. **File pipeline** — validated upload, PDF text extraction and OCR/camera adapters. Files must be size/type checked before processing.
6. **Native compute** — portable C++20 only for performance-sensitive deterministic algorithms, behind a narrow FFI boundary.
7. **Sync service** — optional authenticated sync with conflict handling and offline-first behavior.

## Security and quality rules

- Never place provider API keys in Flutter assets, source code, web bundles or SharedPreferences.
- Browser clients must call a protected backend; direct provider secrets in a PWA are not safe.
- Do not claim AI, OCR, PDF parsing, camera import or sync until implemented and tested.
- Treat uploaded files and extracted text as untrusted input.
- Keep secrets out of logs, analytics and crash reports.
- Version persistent schemas and provide migrations.
- Keep core workflows usable on narrow phone screens and with keyboard navigation on desktop.

## Current preview (0.3 direction)

Implemented:
- Adaptive desktop/mobile navigation around the four product modules.
- Solver request composer with subject and response-mode selection.
- Subject catalogue.
- Searchable starter reference library.
- Local request history with repeat and delete actions.

Not implemented:
- AI provider/backend integration and streaming.
- Actual solution rendering and follow-up conversation.
- Image upload, OCR, camera and PDF parsing.
- Rich structured solution history and favorites.
- SQLite migration, accounts and cloud sync.
- Native signed installers and app-store packages.
