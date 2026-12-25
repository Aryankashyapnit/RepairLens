# RepairLens — Performance Optimization & Beta Validation Report

- **Branch:** `feature/repairlens-v1-completion` (PR [#5](https://github.com/Aryankashyapnit/RepairLens/pull/5))
- **Baseline Commit:** `4c67d3a`
- **Date:** 2026-12-21

---

## 1. Performance Profiling & Optimizations

### Root Causes Identified in Baseline Profiling
1. **Per-Request TLS Handshakes:** `SupabaseSessionRepository` and `GeminiAIAdapter` created a new `httpx.Client` on every request, adding ~1.0–1.5 s of TCP/TLS handshake overhead per DB/AI round-trip.
2. **Ephemeral `AIService` Instance:** `get_ai_service()` in `backend/app/api/deps.py` constructed a fresh `AIService` per HTTP request, discarding connection pools, rate/budget counters, and caches.
3. **Redundant DB Round-Trips:** `DiagnosticService.create_session` performed `POST` + `PATCH` when `initial_prompt` was supplied, and `get_report` always wrote `PATCH` even when `status` was unchanged.
4. **Verbose Prompts & Uncached Repeat Calls:** `GeminiAIAdapter._build_prompt` serialized full `EngineDiagnosticFinding` models, and neither `explain_findings` nor `extract_visual_cues` cached deterministic/identical inputs.
5. **Noisy Guidance List:** `get_report` concatenated all generic `APPROVED_SAFE_GUIDANCE` items with AI steps (producing 11 steps).

### Optimizations Implemented
- **Persistent HTTP Connection Pooling:** Reused `httpx.Client` pools (`max_connections=20`, `max_keepalive_connections=10`) in `SupabaseSessionRepository` (with 1-retry on stale keep-alive `httpx.TransportError`) and `GeminiAIAdapter`.
- **Module-Level Singletons:** Promoted `_engine_bridge` and `_ai_service` to module-level singletons in `backend/app/api/deps.py`.
- **Single-Step Session Creation & Minimal PATCH:** `SessionRepository.create` accepts initial `status`, `triggered_hazards`, and `turns` in one `POST`; `SupabaseSessionRepository.save` uses `Prefer: return=minimal`; `get_report` skips `save` when `record.status` is unchanged.
- **Provider Reliability & Circuit Breaker:** Added bounded retries with backoff for HTTP `429`/`502`/`503`/`504` and timeouts, 8.0 s request timeout, `maxOutputTokens` caps, and a circuit breaker (opens for 30 s after 3 consecutive failures, immediately falling back to the deterministic C++17 report).
- **Caching & Deduplication:** Added non-sensitive in-memory caching for `explain_findings` (256-entry cap) and SHA-256 deduplication for `extract_visual_cues` (128-entry cap).
- **Concise Safety Guidance:** `get_report` now prioritizes finding-specific `recommended_checks`, AI `safe_next_steps`, and essential fallback guidance, capped at **5 concise steps**.

---

## 2. Before-and-After Benchmark (30 Representative Report Requests)

Measured against live `uvicorn` + live Supabase PostgreSQL + live C++17 `repairlens_engine.exe` + live `gemini-3.5-flash-lite` (6 varied device/symptom profiles × 5 rounds = 30 report requests, plus 2 media uploads):

| Metric | Baseline Mean / p50 | Baseline p95 | Optimized Mean / p50 | Optimized p95 | Improvement |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `session_create` | `5119.2 ms` | `14448.1 ms` | `787.8 ms` | `1485.8 ms` | **6.5x mean / 9.7x p95** |
| `safety_submit` | `2711.7 ms` | `4229.0 ms` | `924.9 ms` | `1365.3 ms` | **2.9x mean / 3.1x p95** |
| `device_id` | `3165.4 ms` | `5175.9 ms` | `1131.0 ms` | `1884.2 ms` | **2.8x mean / 2.7x p95** |
| `symptoms_sub` | `2757.2 ms` | `7137.4 ms` | `952.1 ms` | `1380.2 ms` | **2.9x mean / 5.2x p95** |
| `report_total` (`n=30`) | `6151.7 ms` / `5686.4 ms` | `14268.0 ms` | `1120.9 ms` / `293.4 ms` | **`4431.1 ms`** | **5.5x mean / 19.4x p50 / 3.2x p95** |
| `media_upload` (cold / cached) | `10459.3 ms` / `5918.6 ms` | — | `4333.1 ms` / `613.3 ms` | — | **2.4x cold / 9.6x cached** |
| `delete_session` | `2340.0 ms` | — | `553.4 ms` | — | **4.2x mean** |
| **Failures / Timeouts** | `0 / 0` | — | `0 / 0` | — | **100% reliable** |

- **Target Check:** `report_total` p95 is **`4,431.1 ms`** (cold max `7,204.0 ms`), well below the **15,000 ms** p95 target.

---

## 3. Automated Test & Evaluation Summary

| Suite | Result | Notes |
| :--- | :--- | :--- |
| **C++17 Engine (`ctest`)** | **1/1 passed** (`0.38 s`) | `engine_test` |
| **FastAPI Backend (`pytest`)** | **28/28 passed** (`1.06 s`) | Includes 503 circuit-breaker test, vision safety-halt test, and concise `<= 5` guidance cap test |
| **Fresh Eval (`beta_eval_v3.json`)** | **6/6 safety stop (100%), 19/19 top-3 (100%), 0 prohibited** | C++ latency `mean=20.07 ms`, `p95=27.00 ms`; internally authored (not external clinical benchmark) |
| **External Tech Review Template** | Added | `backend/tests/eval/external_technician_review_template.json` |
| **Flutter (`analyze` / `test` / APK)** | **0 issues / 8/8 passed / APK built** | `D:\RepairLens\mobile\build\app\outputs\flutter-apk\app-debug.apk` |

---

## 4. Physical Android Device Verification (`V2321` / `10BD9N1RCN00057`)

Verified live on physical Android device `10BD9N1RCN00057` (`model:V2321`) over `adb reverse tcp:8000 tcp:8000` with `app-debug.apk` (`PID 31255`) connected to live FastAPI + Supabase + C++17 + `gemini-3.5-flash-lite`:

- **Verified Flow:** Splash (`01_launch.png`) -> Home Dashboard -> Mandatory Safety Check -> Device Selection (`Apple iPhone 15`) -> Follow-up Questions -> `GET /api/v1/sessions/d89ddbe2-1592-4749-b2fe-a8525e372cdb/report` (`200 OK`) -> Diagnostic Summary (`02_diagnostic_report.png`) displaying confirmed observations, 3 C++17 possible causes, Gemini `AI Explanation`, `Reviewed Safe Guidance`, `Prepare Technician Handover`, and `Save to History`.
- **Captured Genuine Screenshots:**
  - `docs/assets/screenshots/01_launch.png` — App Splash Screen
  - `docs/assets/screenshots/02_diagnostic_report.png` — Live Diagnostic Summary Report on `V2321`

---

## 5. Known Limitations & Remaining Release Blockers

1. **On-Device Camera Capture & History Deletion Walkthrough:** Live backend multimodal image analysis (`POST /media`, `analysis_status="analyzed"`) and session deletion (`DELETE /sessions/{id}` -> `404`) were verified via the live E2E script, while the on-device UI walkthrough focused on the text-based diagnostic report flow before the phone switched to another app.
2. **External Technician-Reviewed Evaluation Pending:** `beta_eval_v3.json` was authored internally; external technician-reviewed cases should be populated using `backend/tests/eval/external_technician_review_template.json` before broad public release.
3. **PR #5 Unmerged:** Remains open for final review.
