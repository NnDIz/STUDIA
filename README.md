# STUDIA

**STUDIA** — универсальный кроссплатформенный ИИ-помощник и решебник для учёбы: Windows, macOS, Linux, Android, iOS и Web.

Цель продукта — помогать разбираться с учебными задачами по разным дисциплинам: от математики и физики до программирования, языков, текстов, лабораторных и подготовки к экзаменам. Главный принцип — объяснять ход решения, а не только выдавать результат.

## Основные разделы

- **Решить** — единое пространство для условия задачи, выбора дисциплины и формата помощи.
- **Импорт** — загрузка фотографий, PDF с текстовым слоем и текстовых файлов с предпросмотром и редактированием.
- **Предметы** — каталог направлений и специализированные инструменты (развивается).
- **Библиотека** — формулы, определения и краткие справочные материалы.
- **История** — локально сохранённые запросы с возможностью повторить или удалить.

## Текущий статус

**STUDIA 2.4.0 — School Learning, Exercise Bank and College Tools.**

Уже реализовано:
- Адаптивная навигация: боковая панель на широких экранах и нижняя панель на телефонах.
- Solver Workspace с расширенным полем задания, счётчиком символов, выбором предмета и режима помощи.
- Визуальная структура ответа: условие, метод и формулы, пошаговое объяснение, проверка и итог.
- Клиент AI Gateway с потоковым выводом ответа и обработкой ошибок.
- Импорт текстовых файлов (TXT, Markdown, CSV, JSON, LOG) с локальным чтением.
- Извлечение текста из PDF на устройстве (до 30 страниц за один импорт).
- Распознавание фотографий через защищённый серверный vision endpoint; API-ключ не попадает в приложение.
- Предпросмотр и редактирование извлечённого текста перед переносом в решатель.
- Серверный Cloudflare Worker-шлюз для OpenAI-совместимых API; ключ провайдера хранится только в Worker Secret.
- Выбор предмета или автоопределение.
- Выбор формата помощи: пошаговое решение, теория, проверка ответа, код, перевод/разбор текста, подготовка материала.
- Поиск по каталогу с автоматическим раскрытием совпавших дисциплин и быстрым переносом выбранного задания в решатель.
- Каталог дисциплин.
- Начальная библиотека справочных карточек с поиском.
- Локальная история запросов (до 100 записей) и повтор запроса.
- Отдельная база полных решений: сохранение условия вместе с ответом, поиск, просмотр, копирование и удаление; хранится до 200 решений на устройстве.
- Тёмная тема и адаптивные карточки.

**Важно: генерация ответов заработает после развёртывания AI Gateway и настройки серверного ключа.** Сам Worker и Flutter-клиент уже добавлены, но реальный адрес шлюза и ключ провайдера ещё не настроены в окружении. Не помещай ключ в Flutter, GitHub Pages или публичные GitHub Secrets, доступные сборке клиента. OCR фотографий подключён через AI Gateway. PDF с текстовым слоем импортируется локально; PDF-сканы без текстового слоя пока требуют отдельного OCR-прохода. Облачная синхронизация и аккаунты ещё не реализованы.

## Предметные инструменты (0.7.0)

В разделе «Предметы» доступно отдельное пространство быстрых расчётов, которые выполняются локально без AI Gateway:

- **Математика:** решение линейного уравнения вида ax + b = c, включая случаи бесконечного числа решений и отсутствия решений; показываются преобразования и проверка подстановкой.
- **Электротехника:** закон Ома для участка цепи — вычисление неизвестной величины U, I или R по двум известным значениям, с проверкой некорректных и неоднозначных случаев.
- **Компьютерные сети:** расчёт IPv4-подсети по CIDR — адрес сети, маска, broadcast, диапазон адресов и количество адресов узлов; отдельно обработаны /31 и /32.

