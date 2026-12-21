# RepairLens — Controlled Cloud Deployment Guide

- **Baseline Commit:** `68340a0` (`feature/repairlens-v1-completion`, PR [#5](https://github.com/Aryankashyapnit/RepairLens/pull/5))
- **Target Architecture:** Containerized FastAPI + C++17 `repairlens_engine` (`backend/Dockerfile`) + Supabase PostgreSQL + Gemini (`gemini-3.5-flash-lite`) + Flutter Android client (`--dart-define=REPAIRLENS_API_BASE_URL=...`)

---

## 1. Hosting Platform Evaluation & Recommendation

| Platform | Pricing Model | Free / Entry Tier | Estimated Alpha Cost | Container & C++17 Fit |
| :--- | :--- | :--- | :--- | :--- |
| **Google Cloud Run** *(Recommended)* | Serverless pay-per-use (billed per 100 ms); scales to zero | Always Free: **2M requests/mo**, **360,000 vCPU-sec**, **180,000 GiB-sec**, **1 GB NA egress** (+ $300 90-day trial credit; card required) | **$0/mo** within Always Free quota (~$0–$3/mo for light beta beyond egress) | **Best fit:** Native multi-stage `Dockerfile`, automatic HTTPS, secret manager integration, dynamic `$PORT` |
| **Railway** | Consumption-based (CPU/RAM per second) | 30-day $5 trial, then Free plan ($1–$5/mo credit, no card); **Hobby $5/mo** (includes $5 usage) | **$0–$5/mo** (Hobby recommended for reliable uptime) | Good fit: Supports `Dockerfile` and `$PORT`, fast setup |
| **Render** | Flat-rate instance tiers | Free web service (512 MB RAM, sleeps after 15 min idle, ~30 s cold start; no card); **Starter $7/mo** always-on | **$0/mo** (with cold starts) or **$7/mo** (always-on) | Good fit: Supports `Dockerfile`, automatic HTTPS |

**Recommendation:** **Google Cloud Run** for controlled private-beta deployment (`$0/mo` under Always Free limits, automatic TLS/HTTPS, scale-to-zero without 30-second Render free-tier sleep penalties, and zero separate DB cost since Supabase is already externalized). Use **Render Free** only if a billing card cannot be attached to GCP.

---

## 2. Production Hardening Applied

1. **Multi-Stage [`backend/Dockerfile`](../backend/Dockerfile):**
   - Compiles the C++17 `repairlens_engine` in `engine-builder` (`cmake` + `g++` + `ctest`).
   - **Fixed knowledge-base path:** Copies `engine/knowledge_base/repairlens_faults.json` to `/app/knowledge_base/repairlens_faults.json` (matching `DiagnosticEngine`'s CWD lookup from `WORKDIR /app`).
   - Uses dynamic `${PORT:-8000}` for both `HEALTHCHECK` and `uvicorn --proxy-headers --forwarded-allow-ips='*'`.
2. **HTTPS, Security Headers & Proxy-Aware Rate Limiting:**
   - [`backend/app/core/config.py`](../backend/app/core/config.py) & [`backend/app/main.py`](../backend/app/main.py): Added `ENFORCE_HTTPS` (checks `X-Forwarded-Proto == "https"`, exempting `/api/v1/health`) and `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, `Referrer-Policy: no-referrer`.
   - [`backend/app/core/rate_limit.py`](../backend/app/core/rate_limit.py): Extracts client IP from `X-Forwarded-For` behind reverse proxies so beta testers do not share a single proxy bucket.
   - [`backend/app/core/logging.py`](../backend/app/core/logging.py): Single-line JSON structured logging with `request_id`.
3. **Configurable Flutter Cloud URL ([`mobile/lib/core/config/app_config.dart`](../mobile/lib/core/config/app_config.dart)):**
   - Reads `REPAIRLENS_API_BASE_URL` via `--dart-define` (defaults to `http://127.0.0.1:8000` for `adb reverse` local testing).

---

## 3. Environment Variables (Production Checklist)

Set these in Cloud Run / Render / Railway secret managers (never commit `.env`; see [`.env.example`](../.env.example)):

| Variable | Example / Requirement | Secret? |
| :--- | :--- | :--- |
| `APP_ENV` | `production` | No |
| `DEBUG` | `false` | No |
| `ENFORCE_HTTPS` | `true` | No |
| `CORS_ORIGINS` | `https://your-allowed-origin` | No |
| `RATE_LIMIT_REQUESTS` | `60` | No |
| `RATE_LIMIT_WINDOW_SECONDS` | `60` | No |
| `DIAGNOSTIC_ENGINE_PATH` | `/opt/repairlens/repairlens_engine` | No |
| `AI_PROVIDER` | `gemini` | No |
| `GEMINI_MODEL` | `gemini-3.5-flash-lite` | No |
| `SUPABASE_URL` | `https://<project-ref>.supabase.co` | No |
| `SUPABASE_SERVICE_KEY` | Supabase secret key | **Yes (Secret Manager)** |
| `AI_API_KEY` | Gemini API key | **Yes (Secret Manager)** |

---

## 4. Deployment & Rollback Commands (Run When Ready to Deploy)

### A. Local Docker Verification (Requires Docker Desktop)
```bash
docker build -f backend/Dockerfile -t repairlens-api:v1-beta .
docker run --rm -p 8000:8000 --env-file backend/.env -e DIAGNOSTIC_ENGINE_PATH=/opt/repairlens/repairlens_engine -e PORT=8000 repairlens-api:v1-beta
curl -fsS http://127.0.0.1:8000/api/v1/health
```

### B. Deploy to Google Cloud Run (Controlled Beta)
```bash
# 1. Build & push image via Cloud Build (no local Docker required)
gcloud builds submit --tag gcr.io/<PROJECT_ID>/repairlens-api:v1-beta -f backend/Dockerfile .

# 2. Deploy with secrets mounted from Secret Manager
gcloud run deploy repairlens-api \
  --image gcr.io/<PROJECT_ID>/repairlens-api:v1-beta \
  --region us-central1 \
  --platform managed \
  --allow-unauthenticated \
  --memory 512Mi \
  --cpu 1 \
  --min-instances 0 \
  --max-instances 3 \
  --set-env-vars "APP_ENV=production,DEBUG=false,ENFORCE_HTTPS=true,DIAGNOSTIC_ENGINE_PATH=/opt/repairlens/repairlens_engine,AI_PROVIDER=gemini,GEMINI_MODEL=gemini-3.5-flash-lite,SUPABASE_URL=https://<PROJECT_REF>.supabase.co" \
  --set-secrets "SUPABASE_SERVICE_KEY=repairlens-supabase-key:latest,AI_API_KEY=repairlens-gemini-key:latest"
```

### C. Build Flutter Beta APK Pointing to Cloud Run
```bash
cd mobile
flutter build apk --release --dart-define=REPAIRLENS_API_BASE_URL=https://<CLOUD_RUN_URL>
```

### D. Rollback Procedure
```bash
# List previous revisions and route 100% traffic back to last healthy revision
gcloud run revisions list --service repairlens-api --region us-central1
gcloud run services update-traffic repairlens-api --region us-central1 --to-revisions <PREVIOUS_REVISION>=100
```

---

## 5. Verification Status & Remaining Blockers

- **Verified:**
  - `ctest --test-dir engine/build --output-on-failure`: `1/1` (`engine_test`) passed.
  - `pytest backend/tests -v`: `29/29` passed (including `test_security_headers_and_https_enforcement`).
  - `flutter analyze --no-pub`: `0` issues; `flutter test --no-pub`: `8/8` passed; `app-debug.apk` built and verified on `V2321` (`10BD9N1RCN00057`).
- **Remaining Blockers:**
  1. **Local Docker Build Not Executed:** Docker Desktop / `docker` CLI and WSL distros are not installed on this Windows host; run Section 4A or `gcloud builds submit` (Section 4B) before public traffic.
  2. **On-Device Camera & History UI Walkthrough:** Backend `/media` and `DELETE /sessions/{id}` passed live E2E tests, while on-device UI taps for those two tabs were interrupted by active foreground phone usage (`Brave`).
  3. **External Technician-Reviewed Evaluation:** Populate `backend/tests/eval/external_technician_review_template.json` before broad public release.
