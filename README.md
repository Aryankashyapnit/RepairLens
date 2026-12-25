<div align="center">

<img src="docs/assets/readme-banner.svg" alt="RepairLens Banner" width="100%" />

**Scan Anything. Understand the Problem.**

Universal safety-first electrical and electronic device diagnostic assistant combining a **Flutter** conversational mobile app, a **Python FastAPI** backend on **Render**, **Supabase PostgreSQL**, **Gemini multimodal vision**, and a native **C++17** diagnostic engine.

[![RepairLens CI](https://github.com/Aryankashyapnit/RepairLens/actions/workflows/ci.yml/badge.svg?branch=feature%2Frepairlens-v1-completion)](https://github.com/Aryankashyapnit/RepairLens/actions/workflows/ci.yml)
![Flutter](https://img.shields.io/badge/Flutter-3.x-C34F24?logo=flutter&logoColor=white)
![FastAPI](https://img.shields.io/badge/FastAPI-0.115+-009688?logo=fastapi&logoColor=white)
![Supabase](https://img.shields.io/badge/Supabase-PostgreSQL-3ECF8E?logo=supabase&logoColor=white)
![C++17](https://img.shields.io/badge/Engine-C%2B%2B17-00599C?logo=cplusplus&logoColor=white)
![Render](https://img.shields.io/badge/Deploy-Render%20Free-46E3B7?logo=render&logoColor=black)

</div>

---

## ✨ What Makes RepairLens Different

- **Problem-Input-First UX:** Describe your phone issue in plain language, attach an optional photo, or tap a common-issue card (*Battery drain, Won't charge, Screen or touch, Overheating, Speaker or mic, Camera issue*).
- **Mandatory Safety Gating:** Screens for critical lithium-ion hazards (swelling, smoke, idle overheating, liquid exposure, exposed glass) *before* and *during* troubleshooting — immediately interrupting with a high-contrast **Critical Safety Stop** screen.
- **No Fake Certainty Scores:** Never fabricates diagnostic accuracy percentages. Clearly separates **confirmed user-reported observations** from **possible causes** and honest service-unavailable states.
- **Text-Only Parity:** Camera scanning is strictly optional; every diagnostic flow works end-to-end without camera permissions.
- **Technician Handover Ready:** Generates clean, privacy-safe plain-text summaries for certified repair shops.

---

## 🏗️ Architecture

```mermaid
flowchart LR
    Mobile["Flutter App (mobile/)<br/>HTTPS + Mobile Data"] -->|"Bearer + X-Beta-Invite"| API["FastAPI on Render Free Docker<br/>(backend/Dockerfile)"]
    API -->|"Deterministic Gate"| Safety["Electrical & Battery Safety Gate"]
    API -->|"PostgreSQL + RLS"| DB["Supabase (Sessions & Beta Invites)"]
    API -->|"JSON stdin/stdout"| Engine["C++17 Engine (engine/)<br/>182 KB Records (32 Reviewed)"]
    API -->|"Multimodal + OCR"| Gemini["Gemini 2.5 Flash"]
```

---

## 👥 Team & Ownership

| Area | Directory | Owner | Active Branch |
| --- | --- | --- | --- |
| Mobile App (Flutter V2) | `mobile/` | [@Aryankashyapnit](https://github.com/Aryankashyapnit) | `feature/mobile-app` |
| Backend API & Supabase | `backend/` | [@Aryankashyapnit](https://github.com/Aryankashyapnit) | `feature/backend` |
| Fullstack Integration | `mobile/`, `backend/` | [@Aryankashyapnit](https://github.com/Aryankashyapnit) | `feature/fullstack-integration` |
| C++ Diagnostic Engine & KB | `engine/` | [@komalsingh1792007-jpg](https://github.com/komalsingh1792007-jpg) | `feature/diagnostic-engine` |

---

## 🌐 Cloud Deployment & Private Beta
- **Live Cloud API:** `https://repairlens-api.onrender.com` (Render Free Docker Web Service via [render.yaml](render.yaml))
- **Distribution & Tester Guide:** See [docs/PRIVATE_BETA_DISTRIBUTION_GUIDE.md](docs/PRIVATE_BETA_DISTRIBUTION_GUIDE.md) for APK installation, Private Beta Access setup, and feedback collection.
- **Security Policy:** See [SECURITY.md](SECURITY.md).

---

## 📁 Repository Structure

```text
RepairLens/
├── mobile/          # Flutter V2 conversation-first app (Riverpod, GoRouter, Dio, Freezed)
├── backend/         # FastAPI REST API, safety/security middleware, Supabase migrations & scripts
├── engine/          # Standalone C++17 rule-based diagnostic engine & knowledge base
├── docs/            # Design system, user journey, engine contract, implementation reports
├── .github/         # CODEOWNERS and pull request template
├── .env.example     # Environment variable template (never commit .env)
├── CONTRIBUTING.md  # Collaboration & commit conventions
└── README.md
```

---

## 🚀 Quick Start

### 1. Environment Setup
Copy `.env.example` to `backend/.env` and configure local values. **Never commit `.env`, API keys, or service secrets.**

### 2. Backend (`backend/`)
```powershell
cd backend
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
uvicorn app.main:app --reload --host 127.0.0.1 --port 8000
```
- Health & integration status: `http://127.0.0.1:8000/api/v1/health`
- Interactive OpenAPI docs: `http://127.0.0.1:8000/docs`
- Run tests: `pytest -v`

### 3. Mobile (`mobile/`)
```powershell
cd mobile
flutter pub get
flutter analyze
flutter test
flutter run --dart-define=REPAIRLENS_API_BASE_URL=http://127.0.0.1:8000
```
> For a physical Android device over USB, run `adb reverse tcp:8000 tcp:8000` before launching.

### 4. C++ Engine (`engine/`)
```powershell
cd engine
cmake -S . -B build
cmake --build build
ctest --test-dir build --output-on-failure
```

---

## 📊 Current Project Status

| Component | Status |
| --- | --- |
| Flutter V2 Conversation-First UI | ✅ Implemented, analyzed (`0` issues), tests passing (`8/8`), debug APK built |
| FastAPI Backend Foundation | ✅ Implemented, pytest passing (`28/28`), HTTP pooling, circuit breaker & safety gates active |
| Supabase PostgreSQL Schema & CRUD | ✅ Migrations `001` + `002_content_reviews.sql` applied, live persistence & deletion verified |
| C++17 Diagnostic Engine (`engine/`) | ✅ Repaired & built (`ctest` `1/1`, `beta_eval_v3.json` `6/6` safety stop, `19/19` top-3 hit, `0` prohibited actions) |
| Gemini Multimodal Integration | ✅ `gemini-3.5-flash-lite` text & vision verified live; `report_total` p95 optimized to `4.43s` (`< 15s` target) |
| Physical Device Beta Walkthrough | ✅ Verified on `V2321` (`10BD9N1RCN00057`) via `adb reverse` (`Apple iPhone 15` live C++17 + Gemini report) |

---

## 📚 Documentation

- [Cloud Deployment Readiness Report](docs/CLOUD_DEPLOYMENT_READINESS_REPORT.md)
- [Controlled Private Beta Release Readiness Report](docs/REPAIRLENS_BETA_RELEASE_READINESS.md)
- [Universal Enhancements Validation Report](docs/ENHANCEMENTS_VALIDATION_REPORT.md)
- [Real-World Multi-Device Test Report](docs/REAL_WORLD_DEVICE_TEST_REPORT.md)
- [Universal Platform Validation Report](docs/UNIVERSAL_PLATFORM_VALIDATION_REPORT.md)
- [Universal Device Diagnostic Platform Architecture](docs/UNIVERSAL_PLATFORM_ARCHITECTURE.md)
- [Controlled Cloud Deployment Guide](docs/CLOUD_DEPLOYMENT_GUIDE.md)
- [Performance Optimization & Beta Validation Report](docs/PERFORMANCE_AND_BETA_VALIDATION_REPORT.md)
- [Final Beta Readiness Report](docs/FINAL_BETA_READINESS_REPORT.md)
- [Architecture Overview](docs/architecture.md)
- [V2 Conversation-First Redesign & Journey](docs/redesign-v2-journey.md)
- [Design System & Tokens](docs/design-system.md)
- [C++ Engine JSON Contract (v1.0.0)](docs/engine-contract-v1.md)
- [Fullstack Integration Report](docs/fullstack-integration-report-v1.md)
- [Git Workflow & Branch Conventions](docs/git-workflow.md)
- [Contributing Guide](CONTRIBUTING.md)

---

## 🔒 Safety & Privacy

- RepairLens provides **informational guidance only** and does not replace certified repair professionals.
- Never open sealed smartphones or handle damaged lithium-ion batteries.
- No Supabase service keys, API keys, or `.env` files are stored in the Flutter app or Git history.
