# Changelog

All notable changes to RepairLens are documented here. Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased] — `docs/github-excellence`
### Added
- Original RepairLens vector branding assets (`docs/assets/branding/`).
- Flagship root `README.md` with architecture Mermaid diagrams, verified status, and roadmap.
- Full engineering documentation suite (`docs/README.md`, `PRODUCT_VISION.md`, `API_REFERENCE.md`, `DATABASE_SCHEMA.md`, `DIAGNOSTIC_ENGINE.md`, `AI_ARCHITECTURE.md`, `SAFETY_POLICY.md`, `PRIVACY_DESIGN.md`, `TESTING_STRATEGY.md`, `DEVELOPMENT_ROADMAP.md`, `LOCAL_SETUP.md`, `DEPLOYMENT.md`, `TEAM_WORKFLOW.md`).
- `SECURITY.md`, `CHANGELOG.md`, structured GitHub issue templates, and GitHub Actions CI workflow (`.github/workflows/ci.yml`).
- Improved module READMEs for `mobile/`, `backend/`, and `engine/`.

## [0.1.0] — 2026-12-21 (`main` `2a15c57`)
### Added
- Flutter V2 conversation-first mobile UI with light/dark themes, 3-tab navigation (`Home | Scan | History`), mandatory inline safety gating, and Dio API client.
- FastAPI V1 backend with deterministic safety screening, session-scoped SHA-256 Bearer auth, media magic-byte validation, rate limiting, structured JSON logging, and versioned C++ engine contract `v1.0.0`.
- Supabase PostgreSQL migration (`001_initial_schema.sql`) with 11 tables, RLS policies, private storage bucket, TTL cleanup helper, and verified `SupabaseSessionRepository`.
- Dry-run catalog validator (`backend/scripts/import_catalog.py`).
- Komal's `feature/diagnostic-engine` branch preserved safely in the main repository.
