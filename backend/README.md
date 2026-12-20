# RepairLens Backend (FastAPI)

Owner: **Aryan**

## Purpose
Provides the REST API layer for the RepairLens mobile app, orchestrating calls to:
- Komal's C++ rule-based diagnostic engine (`../engine`) via `app/services/engine_bridge.py`
- Future AI-assisted explanation/triage via `app/services/ai_service.py`

## Setup (Windows PowerShell)
```powershell
cd backend
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
```

If `python` points to the Microsoft Store stub, use your installed Python 3.12 binary directly:
```powershell
C:\Users\sahni\AppData\Local\Programs\Python\Python312\python.exe -m venv .venv
```

## Run Locally
```powershell
.\.venv\Scripts\uvicorn.exe app.main:app --reload --host 127.0.0.1 --port 8000
```

Endpoints currently available:
- `GET /` — service metadata
- `GET /api/v1/health` — liveness check
- `GET /docs` — OpenAPI interactive docs

## Tests
```powershell
.\.venv\Scripts\pytest.exe
```
