<div align="center">

<img src="docs/assets/branding/repairlens-banner.svg" alt="RepairLens — Safety-First Smartphone Diagnostics Platform" width="100%" />

<br />

<p>
  <strong>Safety-first, conversation-driven smartphone diagnostics and intelligent troubleshooting.</strong>
</p>

<p>
  <img src="https://img.shields.io/badge/Stage-Alpha%20Development-102A28?style=flat-square&labelColor=176B61" alt="Alpha Development" />
  <img src="https://img.shields.io/badge/Visibility-Private-102A28?style=flat-square" alt="Private Repository" />
  <img src="https://img.shields.io/badge/Platform-Android--First-176B61?style=flat-square" alt="Android-First" />
  <img src="https://img.shields.io/badge/Flutter-3.47.6-02569B?style=flat-square&logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/FastAPI-0.115+-009688?style=flat-square&logo=fastapi&logoColor=white" alt="FastAPI" />
  <img src="https://img.shields.io/badge/Supabase-PostgreSQL-3ECF8E?style=flat-square&logo=supabase&logoColor=white" alt="Supabase" />
  <img src="https://img.shields.io/badge/Engine-C%2B%2B17-00599C?style=flat-square&logo=cplusplus&logoColor=white" alt="C++17" />
</p>

<p>
  <a href="#product-overview">Overview</a> ·
  <a href="#core-capabilities">Capabilities</a> ·
  <a href="#system-architecture">Architecture</a> ·
  <a href="#getting-started">Getting Started</a> ·
  <a href="#testing-and-quality">Testing</a> ·
  <a href="#development-roadmap">Roadmap</a> ·
  <a href="docs/README.md">Docs</a>
</p>

</div>

---

## Product Overview

**RepairLens** is a private, Android-first smartphone diagnostic platform designed to help everyday users describe device problems safely, gather structured evidence, understand possible causes, and hand off clean technical summaries to certified repair shops.

Rather than relying on an opaque chatbot or encouraging risky DIY disassembly, RepairLens combines:
- a **conversation-first Flutter V2 mobile app**,
- a **Python FastAPI backend** with deterministic safety enforcement and **Supabase PostgreSQL**,
- a **standalone C++17 rule-based diagnostic engine** *(in development on `feature/diagnostic-engine`)*, and
- **planned multimodal AI (Gemini)** explanations layered strictly on top of reviewed rules.

---

## Problem Statement

When a smartphone shows a fault — rapid battery drain, intermittent charging, overheating, flickering display, or audio failure — users face three recurring problems:

1. **Unstructured guesswork:** Forum posts and generic chatbots often suggest risky or irrelevant steps without screening for hazards first.
2. **False certainty:** Many "AI diagnostic" apps invent confidence percentages without physical inspection or hardware telemetry.
3. **Poor repair handovers:** Users struggle to describe symptoms accurately to technicians, wasting bench time or losing data unnecessarily.

---

## Our Approach

| Principle | How RepairLens Implements It |
| --- | --- |
| **Safety before troubleshooting** | Every diagnostic session requires a mandatory hazard check (swelling, smoke, idle overheating, liquid exposure, exposed glass). Any hazard immediately interrupts normal flow. |
| **Hybrid deterministic + AI reasoning** | Rule-based C++ diagnostics determine candidate causes from reviewed rules; planned AI layers only explain structured findings in plain language. |
| **Evidence over guesswork** | Reports separate **Confirmed Observations** (user-reported) from **Possible Causes** (non-confirmed hypotheses). **Zero fabricated accuracy percentages.** |
| **Text-only parity** | Camera scanning is strictly optional — every diagnostic flow works without camera permissions or cloud uploads. |
| **Privacy by design** | Session-scoped opaque Bearer tokens stored hashed (SHA-256), private photo storage with explicit consent, local-only history option, and full cascade deletion. |

---

## Core Capabilities

