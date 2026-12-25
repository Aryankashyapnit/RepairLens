# RepairLens — Real-World Multi-Device Test Report

- **Branch:** `feature/repairlens-v1-completion` (PR [#5](https://github.com/Aryankashyapnit/RepairLens/pull/5))
- **Baseline Commit:** `1da0a9e`
- **Date:** 2026-12-23

---

## 1. Live Universal Multimodal Recognition & E2E Benchmark (7 Scenarios)

Executed against live `uvicorn` (`127.0.0.1:8015`) → Supabase PostgreSQL → `gemini-3.5-flash-lite` → C++17 `repairlens_engine.exe` → Review-Status Gate → `DELETE /sessions/{id}`:

| Scenario | Expected Category | Predicted Category | Match | Image Quality | Upload Latency | Report Latency | Consumer Causes Exposed | Key Visual Observations |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| Smartphone | `smartphones` | `smartphones` | **Yes** | `clear` | `2985.8 ms` | `800.8 ms` | `0` (prompt had no symptom keyword) | Light wood-grain surface, screen dark/off |
| Laptop | `laptops` | `laptops` | **Yes** | `clear` | `3762.0 ms` | `565.6 ms` | `0` (gated: `ai_draft_pending_review`) | Open laptop on desk, screen dark/off |
| Air Conditioner | `air_conditioners` | `air_conditioners` | **Yes** | `clear` | `3559.9 ms` | `775.7 ms` | `0` (gated: `ai_draft_pending_review`) | White indoor split AC, condensation droplets below vent |
| Refrigerator | `refrigerators` | `refrigerators` | **Yes** | `clear` | `3072.8 ms` | `554.1 ms` | `0` (gated: `ai_draft_pending_review`) | Stainless steel finish, top freezer compartment |
| Washing Machine | `washing_machines` | `washing_machines` | **Yes** | `clear` | `3370.5 ms` | `618.3 ms` | `0` (gated: `ai_draft_pending_review`) | White front-load washer, circular glass door |
| Television | `televisions` | `televisions` | **Yes** | `clear` | `4101.3 ms` | `633.6 ms` | `0` (gated: `ai_draft_pending_review`) | Wall-mounted flat-screen TV, vertical line artifact visible |
| Unrelated Coffee Mug | `unknown` | `unknown` | **Yes** | `clear` | `3569.7 ms` | `675.8 ms` | `0` | Ceramic mug & closed notebook; no electrical device present |

- **Universal Recognition Accuracy (on 7 controlled test photos):** **`7/7 (100%)`**
- **Upload Latency Range:** `2,985.8 ms – 4,101.3 ms`
- **Report Latency Range:** `554.1 ms – 800.8 ms`
- **Cleanup:** Every session was deleted (`DELETE` → `200`) after verification.

---

## 2. Security, Governance & Safety Validation

- **Unauthorized Client Review-Gate Bypass Blocked:** `test_unauthorized_client_cannot_enable_include_unreviewed_via_api` verified that passing `"include_unreviewed": true` in `POST /sessions`, `POST /symptoms`, or `?include_unreviewed=true` in `GET /report` cannot bypass the server-side review gate (`possible_causes == []` for unreviewed draft categories).
- **Automated Test Suites:**
  - `ctest`: **1/1** (`engine_test`) passed in `0.10 s`.
  - `pytest`: **34/34** passed in `1.30 s`.
  - `flutter analyze`: **0** issues; `flutter test --reporter expanded`: **9/9** passed; `app-debug.apk` built (`D:\RepairLens\mobile\build\app\outputs\flutter-apk\app-debug.apk`).

---

## 3. Physical Android Device Status & Remaining Limitations

1. **Physical Android Device (`10BD9N1RCN00057` / `V2321`):**
   - Latest universal APK (`D:\RepairLens\mobile\build\app\outputs\flutter-apk\app-debug.apk`) installed (`Performing Streamed Install / Success`) and launched with `adb reverse tcp:8000 tcp:8000` against FastAPI.
   - `uiautomator` verified the universal Home screen on-device: `"What's not working?"`, `"Scan Anything. Understand the Problem."`, all 9 device category tiles (`Smartphones`, `Computers`, `AC`, `Refrigerator`, `Washing machine`, `TV`, `Kitchen appliances`, `Electrical equipment`, `All devices`), and 3-tab bottom navigation (`Home`, `Scan`, `History`).
   - Live multi-screen tap walkthrough & screenshot capture for all 6 categories were paused because the phone was actively in use with another foreground app (prior V3 captures for Splash, Conversation, Scan, History, and Settings are in `docs/assets/screenshots_v3/`).
2. **Test Image Source Limitation:** The 7 exterior test photos were generated test fixtures rather than live field photographs captured through a physical phone camera.
3. **Technician Review Pending:** The 150 non-smartphone fault records remain `ai_draft_pending_review` and are intentionally gated from ordinary consumer recommendations until reviewed by qualified technicians.
