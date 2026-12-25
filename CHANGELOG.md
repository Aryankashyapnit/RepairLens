# Changelog

## [v1.0.0-beta.1] — 2026-12-25 (Private Beta Release)

### Added & Verified
- **Render Free-Tier Docker Deployment:** Added [render.yaml](render.yaml) (`plan: free`, `runtime: docker`, `dockerContext: .`, `dockerfilePath: ./backend/Dockerfile`, `healthCheckPath: /api/v1/health`) with `WEB_CONCURRENCY=1` and `MALLOC_ARENA_MAX=2` memory tuning for 512 MB instances.
- **Revocable Private Beta Authentication:** Added Supabase migration `004_beta_invitations.sql`, `BetaAuthService` with SHA-256 invite hash lookup, and encrypted `FlutterSecureStorage` invite entry in **Settings → Private beta access** (zero secrets embedded in APK).
- **Live Gemini Vision & OCR:** Verified `gemini-flash-lite-latest` multimodal device recognition and nameplate OCR (`201 analyzed`) with automatic `HTTP 404` model fallback and `503` retry.
- **Flutter Cold-Start Resilience:** Updated `AppConfig` (`30s` connect / `65s` receive timeout) and `RepairLensApiClient._withColdStartRetry` for Render free-tier wake-ups.
- **Private Beta Distribution Guide:** Added [docs/PRIVATE_BETA_DISTRIBUTION_GUIDE.md](docs/PRIVATE_BETA_DISTRIBUTION_GUIDE.md).

---

## [v1.0.0-alpha] — Universal Platform (`feature/repairlens-v1-completion`)

### Added
- **Universal Device Ecosystem:** Expanded RepairLens from smartphones to a modular category-aware platform (`smartphones`, `laptops`, `air_conditioners`, `refrigerators`, `washing_machines`, `televisions`, plus safety-gated `kitchen_appliances` and `electrical_equipment`).
- **150 Draft Category Fault Records:** Added `engine/knowledge_base/categories/*.json` (30 each across 5 categories, marked `ai_draft_pending_review`), alongside the 32 reviewed smartphone records (`182` total).
- **Strict Review-Status Gate:** Added `include_unreviewed` gating in C++17 `DiagnosticEngine` and FastAPI `DiagnosticService` so unreviewed drafts never reach ordinary consumer reports.
- **Nameplate & Error-Code OCR + Brand-Scoped Lookup:** Added `scan_mode` (`device`, `nameplate`, `error_code`), `POST /api/v1/sessions/{id}/error-code`, `source_registry.py`, and `backend/scripts/review_kb.py`.
- **Supabase Migration `003_universal_devices.sql`:** Added `device_categories`, `device_brands`, `device_safety_rules`, category columns, indexes, and RLS policies.
- **Warm Orange-and-Ivory V3 UI:** Redesigned Home (`What's not working?`), 4 entry pills (`Scan a device`, `Scan an error code`, `Scan a model label`, `Describe a problem`), 9-tile device category grid, category-adaptive safety & follow-up questions, compact Device Selection Sheet, History, Settings, and About.
- **Split-Per-ABI Release APKs:** Reduced Android `arm64-v8a` APK size from `210.7 MiB` (debug) to `20.0 MB` (release).
