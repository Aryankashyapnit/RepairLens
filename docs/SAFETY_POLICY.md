# RepairLens Safety Policy

## Mandatory Hazard Screening
Every diagnostic session screens for five critical conditions before troubleshooting continues:
1. Battery swelling or lifted screen
2. Smoke, burning smell, or sparks
3. Overheating while idle / screen off
4. Recent liquid exposure
5. Exposed sharp glass or cracked back

In addition, free-text inputs (initial prompt, symptom notes, conversational turns) are scanned deterministically for hazard keywords (`swollen`, `smoke`, `spark`, `fire`, `burning smell`, `hot while idle`, `water damage`, `submerged`, etc.).

## Enforcement
- **Mobile:** `GoRouter` redirect guard blocks `/diagnose/symptoms`, `/diagnose/camera`, and `/diagnose/questionnaire` until `safetyCheckPassed == true`. Any hazard routes straight to the bottom-nav-free **Critical Safety Stop** screen.
- **Backend:** Returns `409 critical_safety_stop` on downstream endpoints whenever a session is stopped or unscreened.
- **Approved-Action Filter:** Strips unsafe DIY terms (`pry open`, `open the back`, `remove the battery`, `puncture`, `heat gun`, `solder`, `short circuit`, `bypass fuse`).

## Disclaimer
RepairLens provides **informational guidance only** and does **not** replace certified repair technicians or emergency services.
