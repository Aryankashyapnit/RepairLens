# RepairLens Development Roadmap

## V0.1 — Full-Stack Foundation *(Completed)*
- [x] Monorepo setup, Git workflow, CODEOWNERS
- [x] Flutter V2 conversation-first UI (light & dark themes, 3-tab nav)
- [x] FastAPI backend with deterministic safety checks, auth, rate limiting, logging
- [x] Supabase PostgreSQL 11-table migration with RLS & live CRUD verification
- [x] Dio API client wired to backend session flow
- [x] Versioned C++ engine JSON contract `v1.0.0` & catalog dry-run validator

## V0.2 — Diagnostic Engine Integration *(In Progress)*
- [ ] Review and merge Komal's `feature/diagnostic-engine` branch
- [ ] Build C++17 executable via CMake in CI and locally
- [ ] Wire `SubprocessEngineBridge` via `DIAGNOSTIC_ENGINE_PATH`
- [ ] Human-review & import Komal's 32-record fault dataset into Supabase

## V0.3 — Multimodal AI Integration *(Planned)*
- [ ] Connect optional Gemini explanations strictly grounded in engine findings
- [ ] Add optional OpenCV photo quality checks (blur/brightness)
- [ ] Add automated safety-regression prompt tests

## V0.4 — Private Beta Validation *(Planned)*
- [ ] Full physical Android device QA matrix & real screenshot gallery
- [ ] PDF export for Technician Handover reports
- [ ] Security & privacy audit

## V1.0 — First Production Release *(Planned)*
- [ ] Replace in-memory rate limiter with Redis/edge limiting
- [ ] Automated DB backups, monitoring, alerting, and staging environment
- [ ] Signed Android release build & formal licensing decision
