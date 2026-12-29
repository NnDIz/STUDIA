# STUDIA

**STUDIA** — универсальный кроссплатформенный ИИ-помощник и решебник для учёбы: Windows, macOS, Linux, Android, iOS и Web.

Цель продукта — помогать разбираться с учебными задачами по разным дисциплинам: от математики и физики до программирования, языков, текстов, лабораторных и подготовки к экзаменам. Главный принцип — объяснять ход решения, а не только выдавать результат.

## Основные разделы

- **Решить** — единое пространство для условия задачи, выбора дисциплины и формата помощи.
- **Предметы** — каталог направлений и специализированные инструменты (развивается).
- **Библиотека** — формулы, определения и краткие справочные материалы.
- **История** — локально сохранённые запросы с возможностью повторить или удалить.

## Текущий статус

**STUDIA 0.4.0 — Solver Workspace preview.**

Уже реализовано:
- Адаптивная навигация: боковая панель на широких экранах и нижняя панель на телефонах.
- Solver Workspace с расширенным полем задания, счётчиком символов, выбором предмета и режима помощи.
- Визуальная структура будущего решения: условие, метод и формулы, пошаговое объяснение, проверка и итог.
- Выбор предмета или автоопределение.
- Выбор формата помощи: пошаговое решение, теория, проверка ответа, код, перевод/разбор текста, подготовка материала.
- Поиск по каталогу с автоматическим раскрытием совпавших дисциплин и быстрым переносом выбранного задания в решатель.
- Каталог дисциплин.
- Начальная библиотека справочных карточек с поиском.
- Локальная история запросов (до 100 записей) и повтор запроса.
- Тёмная тема и адаптивные карточки.

**Важно: ИИ пока не подключён.** Отправка формы сохраняет запрос локально и честно сообщает, что генерация решения ещё недоступна. OCR, импорт PDF, камера, облачная синхронизация и аккаунты также ещё не реализованы.

## Технологии и архитектурные цели

- Flutter / Dart — единый UI для desktop, mobile и web.
- C++20 — переносимое ядро для вычислительных модулей, где оно действительно нужно.
- SQLite — целевое локальное хранилище с миграциями.
- Provider-neutral AI gateway — планируемый слой интеграции ИИ-провайдеров.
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
