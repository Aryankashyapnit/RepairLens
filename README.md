# RepairLens

Collaborative smartphone diagnostic application combining a **Flutter** mobile app, a **Python FastAPI** backend (with optional AI integration), and a **C++17** rule-based diagnostic engine and knowledge base.

## Team & Ownership

| Area | Path | Owner |
| --- | --- | --- |
| Mobile App (Flutter) | `mobile/` | Aryan |
| Backend API & AI Integration (FastAPI) | `backend/` | Aryan |
| Diagnostic Engine & Knowledge Base (C++17) | `engine/` | Komal |
| Documentation & Conventions | `docs/` | Shared |

## Repository Structure

```text
RepairLens/
├── mobile/          # Flutter mobile application (Aryan)
├── backend/         # Python FastAPI REST API + integration stubs (Aryan)
├── engine/          # Standalone C++17 rule-based diagnostic engine (Komal)
├── docs/            # Architecture and Git workflow documentation
├── .github/         # CODEOWNERS and pull request template
├── .env.example     # Environment variable template (never commit .env)
├── .gitignore       # Root ignore rules for Flutter, Python, C++, IDEs
├── CONTRIBUTING.md  # Collaboration and branch rules
└── README.md
```

## Quick Start

1. Copy `.env.example` to `.env` and fill in local values as needed (never commit real API keys).
2. **Backend (`backend/`)**
   ```powershell
   cd backend
   python -m venv .venv
   .\.venv\Scripts\Activate.ps1
   pip install -r requirements.txt
   uvicorn app.main:app --reload --host 127.0.0.1 --port 8000
   ```
   Verify: open `http://127.0.0.1:8000/api/v1/health` or `http://127.0.0.1:8000/docs`.
3. **Mobile (`mobile/`)**
   ```powershell
   cd mobile
   flutter pub get
   flutter test
   flutter run
   ```
4. **C++ Engine (`engine/`)** (requires C++17 compiler + CMake)
   ```powershell
   cd engine
   cmake -S . -B build
   cmake --build build
   ctest --test-dir build --output-on-failure
   ```

## Documentation

- [Architecture Overview](docs/architecture.md)
- [Git Workflow & Branch Conventions](docs/git-workflow.md)
- [Contributing Guide](CONTRIBUTING.md)

## Security

- Do **not** commit `.env`, API keys, keystores, or credentials.
- Use `.env.example` as the single source of truth for required configuration keys.
