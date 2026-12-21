# RepairLens Mobile Navigation Flow & Stitch Screen Index

## 1. Stitch Screen Inventory

Project: **RepairLens Mobile App** (`projects/12827865632309624001`)  
Design System: **RepairLens Design System** (`assets/13752608935587620684`)

| # | Screen Name | Route | Bottom Nav | Stitch Screen ID |
| --- | --- | --- | --- | --- |
| 1 | Splash Screen | `/splash` | Hidden | `138849d542dd4f279a05fdc6fc6c5df9` |
| 2 | Onboarding | `/onboarding` | Hidden | `8c7a713071ec452982db6077e8b92e81` |
| 3 | Home Dashboard | `/home` | `Home` | `badf03e226834d0a8580dfef156d37a9` |
| 4 | Device Brand & Model Selection | `/diagnose/device` | Hidden | `556bac48563f403d997a84683bc243bf` |
| 5 | Mandatory Safety Assessment | `/diagnose/safety-check` | Hidden | `9bd6b324d0e449a2be9d7c6a221e0159` |
| 6 | Symptom Selection | `/diagnose/symptoms` | Hidden | `f35dcdd12b9d4331847fbd4e56cd67cb` |
| 7 | AI Camera Scanner (Optional) | `/diagnose/camera` | Hidden | `b936b16a1a014688b22d09f1c9be689d` |
| 8 | Image Preview | `/diagnose/camera/preview` | Hidden | `264281eda8c64b70961e0f72945ee7e2` |
| 9 | Interactive Diagnostic Questionnaire | `/diagnose/questionnaire` | Hidden | `44dff757073b4f9fa8a957d830baae2b` |
| 10 | Diagnostic Report | `/diagnose/report` | Hidden | `6f2ce63c7c164710b6b25d8a2d21b544` |
| 11 | Critical Safety Warning | `/safety/critical` | Hidden | `bd7d7335a5c042d5b4cd684f9419a990` |
| 12 | Technician Handover Report | `/report/handover` | Hidden | `e63e82859a354992856f4c18f0b7f50b` |
| 13 | Diagnostic History | `/history` | `History` | `9e86239b0c0f40fba3be22a74b685f12` |
| 14 | Settings & Privacy | `/settings` | `Settings` | `040d99f674a84761a18adad2ef2d3cb4` |
| Ref | States & Dark Mode Reference | *(design spec)* | N/A | `c051ad9b3f9e44678859d6c66c04571c` |

## 2. Primary Navigation Flow

```mermaid
flowchart TD
    S1["1. Splash Screen"] --> S2["2. Onboarding (first launch)"]
    S1 --> S3["3. Home Dashboard"]
    S2 --> S3

    S3 -->|"Start Diagnosis / Text-Only"| S4["4. Device Selection (Step 1/4)"]
    S3 -->|"View guide"| S11["11. Critical Safety Warning"]
    S3 -->|"History tab"| S13["13. Diagnostic History"]
    S3 -->|"Settings tab"| S14["14. Settings & Privacy"]

    S4 --> S5["5. Mandatory Safety Check (Step 2/4)"]
    S5 -->|"Any hazard = YES"| S11
    S5 -->|"All hazards = NO"| S6["6. Symptom Selection (Step 3/4)"]

    S6 -->|"Text-only path"| S9["9. Questionnaire (Step 4/4)"]
    S6 -->|"Optional camera"| S7["7. AI Camera Scanner"]
    S7 -->|"Capture / Gallery"| S8["8. Image Preview"]
    S7 -->|"Skip — Text Only"| S9
    S8 -->|"Retake"| S7
    S8 -->|"Use Photo / Skip"| S9

    S9 -->|"Idle thermal hazard"| S11
    S9 -->|"Complete Q&A"| S10["10. Diagnostic Report"]

    S10 -->|"Create Handover"| S12["12. Technician Handover"]
    S10 -->|"Save to History"| S13
    S11 -->|"Save Warning Summary"| S13
    S11 -->|"Return Home"| S3
    S13 -->|"Open session"| S10
    S13 -->|"Open critical log"| S11
```

## 3. Navigation Rules & Guardrails

1. **Unbypassable safety gate:** Tapping *Start Diagnosis*, *Text-Only Diagnosis*, or *AI Camera Scan* from Home always routes through **Step 1 (Device)** and **Step 2 (Mandatory Safety Assessment)** before Symptom Selection or Camera capture.
2. **Immediate critical interrupt:** Answering `Yes` to any hazard in Screen 5 (or selecting an active idle thermal hazard in Screen 9) navigates straight to **Screen 11 (Critical Safety Warning)** with the bottom nav bar hidden.
3. **Text-only parity:** Users can skip Screen 7/8 at any point (or enable *"Text-only mode by default"* in Settings) and land directly in Screen 9 with identical diagnostic structure.
4. **Top-level tabs:** Bottom navigation (`Home`, `Diagnose`, `History`, `Settings`) appears only on top-level screens (`3`, `13`, `14`) to keep focused multi-step flows distraction-free.
5. **No fake results:** Until backend and engine integration is wired up, UI prototypes must label sample data clearly as `"Draft preview"` / `"Sample"` and never display fabricated diagnostic percentages.