| Capability | Status | Notes |
| --- | --- | --- |
| Conversational diagnosis (V2 UI) | **Implemented** | Problem-input-first Home, inline safety gate, device ID (catalog / manual / unknown), one question at a time |
| Optional image input & validation | **Partially implemented** | Mobile camera/gallery picker with consent + backend magic-byte validation (`JPEG`/`PNG`/`WEBP`); live AI vision not enabled |
| Smartphone fault detection assistance | **Awaiting validation** | Structured symptom intake implemented; Komal's C++ rule engine lives on `feature/diagnostic-engine` pending integration |
| Rule-based diagnostic reasoning (C++17) | **Partially implemented** | Versioned JSON contract `v1.0.0` & backend adapter ready; awaiting compilation & integration of `feature/diagnostic-engine` |
| Multimodal AI (Gemini) | **Planned** | Boundary stub in `backend/app/services/ai_service.py`; intentionally deferred until core engine review |
| Safety classification & interrupt | **Implemented** | Deterministic structured checks + free-text hazard keyword scanning + `409 critical_safety_stop` enforcement |
| Diagnostic reports | **Implemented** | Separates confirmed observations from possible causes; displays honest unavailable state when engine is unconnected |
| Technician handover | **Implemented** | Privacy-safe plain-text copy with optional photo exclusion toggle; PDF export planned |
| Privacy & local controls | **Implemented** | Light/Dark/System themes, text-only default, locked safety check, local history delete, backend session cascade delete |

---

## Application Showcase

> **No fabricated screenshots.** Real device captures should be stored under `docs/assets/screenshots/` once captured from the running Android build.

Recommended captures to add:
1. `home-light.png` & `home-dark.png` — Problem-input-first Home screen
2. `assistant-safety.png` — Inline mandatory safety check inside conversation
3. `assistant-question.png` — One-question-at-a-time chat flow
4. `camera-scanner.png` — Optional dark viewfinder Scan tab
5. `diagnostic-summary.png` — Structured 4-card report (zero `%` scores)
6. `critical-safety-stop.png` — High-contrast hazard interrupt screen
7. `history.png` — Past local conversations and reports

**How to capture from a connected Android device:**
```powershell
$adb = "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe"
& $adb exec-out screencap -p > docs/assets/screenshots/home-light.png
```

---

## How RepairLens Works

1. **Intake:** User describes the issue in natural language, attaches an optional photo, or taps a common-issue card.
2. **Mandatory Safety Screening:** Deterministic check for swelling, smoke, idle overheating, liquid exposure, or exposed glass. Any hazard halts troubleshooting immediately.
3. **Device Identification:** Select brand/model, enter manually, or choose *"I don't know my device"*.
4. **Evidence Collection:** One focused follow-up question at a time via quick-reply pills or free text (with continuous hazard keyword scanning).
5. **Structured Summary:** Presents **Visible Observations**, **Possible Causes** *(honest pending notice until C++ engine connects)*, **Reviewed Safe Guidance**, and **Professional Referral**.
6. **Handover or Save:** Export a privacy-safe plain-text technician summary or save locally to History.

---

## System Architecture

### Overall System Architecture *(Actual Status)*

```mermaid
flowchart LR
    M["Flutter V2 App (mobile/)\nImplemented"] -->|"HTTPS / Dio + Bearer Token"| B["FastAPI Backend (backend/)\nImplemented"]
    B -->|"PostgREST / Service Key"| S["Supabase PostgreSQL\n11 Tables + RLS (Verified)"]
    B -.->|"JSON Contract v1.0.0\n(Adapter Ready)"| E["C++17 Engine (engine/)\nOn feature/diagnostic-engine"]
    B -.->|"Planned"| AI["Gemini Multimodal AI\nNot Enabled"]
```

### Diagnostic Decision Flow

