# C++ Diagnostic Engine JSON Contract (`v1.0.0`)

- **Engine Owner:** Komal (`engine/`)
- **Backend Owner:** Aryan (`backend/`)
- **Status:** Draft v1.0.0 — aligned directly with `engine/include/repairlens/types.hpp` without modifying `engine/`.

## 1. Request Payload (`backend` → `engine`)

Sent over `stdin` (subprocess CLI mode) or FFI wrapper as UTF-8 JSON:

```json
{
  "contract_version": "1.0.0",
  "device_model": "Google Pixel 8",
  "symptoms": [
    "rapid_battery_drain",
    "unusually_warm"
  ],
  "questionnaire_answers": {
    "warmth_context": "charging_only"
  }
}
```

### Field Mapping to C++ (`repairlens::SymptomInput`)
| JSON Field | C++ Field | Required | Notes |
| --- | --- | --- | --- |
| `contract_version` | *(envelope)* | Yes | SemVer string (`"1.0.0"`) |
| `device_model` | `device_model` | Yes | `"Brand Model"` or `"unknown"` |
| `symptoms` | `symptoms` | Yes | Canonical signal keys |
| `questionnaire_answers` | *(optional extension)* | No | Safe to ignore in v1 CLI stub |

## 2. Response Payload (`engine` → `backend`)

Returned on `stdout` as UTF-8 JSON:

```json
{
  "contract_version": "1.0.0",
  "status": "ok",
  "findings": [
    {
      "rule_id": "BAT-001",
      "probable_cause": "Degraded lithium-ion battery cell",
      "severity": "medium",
      "recommended_checks": [
        "Inspect battery usage breakdown in system settings."
      ]
    }
  ],
  "message": null
}
```

### Allowed `status` Values
- `"ok"` — engine evaluated rules and populated `findings`
- `"not_implemented"` — matches current stub in `engine/src/diagnostic_engine.cpp`
- `"unavailable"` — engine binary not configured or unreachable
- `"error"` — engine failed to parse or execute input

### Guardrails
- **Do NOT emit fabricated accuracy or confidence percentages.**
- Recommended checks returned by `engine/` pass through `backend/app/services/safety_service.py`'s approved-action filter before reaching the Flutter client.
- Critical safety hazards are handled deterministically in the backend **before** invoking the engine.
