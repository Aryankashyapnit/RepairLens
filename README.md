<div align="center">

<img src="docs/assets/readme-banner.svg" alt="RepairLens — Intelligent Smartphone Diagnostics" width="100%" />

<br />
<br />

<img src="docs/assets/repairlens-logo.svg" alt="RepairLens logo" width="52" />

<p>
  <strong>Safety-first smartphone diagnostics platform combining conversational AI, computer vision, and rule-based intelligence.</strong>
</p>

<p>
  <img src="https://img.shields.io/badge/Flutter-3.47.6-02569B?style=flat-square&logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart-3.13.5-0175C2?style=flat-square&logo=dart&logoColor=white" alt="Dart" />
  <img src="https://img.shields.io/badge/FastAPI-0.115+-009688?style=flat-square&logo=fastapi&logoColor=white" alt="FastAPI" />
  <img src="https://img.shields.io/badge/Python-3.12-3776AB?style=flat-square&logo=python&logoColor=white" alt="Python" />
  <img src="https://img.shields.io/badge/Supabase-PostgreSQL-3ECF8E?style=flat-square&logo=supabase&logoColor=white" alt="Supabase" />
  <img src="https://img.shields.io/badge/C%2B%2B-17-00599C?style=flat-square&logo=cplusplus&logoColor=white" alt="C++17" />
  <img src="https://img.shields.io/badge/Status-Alpha-102A28?style=flat-square&labelColor=176B61" alt="Alpha" />
</p>

<p>
  <a href="#core-features">Features</a> &nbsp;·&nbsp;
  <a href="#hybrid-diagnostic-architecture">Architecture</a> &nbsp;·&nbsp;
  <a href="#quick-start">Quick Start</a> &nbsp;·&nbsp;
  <a href="#development-roadmap">Roadmap</a> &nbsp;·&nbsp;
  <a href="#team">Team</a>
</p>

</div>

---

## Product Overview

**RepairLens** is a private, Android-first smartphone diagnostic platform that helps users describe hardware issues naturally, pass mandatory safety screening, organize structured evidence, and prepare clean handovers for certified repair technicians.

It combines a **conversation-first Flutter V2 app**, a **FastAPI backend** backed by **Supabase PostgreSQL**, a **standalone C++17 rule-based diagnostic engine**, and **planned multimodal AI explanations** grounded strictly in reviewed rules.

---

## Application Showcase

> No fabricated screenshots or synthetic diagnostic results are included. Real device captures should be stored under `docs/assets/screenshots/` directly from the running Android build.

Planned real captures: `home-light.png`, `home-dark.png`, `assistant-safety.png`, `assistant-question.png`, `camera-scanner.png`, `diagnostic-summary.png`, `critical-safety-stop.png`, and `history.png`.

```powershell
$adb = "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe"
& $adb exec-out screencap -p > docs/assets/screenshots/home-light.png
```

---

## Core Features

| Feature | Status | Details |
| --- | --- | --- |
| Problem-input-first Home | Implemented | Natural-language composer, Camera & Gallery attachments, 6 common-issue cards |
| Conversational diagnosis | Implemented | Inline mandatory safety gate, device ID (catalog / manual / unknown), one question at a time |
| Safety classification & interrupt | Implemented | Structured checks + free-text hazard keyword scanning + `409 critical_safety_stop` |
| Optional camera & media validation | Partially implemented | Camera/gallery picker with consent + backend magic-byte validation (`JPEG`/`PNG`/`WEBP`, ≤5 MiB) |
| Rule-based reasoning (C++17) | In progress | Versioned JSON contract `v1.0.0` ready; Komal's engine work is on `feature/diagnostic-engine` |
| Multimodal AI (Gemini) | Planned | Boundary stub only; deferred until rule engine review completes |
| Diagnostic reports & handover | Implemented | Separates confirmed observations from possible causes; zero `%` scores; plain-text handover copy |
| Privacy & local controls | Implemented | Light/Dark/System themes, text-only default, locked safety check, local history delete, session cascade delete |

---

## How RepairLens Works

1. **Intake** — Describe the issue in plain language, attach an optional photo, or pick a common-issue card.
2. **Mandatory safety check** — Screen for battery swelling, smoke/sparks, idle overheating, liquid exposure, or exposed glass. Any hazard halts normal flow immediately.
3. **Device identification** — Pick a known model, enter manually, or select *"I don't know my device"*.
4. **Guided evidence** — Answer one focused question at a time via quick-reply pills or free text (continuous hazard scanning active).
5. **Structured summary** — Review **Visible Observations**, **Possible Causes** *(honest unavailable state until engine connects)*, **Reviewed Safe Guidance**, and **Professional Referral**.
6. **Handover or save** — Copy a privacy-safe technician summary or save locally to History.