```mermaid
flowchart TD
    A["User describes issue\n(text / quick card / optional photo)"] --> B{"Mandatory Safety Check"}
    B -->|"Hazard = YES"| C["Critical Safety Stop\n(409 / Red Interrupt · No Bottom Nav)"]
    B -->|"All Hazards = NO"| D["Device ID\n(Catalog / Manual / Unknown)"]
    D --> E["One Question at a Time\n+ Free-Text Hazard Scan"]
    E -->|"Idle thermal / hazard keyword"| C
    E -->|"Complete"| F["C++ Engine Evaluation\n(Unavailable → Honest Notice)"]
    F --> G["Approved-Action Filter"]
    G --> H["Structured Summary\n+ Technician Handover"]
```

### Flutter-to-FastAPI Request Flow

```mermaid
sequenceDiagram
    participant App as Flutter App
    participant API as FastAPI /api/v1
    participant DB as Supabase PostgreSQL
    App->>API: POST /sessions
    API->>DB: Insert session (SHA-256 token hash)
    API-->>App: 201 { session_id, session_token }
    App->>API: POST /sessions/{id}/safety (Bearer token)
    API->>DB: Persist safety state
    API-->>App: 200 { safety_check_passed, next_step }
    App->>API: GET /sessions/{id}/report (Bearer token)
    API-->>App: 200 { confirmed_observations, possible_causes[], engine_status }
```

### Backend-to-Supabase Communication

```mermaid
flowchart LR
    API["FastAPI Deps\n(deps.py)"] -->|"SUPABASE_URL + SERVICE_KEY set"| SB["SupabaseSessionRepository\n(PostgREST HTTPS)"]
    API -->|"Unconfigured / Tests"| MEM["InMemorySessionRepository"]
    SB --> PG["PostgreSQL (11 tables, RLS)"]
    SB -.->|"Planned upload binding"| ST["Private Storage Bucket\nrepairlens-private-media"]
```

### Future C++ & AI Integration

```mermaid
flowchart LR
    REQ["Validated Session Evidence"] --> CPP["C++17 Rule Engine\n(Deterministic Candidate Causes)"]
    CPP --> FILT["Approved-Action Filter\n(safety_service.py)"]
    FILT --> GEM["Gemini Multimodal AI (Planned)\nPlain-Language Explanation Only"]
    GEM --> OUT["Structured Report\n(No Fabricated Percentages)"]
```

---

## Technology Stack

