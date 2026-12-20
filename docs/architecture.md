# RepairLens Architecture

## 1. High-Level Overview

RepairLens is organized as a modular monorepo with strict ownership boundaries so Aryan and Komal can develop in parallel without merge conflicts.

```text
┌────────────────────────────────────────────────────────────────┐
│                  Flutter Mobile App (mobile/)                  │
│                        Owner: Aryan                            │
└───────────────────────────────┬────────────────────────────────┘
                                │ HTTPS / JSON REST API
                                ▼
┌────────────────────────────────────────────────────────────────┐
│                FastAPI Backend API (backend/)                  │
│                        Owner: Aryan                            │
│                                                                │
│  ┌──────────────────────┐    ┌──────────────────────────────┐  │
│  │  engine_bridge.py    │    │        ai_service.py         │  │
│  │  (subprocess / IPC)  │    │  (optional AI explanations)  │  │
│  └──────────┬───────────┘    └──────────────────────────────┘  │
└─────────────┼──────────────────────────────────────────────────┘
              │ JSON Contract (stdin/stdout or shared library)
              ▼
┌────────────────────────────────────────────────────────────────┐
│          C++17 Rule-Based Diagnostic Engine (engine/)          │
│                        Owner: Komal                            │
│                                                                │
│  ┌──────────────────────┐    ┌──────────────────────────────┐  │
│  │  DiagnosticEngine    │───▶│  JSON Knowledge Base         │  │
│  │  (rule evaluator)    │    │  (schema.json, rules.json)   │  │
│  └──────────────────────┘    └──────────────────────────────┘  │
└────────────────────────────────────────────────────────────────┘
```

## 2. Module Responsibilities

### `mobile/` (Aryan)
- Cross-platform Flutter client (Android, iOS, web/Windows targets scaffolded).
- Captures user-reported device metadata and symptoms.
- Displays structured diagnostic findings returned by the backend.

### `backend/` (Aryan)
- Python FastAPI service exposing versioned REST endpoints (`/api/v1/...`).
- Validates incoming requests and delegates deterministic fault evaluation to `engine/`.
- Hosts the optional AI service boundary (`app/services/ai_service.py`) to turn structured rule findings into user-friendly explanations when configured.

### `engine/` (Komal)
- Standalone C++17 library and CLI executable with zero dependency on Flutter or FastAPI.
- Loads rules conforming to `engine/knowledge_base/schema.json`.
- Evaluates symptoms deterministically and returns structured findings (`rule_id`, `probable_cause`, `severity`, `recommended_checks`).

## 3. Proposed Integration Contract (Draft)

Input (backend → engine):
```json
{
  "device_model": "string",
  "symptoms": ["rapid_battery_drain"]
}
```

Output (engine → backend):
```json
{
  "status": "ok",
  "findings": [
    {
      "rule_id": "BAT-001",
      "probable_cause": "string",
      "severity": "low | medium | high",
      "recommended_checks": ["string"]
    }
  ]
}
```

*This contract is a draft and should be finalized jointly via PR before full feature implementation.*

## 4. Non-Goals for Initial Setup
- No authentication, database, or AI provider calls are implemented yet.
- No production diagnostic rules are populated yet (`rules.example.json` is illustrative only).