Вычисления выполняются на устройстве. Для движков добавлены unit-тесты. В версии 0.8.0 математический набор расширен: квадратные уравнения с анализом дискриминанта, системы 2×2 методом Крамера, производные и первообразные многочленов. Коэффициенты многочлена вводятся от свободного члена к старшей степени. Инструменты не заменяют пошаговый AI-решатель для открытых задач.

## Технологии и архитектурные цели

- Flutter / Dart — единый UI для desktop, mobile и web.
- C++20 — переносимое ядро для вычислительных модулей, где оно действительно нужно.
- SQLite — целевое локальное хранилище с миграциями.
- Provider-neutral AI gateway — Cloudflare Worker с OpenAI-совместимым API и SSE streaming.
- Platform secure storage — хранение ключей и секретов вне исходного кода.
- Offline-first data layer и синхронизация — последующие этапы.

## iPhone (PWA)

Планируется публикация Flutter Web через GitHub Pages. После включения Pages и успешного деплоя открой сайт в Safari на iPhone → **Поделиться → На экран «Домой»**. Это устанавливаемая PWA, а не подписанный нативный .ipa.

Репозиторий сейчас публичный, поэтому исходный код доступен. Не менять видимость репозитория без отдельного согласования.

## Запуск локально

```bash
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
```

Для генерации платформенных runner-проектов при необходимости:

```bash
flutter create --platforms=android,ios,windows,linux,macos,web .
```

Для сборки нужны соответствующие платформенные SDK: Visual Studio для Windows, Xcode для iOS/macOS, Android SDK для Android.

## Native core

```bash
cmake -S native/core -B build/native
cmake --build build/native --config Release
```

См. docs/ARCHITECTURE.md.


## Subject and task catalog

STUDIA includes a searchable catalog grouped by learning area. It covers mathematics, physics, chemistry, electrical engineering, informatics, programming, algorithms, databases, computer networks, operating systems, system administration, computer architecture, electronics, robotics, languages, Russian, literature, history, social studies, geography, biology, philosophy, economics, laboratory work, practical assignments, reports, exam preparation, and text/document analysis.

Each discipline contains a curated list of task types. Selecting a task prepares a subject-specific prompt in the solver. This is a catalog and prompt-preparation feature; it does not mean AI execution is connected yet.


## AI Gateway setup

See [backend/worker/README.md](backend/worker/README.md) for deployment, server-side secrets, allowed origins and rate-limit hardening. The Flutter client is built with `--dart-define=STUDIA_API_BASE_URL=https://YOUR-WORKER.workers.dev`. For GitHub Pages, add the repository variable `STUDIA_API_BASE_URL` under Settings → Secrets and variables → Actions → Variables; the deploy workflow passes it into the Web build. Until a Worker URL and provider secret are configured, the app keeps local request history and shows a clear setup message instead of pretending to solve tasks.


## Импорт заданий

В Solver можно открыть модуль импорта и загрузить:
- Фотографию JPG, PNG или WebP — изображение отправляется в AI Gateway для извлечения текста.
- PDF до 30 страниц с текстовым слоем — текст извлекается локально на устройстве.
- TXT, Markdown, CSV, JSON и LOG — читаются локально без отправки файла на сервер.

Перед переносом в Solver пользователь видит результат распознавания, может исправить его и только затем передать в решатель. Ограничения: файл до 12 МБ, изображение до 4 МБ, извлечённый текст до 28 000 символов. PDF-сканы без текстового слоя пока не распознаются автоматически; их страницы можно экспортировать в изображения и импортировать отдельно.


### Physics tools (0.9)

The local subject toolkit now includes uniformly accelerated motion, Newton's second law, kinetic energy, and momentum calculators. Inputs use SI units; each result includes the formula, substitution, and answer. These deterministic calculators run on-device and do not require an AI provider.


### Electrical engineering tools (1.0)

The local solver now includes electrical power (P = UI), equivalent resistance for series and parallel resistor networks, and a first-law-of-Kirchhoff node-current balance checker. Resistor values must be positive; branch-current magnitudes must be non-negative. Inputs are processed locally.


