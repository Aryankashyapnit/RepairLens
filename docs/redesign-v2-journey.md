# RepairLens V2 Redesign — Conversation-First Assistant

> **Status:** Design Review (no Flutter code changed yet — awaiting approval)  
> **Stitch V2 Project:** `RepairLens V2 - Conversation-First Assistant` (`projects/14915943746685833693`)  
> **Stitch V2 Design System:** `assets/3509914778692760319`  
> **Branch:** `feature/mobile-app`  
> **Komal's `engine/` directory:** Untouched

## 1. What Changed (V1 → V2)

| Aspect | V1 (Form-First) | V2 (Conversation-First Consumer AI) |
| --- | --- | --- |
| **Home Screen** | Dashboard with hero card & Start Diagnosis buttons | Problem-input-first canvas: *"What's happening with your phone?"* + natural-language composer (Camera & Gallery attachments + Send) + 2×3 quick-issue cards |
| **Iconography** | Included medical-style `Stethoscope` icon | Smartphone & engineering Lucide icons only (`Smartphone`, `BatteryCharging`, `Zap`, `Thermometer`, `Volume2`, `Aperture`, `Cpu`, `Wrench`, `Scan`, `ShieldCheck`) |
| **Safety Check** | Standalone multi-card form page (Step 2/4) | Mandatory **inline safety card** inside the conversation *before* any troubleshooting step — answering *"Yes, I see one"* immediately routes to Critical Safety Stop |
| **Device Selection** | Separate brand/model screen before safety | Conversational quick-chips *inside* chat (`Pixel 8`, `iPhone 15`, `Galaxy S23`, **`Choose manually`**, **`I don't know my device`**) |
| **Follow-up Questions** | Technical `"Step 4 of 4"` card form | Calm chat thread asking **one focused question at a time** with tap-friendly quick-reply pills OR free-text reply |
| **Results** | Technical report card layout | Structured consumer-friendly result: **Visible Observations**, **Possible Causes** (honest engine-pending state, zero `%` scores), **Reviewed Safe Guidance**, **Professional Referral** |
| **Bottom Navigation** | 4 tabs (`Home`, `Diagnose`, `History`, `Settings`) | Simplified **3 tabs**: **`Home` | `Scan` | `History`** |
| **Settings Access** | Bottom nav tab | Moved to **top-right circular gear button** on `Home` and `History` |
| **Consumer Settings** | Contained dev-only *"Simulate offline banner"* toggle | Dev-only toggles **removed**; clean consumer settings & privacy only |

## 2. Stitch V2 Screen Index

| # | Screen | Route (proposed) | Stitch Screen ID |
| --- | --- | --- | --- |
| 1 | Problem-Input-First Home (Light) | `/home` | `a70d8efc965642098e72cf9d5d75530d` |
| 2 | Conversational Diagnosis — Inline Safety & Device ID | `/assistant` | `7b067cd1ee6542c98ba643a68e98b47e` |
| 3 | Conversational Diagnosis — One Question at a Time | `/assistant` | `d842d64155974b429abb84fd72ebac27` |
| 4 | Structured Diagnostic Result | `/assistant/summary` | `00713ad5296e44a8b36956c316e340b` |
| 5 | Scan Tab — Optional Guided Camera | `/scan` | `651fa967695b497eb09b59b7c5cc0f1d` |
| 6 | Critical Safety Stop | `/safety/critical` | `bf39add7642a4bc3b7d7be3d2916cbad` |
| 7 | History — Past Conversations & Reports | `/history` | `8d15184966c443de82e4b0ce3880fa23` |
| 8 | Consumer Settings & Privacy | `/settings` | `4a13eb40d10a4f629b0931f91eb52173` |
| 9 | Dark Mode Problem-Input-First Home | `/home` (dark) | `678a2bb2f4624976b0eae3cc7ffcf895` |

## 3. Revised User Journey

```mermaid
flowchart TD
    H["Home (Problem-Input-First)\nNatural-language box + Camera/Gallery + 6 Quick Issues\n3-Tab Nav: Home | Scan | History · Settings top-right"]
    S["Scan Tab (Optional Camera)\nEngineering frame · Gallery · Ask in chat"]
    HI["History Tab\nPast conversations & safety stops"]
    ST["Settings & Privacy\n(Top-right gear · No dev toggles)"]

    C1["Assistant Chat: Inline Mandatory Safety Check\n'Are you noticing swelling, smoke, idle heat, or liquid?'"]
    CRIT["Critical Safety Stop (No bottom nav)\nCalm urgent red screen · 4 safe steps · Certified repair referral"]
    C2["Assistant Chat: Device ID\nQuick chips · Choose manually · I don't know my device"]
    C3["Assistant Chat: One Question at a Time\nQuick-reply pills or natural-language reply"]
    RES["Structured Diagnostic Summary\n1. Visible Observations\n2. Possible Causes (no fake %)\n3. Reviewed Safe Guidance\n4. Professional Referral"]
    HO["Technician Handover Report\nCopy / export privacy-safe summary"]

    H -->|"Submit text / tap quick issue"| C1
    H -->|"Camera/Gallery attach"| S
    H -->|"Urgent safety link"| CRIT
    H -->|"Top-right gear"| ST
    HI -->|"Top-right gear"| ST
    S -->|"Use photo"| C1
    S -->|"Ask in chat"| C1

    C1 -->|"Yes, I see one"| CRIT
    C1 -->|"No, none of these"| C2
    C2 --> C3
    C3 -->|"Idle thermal hazard"| CRIT
    C3 -->|"Finished Q&A"| RES
    RES -->|"Prepare handover"| HO
    RES -->|"Save"| HI
    CRIT -->|"Save safety summary"| HI
    CRIT -->|"Back to Home"| H
```

## 4. What Will Be Preserved During Flutter Implementation
- Mandatory safety gating (`safetyCheckPassed` & `criticalStopTriggered` GoRouter guards)
- Abstract integration interfaces (`DiagnosticEngineClient`, `DiagnosticRepository`, `VisionAnalysisService`, `SessionRepository`, `ReportRepository`) returning honest unavailable states
- Freezed + `json_serializable` domain models
- Local storage (`SharedPreferences`) for onboarding, theme, privacy, and history + `FlutterSecureStorage` stub
- Existing passing test suite, expanded for conversational flow, unknown device, and 3-tab navigation
- Light & Dark themes (`#176B61` / `#3BA396`, `Inter`, Lucide icons)
- Komal's `engine/` directory completely untouched