---

## Hybrid Diagnostic Architecture

```mermaid
flowchart LR
    M["Flutter V2 App\n(mobile/ · Implemented)"] -->|"HTTPS / Dio + Bearer Token"| B["FastAPI Backend\n(backend/ · Implemented)"]
    B -->|"PostgREST / Service Key"| S["Supabase PostgreSQL\n(11 Tables + RLS · Verified)"]
    B -.->|"JSON Contract v1.0.0\n(Adapter Ready)"| E["C++17 Rule Engine\n(engine/ · feature/diagnostic-engine)"]
    B -.->|"Planned"| AI["Gemini Multimodal AI\n(Not Enabled)"]
```

```mermaid
flowchart TD
    IN["User Issue Intake"] --> SG{"Safety Gate"}
    SG -->|"Hazard = YES"| STOP["Critical Safety Stop\n(409 · High-Contrast Interrupt)"]
    SG -->|"Safe"| DEV["Device ID & One-Question Q&A"]
    DEV -->|"Hazard detected"| STOP
    DEV -->|"Complete"| ENG["C++ Engine Adapter\n(Returns honest unavailable if unset)"]
    ENG --> FILT["Approved-Action Filter"]
    FILT --> OUT["Structured Summary & Handover"]
```

Additional sequence, Supabase, and future AI diagrams live in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) and [docs/engine-contract-v1.md](docs/engine-contract-v1.md).

---

## Technology Stack

| Layer | Technologies |
| --- | --- |
| **Mobile** | Flutter 3.47.6, Dart 3.13.5, Riverpod 3.5, GoRouter 18.2, Dio 5.11, Freezed, `json_serializable`, `flutter_secure_storage`, `shared_preferences`, `lucide_icons_flutter`, `image_picker`, `permission_handler` |
| **Backend** | Python 3.12, FastAPI, Uvicorn, Pydantic v2, `pydantic-settings`, `httpx`, `python-multipart` |
| **Database** | Supabase PostgreSQL (11 tables, RLS, `pgcrypto`, cascade delete, TTL expiry helper) |
| **Engine** | C++17, CMake, JSON knowledge base (`engine/`) |
| **AI / Vision** | Gemini multimodal AI *(planned)*, OpenCV *(planned)* |
| **QA & CI** | `flutter analyze`, `flutter test`, `pytest`, GitHub Actions (`.github/workflows/ci.yml`) |

---

## Development Progress

| Milestone | Status | Verification |
| --- | --- | --- |
| Flutter mobile application | **Completed** | `flutter analyze` (0 issues), `flutter test` (8/8 passed), debug APK built |
| FastAPI backend | **Completed** | `pytest` (11/11 passed), structured JSON logging, OpenAPI verified |
| Supabase connection | **Completed** | 11-table schema applied, RLS active, live CRUD verified (`POST` → `DELETE`) |
| Full-stack API integration | **Completed** | Dio client wired to all 10 `/api/v1` endpoints on `main` (`2a15c57`) |
| C++ diagnostic engine | **In progress** | Contract `v1.0.0` & adapter ready; Komal's work preserved on `feature/diagnostic-engine` |
| Gemini multimodal integration | **Planned** | Not enabled yet; deferred until engine review |
| Physical device verification | **Partially verified** | V2 UI installed & launched on `V2321` (Android 15); live USB `adb reverse` API pass pending reconnect |
| Safety validation | **Completed (automated)** | Client GoRouter guard + backend `409` interrupt + approved-action filter tested |
| Private beta | **Planned** | Awaits engine merge, reviewed catalog import, and beta QA |

---

## Repository Structure

```text
RepairLens/
├── .github/                 # CODEOWNERS, PR/issue templates, CI workflow
├── backend/                 # FastAPI API, Supabase migration, catalog validator, tests
├── docs/
│   ├── assets/              # Custom logo SVG, README banner SVG, 1280×640 PNG social preview
│   └── *.md                 # Product, architecture, API, DB, safety, privacy & setup docs
├── engine/                  # Komal's C++17 diagnostic engine & knowledge base (untouched)
├── mobile/                  # Flutter V2 conversation-first mobile application
├── .env.example             # Configuration template (no real secrets)
├── CHANGELOG.md
├── CONTRIBUTING.md
├── SECURITY.md
└── README.md
```

---

## Quick Start

