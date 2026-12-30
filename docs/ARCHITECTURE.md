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
4. **AI gateway** — Flutter client streams SSE from a Cloudflare Worker; Worker calls an OpenAI-compatible Chat Completions endpoint. Provider credentials remain in Worker secrets, never in the app bundle.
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

## Deterministic subject engines (0.8.0)\n\nThe Flutter client includes local calculation engines for linear and quadratic equations, 2×2 linear systems (Cramer's rule), polynomial derivatives and antiderivatives, Ohm's law, and IPv4 CIDR subnet analysis. Engines return structured steps, answers and notes; validate input; and have unit tests. These tools remain deterministic and offline.\n\n## Current preview (0.8 direction)

Implemented:
- Adaptive desktop/mobile navigation around the four product modules.
- Solver request composer with subject and response-mode selection.
- Subject catalogue.
- Searchable starter reference library.
- Local request history with repeat and delete actions.

Not implemented:
- AI gateway client and Worker streaming transport are implemented; live generation still requires Worker deployment and server-side provider configuration.
- Persistent multi-turn conversations and rich Markdown/math rendering.
- Image upload, OCR, camera and PDF parsing.
- Rich structured solution history and favorites.
- SQLite migration, accounts and cloud sync.
- Native signed installers and app-store packages.


## AI request flow

1. Flutter sends the question, selected subject and help mode to `/v1/solve`.
2. The Worker validates request size and required fields, applies configured origin policy, and checks server-side provider configuration.
3. The Worker sends a streaming chat-completion request using `OPENAI_API_KEY` and `STUDIA_MODEL` secrets/variables.
4. Provider deltas are converted to a small STUDIA SSE protocol and rendered incrementally in the solver screen.
5. Provider keys are never returned to the client. Before public launch, configure edge rate limits, usage budgets and authenticated sessions.


## Physics engines — 0.9

`KinematicsEngine`, `NewtonSecondLawEngine`, `WorkEnergyEngine`, and `MomentumEngine` provide deterministic SI-unit calculations. They return the shared `SubjectEngineResult` shape with a formula-oriented solution trace. The subject tools screen routes each physics tool to its dedicated engine; no physics calculation depends on the AI gateway.


## Electrical engineering engines — 1.0

`ElectricalPowerEngine` calculates active DC power from voltage and current. `ResistorNetworkEngine` calculates equivalent resistance for series and parallel networks. `KirchhoffCurrentEngine` checks node current balance using the first Kirchhoff law. Each engine returns `SubjectEngineResult` and is routed through `SubjectToolsScreen`.


## Chemistry engines — 1.1

`ChemistryEngine` parses chemical formulas with element symbols, integer subscripts and nested parentheses, then calculates molar mass using a curated table of common elements. It also calculates amount of substance from mass and molar mass, and solution mass fraction from solute and solution masses. Unsupported elements and invalid formulas are rejected explicitly. All operations return `SubjectEngineResult` and run locally in `SubjectToolsScreen`.


## Subject catalogue expansion — 1.2

`SubjectCatalog` remains the single source of truth for the Subjects workspace: each subject entry supplies a name, topic summary and task taxonomy. The catalogue now includes course-specific entries for higher mathematics, fundamentals of electrical engineering, information technology, hardware architecture, operating systems and environments, engineering computer graphics, professional foreign language, and physical education. The home solver subject selector exposes these disciplines as well. Catalogue tests assert that the curriculum subjects exist and every subject has non-empty topic/task metadata.
