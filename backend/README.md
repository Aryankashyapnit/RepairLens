# RepairLens Backend (`backend/`)

**Owner:** [@Aryankashyapnit](https://github.com/Aryankashyapnit)  
**Stack:** Python 3.12 · FastAPI · Pydantic v2 · Uvicorn · Supabase PostgreSQL (PostgREST) · Pytest

## Responsibilities
- REST API (`/api/v1`) powering the V2 Flutter conversational diagnostic flow.
- Deterministic safety screening (structured flags + free-text hazard keyword scan) and approved-action filtering.
- Session-scoped Bearer auth (SHA-256 hashed tokens), image validation (consent + magic bytes), and sliding-window rate limiting.
- Honest boundary adapters for Komal's C++17 engine (`engine_bridge.py`) and planned Gemini AI (`ai_service.py`).

## Structure
- `app/core/` — `config.py`, `errors.py`, `logging.py`, `rate_limit.py`, `security.py`
- `app/schemas/` — Pydantic v2 request/response models & engine contract `v1.0.0`
- `app/repositories/` — `SessionRepository` ABC, `InMemorySessionRepository`, `SupabaseSessionRepository`
- `app/services/` — `safety_service.py`, `media_service.py`, `engine_bridge.py`, `ai_service.py`, `diagnostic_service.py`
- `app/api/v1/` — `health.py`, `sessions.py`
- `supabase/migrations/001_initial_schema.sql` — 11 tables, indexes, constraints, RLS, private bucket, TTL helper
- `scripts/import_catalog.py` — dry-run validator for Komal's knowledge-base JSON dataset
- `tests/` — 11 unit, integration, security, and safety tests

> Note: `app/config.py` is a legacy initialization file superseded by `app/core/config.py`.

## Setup & Verification
```powershell
cd backend
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
pytest -v
uvicorn app.main:app --reload --host 127.0.0.1 --port 8000
```
- Swagger UI: `http://127.0.0.1:8000/docs`
- Health check: `http://127.0.0.1:8000/api/v1/health`