| Layer | Technologies |
| --- | --- |
| **Frontend** | Flutter 3.47.6, Dart 3.13.5, Riverpod 3.5, GoRouter 18.2, Dio 5.11, Freezed, `json_serializable`, `shared_preferences`, `flutter_secure_storage`, `lucide_icons_flutter`, `google_fonts` (Inter), `image_picker`, `permission_handler` |
| **Backend** | Python 3.12, FastAPI, Uvicorn, Pydantic v2, `pydantic-settings`, `httpx`, `python-multipart` |
| **Database** | Supabase PostgreSQL (11 tables, RLS, `pgcrypto`, cascade delete, TTL cleanup function) |
| **Diagnostic Engineering** | C++17, CMake (`engine/`; Komal's active rules & engine on `feature/diagnostic-engine`) |
| **AI & Computer Vision** | Gemini multimodal AI *(planned)*, OpenCV *(planned)* |
| **Testing & CI/CD** | `flutter analyze`, `flutter test`, `pytest`, GitHub Actions CI workflows |
| **Development Tools** | Git, GitHub, Android SDK / ADB, VS Code / Antigravity, Stitch MCP |

---

## Repository Structure

```text
RepairLens/
├── .github/
│   ├── CODEOWNERS
│   ├── pull_request_template.md
│   ├── ISSUE_TEMPLATE/          # Bug, feature, accuracy, safety, docs templates
│   └── workflows/               # Flutter, backend, C++, secret-scan & link checks
├── backend/
│   ├── app/
│   │   ├── api/v1/              # /health, /sessions conversational workflow endpoints
│   │   ├── core/                # config, errors, JSON logging, rate_limit, security
│   │   ├── repositories/        # SessionRepository ABC, InMemory & Supabase adapters
│   │   ├── schemas/             # Pydantic v2 models + engine contract v1.0.0
│   │   └── services/            # safety, media, engine_bridge, ai_service, diagnostic
│   ├── scripts/
│   │   └── import_catalog.py    # Dry-run catalog validator (refuses unreviewed content)
│   ├── supabase/migrations/
│   │   └── 001_initial_schema.sql
│   ├── tests/                   # 11 unit, integration, security & safety tests
│   ├── requirements.txt
│   └── README.md
├── docs/
│   ├── assets/branding/         # Original SVG logos, README banner & social preview
│   ├── PRODUCT_VISION.md
│   ├── ARCHITECTURE.md
│   ├── API_REFERENCE.md
│   ├── DATABASE_SCHEMA.md
│   ├── DIAGNOSTIC_ENGINE.md
│   ├── AI_ARCHITECTURE.md
│   ├── SAFETY_POLICY.md
│   ├── PRIVACY_DESIGN.md
│   ├── TESTING_STRATEGY.md
│   ├── DEVELOPMENT_ROADMAP.md
│   ├── LOCAL_SETUP.md
│   ├── DEPLOYMENT.md
│   ├── TEAM_WORKFLOW.md
│   └── README.md                # Full documentation index
├── engine/                      # Komal's C++17 rule engine (preserved untouched)
│   ├── include/repairlens/
│   ├── knowledge_base/
│   ├── src/
│   ├── tests/
│   ├── CMakeLists.txt
│   └── README.md
├── mobile/                      # Flutter V2 conversation-first app
│   ├── lib/
│   │   ├── app/                 # RepairLensApp & GoRouter safety guards
│   │   ├── core/                # config, dio api_client, storage, theme, widgets
│   │   └── features/            # assistant, diagnostics, handover, history, home, onboarding, settings, splash
│   ├── test/widget_test.dart    # 8 unit & 390px viewport widget tests
│   └── README.md
├── .env.example
├── .gitignore
├── CHANGELOG.md
├── CONTRIBUTING.md
├── SECURITY.md
└── README.md
```

---

## Getting Started

Full platform-specific setup is documented in [docs/LOCAL_SETUP.md](docs/LOCAL_SETUP.md).

### Windows — FastAPI Backend
```powershell
cd backend
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
copy ..\.env.example .env   # Fill local Supabase values; never commit .env
uvicorn app.main:app --reload --host 127.0.0.1 --port 8000
```

### Flutter Mobile App
```powershell
cd mobile
flutter pub get
flutter analyze --no-pub
flutter test --no-pub
flutter run --dart-define=REPAIRLENS_API_BASE_URL=http://127.0.0.1:8000
```

### Physical Android Device over USB
```powershell
$adb = "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe"
& $adb reverse tcp:8000 tcp:8000
& $adb install -r mobile/build/app/outputs/flutter-apk/app-debug.apk
& $adb shell am start -n com.repairlens.repairlens_mobile/.MainActivity
```

### C++ Diagnostic Engine *(requires C++17 compiler + CMake)*
```powershell
cd engine
cmake -S . -B build
cmake --build build
ctest --test-dir build --output-on-failure
```

---

## Configuration

See [`.env.example`](.env.example). **Never commit real credentials or API keys.**

| Variable | Scope | Purpose |
| --- | --- | --- |
| `APP_ENV` | Backend | `development` / `staging` / `production` |
| `API_HOST`, `API_PORT` | Backend | Bind host & port (`127.0.0.1:8000`) |
| `CORS_ORIGINS` | Backend | Comma-separated allowed origins |
| `SUPABASE_URL` | Backend | Supabase project URL |
| `SUPABASE_SERVICE_KEY` | Backend only | Server-side secret key (**never** in Flutter) |
| `DIAGNOSTIC_ENGINE_PATH` | Backend | Path to compiled C++ engine executable *(optional)* |
| `AI_PROVIDER`, `AI_API_KEY` | Backend | Future Gemini integration *(currently unused)* |
| `REPAIRLENS_API_BASE_URL` | Flutter (`--dart-define`) | Backend URL (`http://127.0.0.1:8000`) |

---

## Testing and Quality

Verified baseline recorded on `main` (`2a15c57`, 2026-12-21):

| Check | Result | Reference |
| --- | --- | --- |
| Flutter static analysis (`flutter analyze --no-pub`) | **0 issues** | `7a91201` / `2a15c57` |
| Flutter automated tests (`flutter test --no-pub`) | **8 / 8 passed** | `7a91201` / `2a15c57` |
| Backend tests (`pytest -v`) | **11 / 11 passed** (`0.51s`) | `5222082` / `2a15c57` |
| Live FastAPI → Supabase CRUD | **Verified** (`POST` → `safety` → `device` → `report` → `DELETE`) | `5222082` |
| Android debug APK (`flutter build apk --debug`) | **Built** (`31.5s`) | `7a91201` / `2a15c57` |
| C++ engine tests (`ctest`) | *Not run locally — no C++17 compiler / CMake installed on this workstation* | `engine/` |

---

## API Documentation

With the backend running locally:
- **Swagger UI:** `http://127.0.0.1:8000/docs`
- **ReDoc:** `http://127.0.0.1:8000/redoc`
- **OpenAPI JSON:** `http://127.0.0.1:8000/openapi.json`

Complete endpoint reference: [docs/API_REFERENCE.md](docs/API_REFERENCE.md).

---

## Development Roadmap

- [x] **V0.1 — Full-stack foundation:** Monorepo, Flutter V2 conversational UI, FastAPI backend, Supabase 11-table schema + RLS, Dio integration, safety gating.
- [ ] **V0.2 — Diagnostic engine integration:** Review & merge Komal's `feature/diagnostic-engine`, compile C++17 binary, wire `SubprocessEngineBridge`, import reviewed fault catalog.
- [ ] **V0.3 — Multimodal AI integration:** Optional Gemini explanations strictly grounded in reviewed rules and user observations.
- [ ] **V0.4 — Private beta validation:** On-device Android QA, real screenshots, PDF handover export, safety audit.
- [ ] **V1.0 — First production release:** Hardened deployment, Redis/edge rate limiting, monitoring, backup & incident procedures.

See [docs/DEVELOPMENT_ROADMAP.md](docs/DEVELOPMENT_ROADMAP.md) for acceptance criteria.

---

## Team

| Member | Role | GitHub | Ownership |
| --- | --- | --- | --- |
| **Aryan Kashyap** | Mobile, Backend & AI Engineering | [@Aryankashyapnit](https://github.com/Aryankashyapnit) | `mobile/`, `backend/` |
| **Komal Singh** | Diagnostic Engineering & C++ Development | [@komalsingh1792007-jpg](https://github.com/komalsingh1792007-jpg) | `engine/` |

---

## Security, Safety and Privacy

- RepairLens provides **informational guidance only** — it does **not** issue certified repair diagnoses.
- Users are never encouraged to open sealed devices or handle damaged lithium-ion batteries.
- Session tokens are SHA-256 hashed server-side; photos require explicit consent and magic-byte validation.
- Report vulnerabilities privately per [SECURITY.md](SECURITY.md).

---

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) and [docs/TEAM_WORKFLOW.md](docs/TEAM_WORKFLOW.md) for branching, PR review, and `CODEOWNERS` rules.

---

## License

**Proprietary — Private Repository.** No open-source license has been granted. All rights remain with the repository owners pending formal licensing decisions.