```powershell
# 1. Backend
cd backend
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
copy ..\.env.example .env   # Fill local Supabase values; never commit .env
uvicorn app.main:app --reload --host 127.0.0.1 --port 8000

# 2. Mobile (new terminal)
cd mobile
flutter pub get
flutter run --dart-define=REPAIRLENS_API_BASE_URL=http://127.0.0.1:8000

# 3. Physical Android device over USB (optional)
$adb = "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe"
& $adb reverse tcp:8000 tcp:8000
```

For full Windows, Supabase, and C++ setup instructions, see [docs/LOCAL_SETUP.md](docs/LOCAL_SETUP.md).

---

## API Documentation

When FastAPI is running locally:
- **Swagger UI:** `http://127.0.0.1:8000/docs`
- **ReDoc:** `http://127.0.0.1:8000/redoc`
- **OpenAPI JSON:** `http://127.0.0.1:8000/openapi.json`

Endpoint contracts, Bearer token auth, and error format: [docs/API_REFERENCE.md](docs/API_REFERENCE.md).

---

## Testing and Verification

| Check | Result | Commit / Date |
| --- | --- | --- |
| `flutter analyze --no-pub` | **0 issues** | `2a15c57` · 2026-12-21 |
| `flutter test --no-pub` | **8 / 8 passed** | `2a15c57` · 2026-12-21 |
| `pytest -v` | **11 / 11 passed** (`0.51s`) | `2a15c57` · 2026-12-21 |
| Live FastAPI → Supabase CRUD | **Verified** | `5222082` · 2026-12-21 |
| `flutter build apk --debug` | **Built** (`31.5s`) | `7a91201` · 2026-12-21 |
| C++ engine `ctest` | **Unverified locally** (no C++17 compiler installed) | `engine/` |

---

## Development Roadmap

- **V0.1 — Full-stack foundation** *(Completed)*: Flutter V2 UI, FastAPI backend, Supabase schema + RLS, Dio integration, safety gating.
- **V0.2 — Diagnostic engine integration** *(In progress)*: Merge `feature/diagnostic-engine`, compile C++17 binary, wire `SubprocessEngineBridge`, import reviewed fault catalog.
- **V0.3 — Multimodal AI integration** *(Planned)*: Optional Gemini explanations grounded strictly in reviewed rules.
- **V0.4 — Private beta validation** *(Planned)*: Full Android device QA, genuine screenshots, PDF handover export.
- **V1.0 — First production release** *(Planned)*: Hardened deployment, Redis/edge rate limiting, backups, monitoring.

Detailed acceptance criteria: [docs/DEVELOPMENT_ROADMAP.md](docs/DEVELOPMENT_ROADMAP.md).

---

## Team

<table>
  <tr>
    <td align="center" width="50%">
      <a href="https://github.com/Aryankashyapnit">
        <img src="https://github.com/Aryankashyapnit.png?size=120" width="96" height="96" alt="Aryan Kashyap" />
        <br />
        <strong>Aryan Kashyap</strong>
      </a>
      <br />
      <sub>Mobile, Backend &amp; AI Engineering</sub>
      <br />
      <a href="https://github.com/Aryankashyapnit">@Aryankashyapnit</a>
    </td>
    <td align="center" width="50%">
      <a href="https://github.com/komalsingh1792007-jpg">
        <img src="https://github.com/komalsingh1792007-jpg.png?size=120" width="96" height="96" alt="Komal Singh" />
        <br />
        <strong>Komal Singh</strong>
      </a>
      <br />
      <sub>Diagnostic Engineering &amp; C++ Development</sub>
      <br />
      <a href="https://github.com/komalsingh1792007-jpg">@komalsingh1792007-jpg</a>
    </td>
  </tr>
</table>

Technical ownership and review rules live in [CONTRIBUTING.md](CONTRIBUTING.md) and [docs/TEAM_WORKFLOW.md](docs/TEAM_WORKFLOW.md).

---

## Security and Safety

- RepairLens provides **informational guidance only** and never replaces certified repair professionals.
- Never open sealed smartphones or handle damaged lithium-ion batteries.
- Session tokens are SHA-256 hashed server-side; photos require explicit consent and magic-byte validation.
- No service keys or `.env` files are stored in the Flutter app or Git history. See [SECURITY.md](SECURITY.md).

---

## Contributing

Please read [CONTRIBUTING.md](CONTRIBUTING.md) and [docs/TEAM_WORKFLOW.md](docs/TEAM_WORKFLOW.md) before opening a pull request. This is a **private proprietary repository** — no open-source license has been granted.
