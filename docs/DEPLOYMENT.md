# RepairLens Deployment Guide *(Planned)*

> **Status:** Alpha — local development only. Production hosting is not provisioned yet.

## Recommended Production Topology
- **Backend:** Containerized FastAPI behind HTTPS reverse proxy (e.g., Cloud Run / Fly.io / Render) with Gunicorn/Uvicorn workers.
- **Database & Storage:** Supabase PostgreSQL (production project separate from dev/staging) with scheduled `purge_expired_diagnostic_sessions()` job via `pg_cron`.
- **Rate Limiting:** Replace `InMemoryRateLimiter` with Redis or API gateway rate limiting before multi-worker scaling.
- **Engine Binary:** Build Komal's C++17 executable into the backend container image and set `DIAGNOSTIC_ENGINE_PATH`.
- **Mobile:** Build signed release AAB/APK passing `--dart-define=REPAIRLENS_API_BASE_URL=https://<api-domain>`.

## Pre-Production Checklist
- [ ] Rotate all API and Supabase keys previously used during development.
- [ ] Restrict `CORS_ORIGINS` to explicit production origins.
- [ ] Disable `DEBUG=false` in production.
- [ ] Enable automated database backups and log retention.
- [ ] Confirm no secrets exist in container images or mobile bundles.
