# RepairLens V1 Private Beta Distribution Guide

## 1. Distribution Package
- **Artifact:** `mobile/build/app/outputs/flutter-apk/app-release.apk` (`20.3 MB`, ARM64 release build, `versionCode 2002`)
- **Cloud Backend:** `https://repairlens-api.onrender.com` (Render Free Docker Web Service, `$0/month`)
- **Security Guarantee:** Zero API keys, Supabase service keys, or shared beta invite secrets are embedded in the APK.

---

## 2. Tester Installation Instructions (Android)
1. Download `app-release.apk` onto your Android phone (ARM64).
2. Allow installation from your browser / file manager when prompted (**Install unknown apps**).
3. Open **RepairLens** and complete the brief onboarding.
4. Tap **Settings** (top-right gear icon) → **Private beta access** and paste your personal beta invite code.
   - Your invite code is stored locally in encrypted `FlutterSecureStorage`.
5. Return to **Home** and test over **Wi-Fi or Mobile Data** (no USB or ADB required).

---

## 3. What to Expect on Free-Tier Hosting
- **Cold Starts:** Render's free tier spins down after ~15 minutes of inactivity. The first request after idle may take **30–55 seconds** while the container wakes up; the app automatically retries health checks (`30s` connect / `65s` receive timeout).
- **Knowledge Base Scope:** Smartphone diagnostics (`32` records) are reviewed. The `150` non-smartphone appliance records remain `ai_draft_pending_review` and return safe triage + professional referral rather than unreviewed repair steps.
- **Safety Gate:** Reporting electrical shock, smoke/sparks, swollen battery, gas/refrigerant, or liquid exposure immediately halts troubleshooting and displays emergency guidance.

---

## 4. Feedback Collection
- **In-App Feedback:** At the bottom of every **Diagnostic Result**, tap **Helpful** / **Needs improvement** and add optional notes. Submissions are persisted to Supabase via `POST /api/v1/sessions/{session_id}/feedback`.
- **Issue Reporting:** Submit bug reports or UX feedback via GitHub Issues using `.github/ISSUE_TEMPLATE/` (include device model, network type, and steps to reproduce; never attach screenshots containing personal/sensitive data).
