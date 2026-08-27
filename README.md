<div align="center">

# Researcher

### Turn curiosity into well-sourced Arabic research—ready to edit, design, and print

A fully Arabic, RTL-first Flutter application that performs in-depth research with Gemini and Google Search, stores results locally, and turns them into highly customizable PDF documents.

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.12+-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Gemini](https://img.shields.io/badge/Gemini-Research-8E75B2?logo=google&logoColor=white)](https://ai.google.dev)
[![SQLite](https://img.shields.io/badge/SQLite-Local-003B57?logo=sqlite&logoColor=white)](https://sqlite.org)

</div>

---

## Why Researcher?

Researcher covers the complete journey from an initial question to a polished document, without forcing users to manually move content between multiple tools.

- Perform detailed Arabic research using Gemini and the Google Search tool.
- Choose the desired result length: short, medium, or long.
- Receive structured Markdown with headings, bullet points, tables, and sources.
- Edit the generated result or repeat the research using the same request.
- Automatically save research requests and complete results in SQLite.
- Search the complete history and safely delete items with a long press and confirmation.
- Design PDFs with live previews and settings for all pages or one specific page.
- Position the research title with alignment controls, accurate dragging, presets, or a separate cover page.
- Customize heading colors, font sizes, page colors, background images, and image opacity.
- Convert Markdown tables into real RTL-friendly PDF tables.
- Display shortened source URLs in PDFs while keeping the links clickable.
- Print, share, and regenerate saved research documents at any time.

## User Journey

```mermaid
flowchart LR
    A[Home] --> B[New Research]
    B --> C[Title and Description]
    C --> D{Research Length}
    D -->|Short| E[Gemini + Google Search]
    D -->|Medium| E
    D -->|Long| E
    E --> F[Detailed Arabic Result]
    F --> G[Edit Result]
    F --> H[Repeat Research]
    F --> I[PDF Designer]
    G --> J[(SQLite)]
    H --> J
    F --> J
    J --> K[History]
    I --> L[Live Preview]
    L --> M[Print or Share]
```

## Calm, Arabic-First Interface

The interface was designed for Arabic and RTL from the beginning rather than being translated after implementation. Its flat visual language takes inspiration from Apple UI principles: generous spacing, subtle borders, clear hierarchy, no heavy cards or shadows, and short purposeful animations that respect the system's **Reduce Motion** preference.

| Page | Purpose |
|---|---|
| Home | Start new research and view the three latest results |
| History | Browse, search, open, and delete all saved research |
| Settings | Store the Gemini API key locally |

## PDF Designer

The document designer is divided into four focused tool areas that remain easy to reach while the PDF preview stays visible.

| Tool | Capabilities |
|---|---|
| Title | Dragging, alignment, horizontal and vertical precision, nine presets, and a separate cover page |
| Typography | Heading color, heading size, and body text size |
| Background | Free color picker, background image, and opacity control |
| Pages | Apply the design to the complete document or a selected page |

```mermaid
flowchart TB
    R[Saved Research Result] --> P[Content Pagination]
    P --> M{Markdown Content Type}
    M -->|Heading| H[Heading Style]
    M -->|Text and Lists| T[Arabic RTL Formatting]
    M -->|Table| B[Bordered PDF Table]
    M -->|Source| S[Short Clickable Link]
    H --> D[Apply Page Design]
    T --> D
    B --> D
    S --> D
    D --> V[Live PDF Preview]
    V --> O[Print or Share]
```

## Architecture

The codebase is organized by feature and keeps UI, state management, local persistence, external research, and PDF generation separated. Riverpod coordinates application state and side effects, while SQLite remains the local source of truth.

```mermaid
graph TD
    UI[Flutter UI · Arabic RTL] --> RP[Riverpod Providers and Notifiers]
    RP --> RR[Search Repository]
    RP --> GS[Gemini Research Service]
    RP --> PS[PDF Document Service]
    RR --> DB[(SQLite)]
    GS --> GI[Gemini Interactions API]
    GI --> WEB[Google Search Tool]
    PS --> PDF[PDF and Printing]
    DB --> UI
    PDF --> UI
```

### Project Structure

```text
lib/
├── core/
│   ├── database/             # SQLite initialization and provider
│   └── theme/                # Visual identity and application theme
├── features/
│   ├── research/
│   │   ├── data/             # Gemini service, models, and repository
│   │   └── ui/               # Home, history, results, and editing
│   ├── pdf_export/
│   │   ├── data/             # Design model and PDF generation engine
│   │   └── ui/               # Designer, preview, and controls
│   ├── settings/             # Local API key management
│   └── shell/                # Bottom navigation shell
├── app.dart                  # Locale, theme, and application root
└── main.dart                 # ProviderScope and application entry point
```

## Data Model

```mermaid
erDiagram
    SEARCHES {
        INTEGER id PK
        TEXT title
        TEXT description
        TEXT result
        TEXT research_length
        INTEGER created_at
    }
    SETTINGS {
        TEXT key PK
        TEXT value
    }
```

| Table | Responsibility |
|---|---|
| `searches` | Stores the request, selected length, complete result, and creation time |
| `settings` | Stores application settings, including the Gemini API key |

## Technology Stack

- **Flutter + Dart** for the cross-platform user interface.
- **Riverpod 3** for state, list updates, and asynchronous operations.
- **Gemini Interactions API** for in-depth research generation.
- **Google Search tool** for current information and source discovery.
- **SQLite / sqflite** for durable local storage.
- **flutter_markdown** for displaying research results.
- **pdf + printing** for document generation, previews, sharing, and printing.
- **image_picker** for selecting PDF page backgrounds.
- **Noto Naskh Arabic** for reliable embedded Arabic PDF typography.

## Getting Started

### Requirements

- A Flutter SDK compatible with Dart `^3.12.2`.
- Android Studio or Xcode, depending on the target platform.
- A valid Gemini API key with access to the Interactions API and Google Search tool.

### Installation

```bash
git clone https://github.com/mohaba7ri/researcher_app.git
cd researcher_app
flutter pub get
flutter run
```

### Gemini Setup

1. Launch the application.
2. Open the **Settings** tab.
3. Paste your Gemini API key.
4. Press **Save Key**.
5. Return to Home and start a new research request.

The API key is never added to the source code or Git. The application stores it only in its local database.

> [!IMPORTANT]
> The current storage approach is suitable for development and personal use. Before distributing the application broadly, move API access behind a secure backend or use encrypted platform storage. SQLite alone should not be treated as a production secrets vault.

## Quality Checks

```bash
# Format source files
dart format .

# Run static analysis
flutter analyze

# Run the test suite
flutter test
```

The current tests verify SQLite row conversion and Arabic PDF generation with headings, lists, sources, and tables.

## Privacy and Data Handling

- Saved research remains in the user's local SQLite database.
- A request is sent to Gemini only when the user starts or repeats research.
- No API keys are committed to this repository.
- Deleting an item from History removes both its request and saved result from the local database.

## Platform Notes

The repository includes the standard Flutter platform projects. Local persistence currently uses `sqflite`, so Android and iOS should be treated as the primary targets. Windows, Linux, and Web require a compatible database adapter before they can be considered production-ready.

## Roadmap

- Encrypt API credentials with Keychain or Keystore.
- Export and import research backups.
- Save and reuse PDF design templates.
- Add full-text search indexing for large histories.
- Expand widget and golden test coverage for Arabic layouts.
- Offer optional cross-device synchronization.

## Contributing

Contributions are welcome. Open an issue that clearly describes the bug or proposal, create a focused branch, and submit a small pull request with relevant tests.

---

<div align="center">

Built for calm Arabic research—from the first question to the final PDF.

</div>