### Chemistry tools (1.1)

The local chemistry toolkit includes a molar-mass calculator with formula parsing (element symbols, integer subscripts and nested parentheses), amount-of-substance calculation (n = m / M), and solution mass fraction (ω = m(solute) / m(solution)). The built-in atomic-mass table covers common school-level elements; unsupported elements are reported explicitly rather than guessed. Inputs use grams and g/mol, and all calculations run locally.


### Expanded college subject catalogue (1.2)

The subject catalogue now includes dedicated entries for the user's college-style curriculum: Elements of Higher Mathematics, Fundamentals of Electrical Engineering, Information Technology, Hardware Architecture, Operating Systems and Environments, Engineering Computer Graphics, Professional Foreign Language, and Physical Education. Each entry contains topic areas and task types so it can be selected directly from the solver and searched in the Subjects workspace. Existing broad subjects remain available alongside these course-specific entries.


### Mathematics and logic tools (1.5.0)

The local subject toolkit now includes:
- Trigonometric sine, cosine and tangent calculations with degree-to-radian conversion and undefined-angle validation.
- 2D vector magnitude, addition, subtraction and scalar product.
- Boolean truth tables for expressions with up to four variables, including NOT (!), AND (&), XOR (^) and OR (|), with parentheses and operator precedence.

These tools return formulas, calculation steps and results locally. The truth-table parser validates expressions instead of silently accepting malformed input. Unit tests cover normal calculations and invalid inputs.


### Hardware architecture and electrical circuits (1.6.0)

The practical solver includes additional deterministic tools:
- Cache address decomposition into tag, set index and byte offset for configurable cache size, line size and associativity.
- Equivalent capacitance for series and parallel capacitor networks.
- Stored energy of a capacitor.
- RC time constant, including the common 5τ settling approximation.

Capacitance inputs in the UI are expressed in microfarads; internal calculations use farads. Cache geometry and address-width constraints are validated before producing a result. Unit tests cover normal and invalid cases.


## Mathematics tools (1.7.0)

The local subject toolkit now includes arithmetic and geometric progression term/sum calculators, logarithms with arbitrary valid bases, and real-valued exponentiation. Domain checks and overflow guards are included. Ohm's law now explicitly rejects the indeterminate zero-voltage/zero-resistance case instead of allowing an undefined current.


## Calculus and extended physics tools (1.8.0)

- Definite polynomial integration using the Newton–Leibniz formula, with arbitrary finite bounds and coefficient validation.
- Vertical motion under gravity: height and velocity after a selected time, with an explicit no-air-resistance model.
- Uniform circular motion: centripetal acceleration, angular velocity and rotation frequency.

Each tool is deterministic and local. Inputs and outputs use SI units; invalid domains and numeric overflow are rejected.


## School learning · grades 1–11 (1.9.0)

The new **School** workspace organizes learning by grade instead of presenting one undifferentiated subject list.

- **Grades 1–4:** primary-school foundations, including literacy, reading, mathematics, the world around us, foreign language and creative subjects.
- **Grades 5–9:** core school subjects with grade-specific progression, including algebra, geometry, Russian, literature, history, geography, biology, physics, chemistry, informatics and social studies.
- **Grades 10–11:** senior-school topics, deeper subject coverage and preparation paths for final assessments such as OGE/EGE where relevant.
- Choose a grade, search within its subjects, expand a subject and select a topic.
- Each topic offers six learning modes: explain from zero, solve step by step, work through an example, check the learner's solution, generate similar practice, or prepare for a test/exam.
- Selecting a topic transfers the grade, subject, topic and learning mode into the main solver prompt. The solver is instructed to explain at the selected grade level, show intermediate steps and check the result.

The curriculum is an adaptable learning map, not a claim that every school follows an identical sequence. Topic order and depth can vary by school, region and textbook. The school workspace is a navigation and learning-flow foundation; actual generated AI explanations still require a configured AI Gateway and provider.

