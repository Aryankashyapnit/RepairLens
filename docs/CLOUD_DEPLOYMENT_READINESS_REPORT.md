# RepairLens — Cloud Deployment Readiness Report

- **Branch:** `feature/repairlens-v1-completion` (PR [#5](https://github.com/Aryankashyapnit/RepairLens/pull/5))
- **Baseline Commit:** `64e91ec`
- **Date:** 2026-12-23

---

## 1. Deployment Audit & Fixes Applied

1. **Linux Container KB Packaging Fixed ([`backend/Dockerfile`](../backend/Dockerfile)):**
   - **Defect Found:** `Dockerfile` previously copied only `repairlens_faults.json`, omitting `engine/knowledge_base/categories/*.json`.
   - **Fix:** Updated to `COPY engine/knowledge_base /app/knowledge_base` and `chmod +x /opt/repairlens/repairlens_engine`, ensuring the native Linux C++17 binary (`cmake` + `g++` + `ctest`) has access to all 182 records (32 reviewed + 150 review-gated).
2. **Readiness Probe & Payload Size Limit:**
   - Added `GET /api/v1/ready` ([`health.py`](../backend/app/api/v1/health.py)) checking C++ binary presence and Supabase configuration (`200` when ready, `503` otherwise).
   - Added `Content-Length` guard (`413 Payload Too Large` above `max_upload_bytes + 1 MiB`) in [`main.py`](../backend/app/main.py).
3. **Android Release Signing & Cloud URL Configuration:**
   - Updated [`mobile/android/app/build.gradle.kts`](../mobile/android/app/build.gradle.kts) to load private `mobile/android/key.properties` (gitignored; template at [`key.properties.example`](../mobile/android/key.properties.example)).
   - Added `AppConfig.usesHttps` and `AppConfig.isLocalhost` in [`app_config.dart`](../mobile/lib/core/config/app_config.dart).

---

## 2. Hosting Comparison & Cost Recommendation

| Platform | Always-Free / Entry | Cold Start / Timeout | Estimated Beta Cost | Recommendation |
| :--- | :--- | :--- | :--- | :--- |
| **Google Cloud Run** | 2M reqs/mo, 360k vCPU-s, 180k GiB-s, 1 GB NA egress (+ $300 90-day credit; card required) | Fast container startup (~1–2 s); configurable request timeout up to 60 min | **$0/mo** within Always Free (~$0–$3/mo light beta) | **Recommended** for lowest-cost reliable HTTPS + Secret Manager + native `Dockerfile` |
| **Railway** | $5 30-day trial, then $1–$5/mo free credit; **Hobby $5/mo** | Sleeps on free plan when idle; 512 MB–8 GB RAM | **$0–$5/mo** | Good alternative if no GCP billing card is desired |
| **Render** | Free web service (512 MB RAM, sleeps after 15 min idle); **Starter $7/mo** | ~30 s cold-start wake delay on Free tier | **$0/mo** (cold starts) or **$7/mo** | Suitable only if 30 s wake delay is acceptable |

---

## 3. Exact Deployment, Android Build & Rollback Commands

### Cloud Run (Run Only After Explicit Deployment Authorization)
```bash
gcloud builds submit --tag gcr.io/<PROJECT_ID>/repairlens-api:v1-beta -f backend/Dockerfile .

gcloud run deploy repairlens-api \
  --image gcr.io/<PROJECT_ID>/repairlens-api:v1-beta \
  --region us-central1 \
  --platform managed \
  --allow-unauthenticated \
  --memory 512Mi --cpu 1 --min-instances 0 --max-instances 3 \
  --timeout 60 \
  --set-env-vars "APP_ENV=production,DEBUG=false,ENFORCE_HTTPS=true,DIAGNOSTIC_ENGINE_PATH=/opt/repairlens/repairlens_engine,AI_PROVIDER=gemini,GEMINI_MODEL=gemini-3.5-flash-lite,SUPABASE_URL=https://<PROJECT_REF>.supabase.co" \
  --set-secrets "SUPABASE_SERVICE_KEY=repairlens-supabase-key:latest,AI_API_KEY=repairlens-gemini-key:latest"
```

### Flutter Release AAB / Split APK Pointing to Cloud HTTPS
```bash
cd mobile
flutter build appbundle --release --dart-define=REPAIRLENS_API_BASE_URL=https://<CLOUD_RUN_URL>
flutter build apk --release --split-per-abi --dart-define=REPAIRLENS_API_BASE_URL=https://<CLOUD_RUN_URL>
```

### Rollback
```bash
gcloud run revisions list --service repairlens-api --region us-central1
gcloud run services update-traffic repairlens-api --region us-central1 --to-revisions <PREVIOUS_REVISION>=100
```

---

## 4. Verification & Remaining Blockers

- **Verified:** `ctest` `1/1` (`0.18s`), `pytest` `38/38` (`2.57s`), `flutter analyze` `0` issues, `flutter test` `9/9` passed, release AAB built (`mobile/build/app/outputs/bundle/release/app-release.aab`).
- **Blockers Before Public Beta:**
  1. `docker` and `gcloud` CLIs are not installed on this Windows host; run `gcloud builds submit` or `docker build` in a Linux/Cloud Build environment.
  2. Mobile-data E2E testing without USB/ADB requires deploying the backend to HTTPS first (awaiting explicit authorization).
  3. 150 non-smartphone fault records remain `ai_draft_pending_review` and gated from consumer output.
