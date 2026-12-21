# C++ Diagnostic Engine JSON Contract (`v1.0.0`)

- **Engine Owner:** Komal (`engine/`)
- **Backend Owner:** Aryan (`backend/`)
- **Adapter:** `backend/app/services/engine_bridge.py` (`SubprocessEngineBridge` / `UnavailableEngineBridge`)
- **Fixtures:** `backend/tests/fixtures/engine_contract_v1/`

## 1. Execution Model (`SubprocessEngineBridge`)
- Invokes the compiled executable with **no shell** (`shell=False`), passing UTF-8 JSON on **`stdin`**.
- Reads UTF-8 JSON from **`stdout`**.
- Default timeout: **`5.0` seconds**.
- Non-zero exit code, timeout, `OSError`, or malformed JSON on `stdout` **must** map cleanly to `status: "error"` (never crash FastAPI or leak stack traces).
- Missing executable path maps cleanly to `status: "unavailable"`.

## 2. Request Schema (`EngineSymptomInput`)

```json
{
  "contract_version": "1.0.0",
  "device_model": "Google Pixel 8",
  "symptoms": ["rapid_battery_drain", "unusually_warm"],
  "questionnaire_answers": {
    "onset": "past_week",
    "warmth_context": "charging_only"
  }
}
```

| Field | Type | Required | Constraints |
| --- | --- | --- | --- |
| `contract_version` | `string` | Yes | `"1.0.0"` |
| `device_model` | `string` | Yes | Max 120 chars; `"unknown"` when user does not know device |
| `symptoms` | `string[]` | Yes | Canonical symptom identifiers |
| `questionnaire_answers` | `object` | No | `string → string` map of follow-up answers |

## 3. Response Schema (`EngineDiagnosticResult`)

```json
{
  "contract_version": "1.0.0",
  "status": "ok",
  "findings": [
    {
      "rule_id": "RL-BATT-001",
      "probable_cause": "Elevated background power draw or aging lithium-ion cell",
      "severity": "medium",
      "recommended_checks": [
        "Inspect battery usage breakdown in system settings.",
        "Test charging with a certified cable and adapter."
      ]
    }
  ],
  "message": null
}
```

Allowed `status`: `"ok" | "not_implemented" | "unavailable" | "error"`.  
Allowed `severity`: `"low" | "medium" | "high"`.  
**No fabricated accuracy/confidence percentage fields are allowed.**

## 4. Non-Bypassable Backend Safety Guarantee
- Critical safety hazards are evaluated deterministically in `DiagnosticService` **before** `DiagnosticEngineBridge.evaluate()` is ever called.
- When `status == "critical_stop"`, the engine subprocess is **bypassed completely** — engine output can **never** override or clear a safety stop.
- Every `recommended_checks` item returned by the engine passes through `filter_approved_actions()` to strip unsafe DIY disassembly suggestions before reaching the mobile client.