The existing advanced subject calculators remain available separately and are not restricted to school grades.



## Offline school lessons and practice (2.0.0)

The School workspace now includes a first curated offline lesson library. A topic with a prepared lesson exposes **Open ready lesson** directly from its topic actions.

Each prepared lesson contains:
- A plain-language introduction and key points.
- A worked example broken into explicit steps.
- A short independent practice question.
- Local answer checking against accepted answer formats.
- Feedback and an explanation after checking.

The initial lesson set contains at least one prepared mathematics or science lesson for every grade from 1 through 11, including arithmetic, multiplication, fractions, proportions, equations, speed/distance/time, Pythagorean theorem, Ohm's law, quadratic equations, derivatives and definite integrals. This is a starter library, not complete coverage of every topic yet. Other topics continue to use the grade-aware solver workflow.

The prepared lessons work without an AI provider. Free-form answer evaluation, personalized progress tracking and a complete lesson library remain future work.


## Local school progress (2.1.0)

The school lesson flow now records practice outcomes locally:
- Every submitted answer increments the attempt count.
- Correct answers increment the correct count and mark the prepared lesson as completed.
- The progress dashboard shows completed prepared lessons, total attempts, overall answer accuracy and recent lesson history.
- Learners can reopen a lesson from their history or clear the local history.
- Progress is stored on the current device using shared preferences; it does not require an account or network access and is not synced between devices.

The progress dashboard currently covers the curated offline lesson library. It does not yet track AI-generated sessions, grades, time spent or mastery across every curriculum topic.


## Learning analytics and charts (2.2.0)

The school progress dashboard now includes visual analytics:
- A seven-day activity bar chart based on timestamped answer submissions.
- A seven-day answer-accuracy line chart; days without attempts are left out of the plotted series.
- Per-subject answer accuracy based on recorded attempts.
- Grade 1–11 completion bars based on the prepared offline lesson catalog.
- Timestamped practice events are stored locally alongside aggregate lesson counters and are cleared with the progress history.

Chart scope is intentionally explicit: daily charts begin collecting data with this version because earlier aggregate records did not preserve individual attempt timestamps. Grade completion represents only the currently prepared offline lessons, not full mastery of every topic in a grade.


## Varied exercise bank (2.3.0)

The school lesson flow now includes a separate offline practice set instead of stopping at one sample question.

- Multiple task formats: direct calculations, word problems, reverse problems and concept checks.
- Three difficulty levels where curated material is available: basic, intermediate and advanced.
- Per-task hints, accepted answer variants and step-by-step worked solutions.
- Answer checks run locally; attempts continue to feed the local school progress history.
- Curated multi-format sets currently cover selected foundational topics in grades 1, 5, 7, 8, 9, 10 and 11. Other prepared lessons fall back to their existing practice task until their dedicated sets are authored.

This is an incremental content release, not a claim that every curriculum topic already has a complete exercise library. The next content passes should expand topic coverage and add more answer types, especially diagrams, proofs, graph interpretation, text analysis and practical tasks.


## Varied practice and task formats (2.4.0)

The offline exercise bank has been expanded beyond single-answer arithmetic:
- Multiple-choice questions with selectable options and local checking.
- Error-analysis tasks that ask learners to identify or quantify a mistake.
- More word problems, reverse problems, formula selection and multi-step calculations.
- Curated sets with at least three exercises for every currently prepared offline lesson.
- Expanded coverage across grades 1–11 for the prepared topics, including multiplication/division, motion, ratios/proportions, geometry, algebra, calculus, Ohm's law and electrical circuits.
- Each task has its own hint, accepted answer, worked steps and explanation; task attempts continue to feed local progress analytics.

The exercise bank remains a curated starter collection, not complete coverage of every subject and topic in the curriculum. Diagram construction, free-form proofs, long text analysis and graph plotting still need dedicated task renderers and evaluators. The current multiple-choice and exact-answer checks run offline.
