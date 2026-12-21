# RepairLens Diagnostic Engine

**Owner:** [@komalsingh1792007-jpg](https://github.com/komalsingh1792007-jpg)  
**Directory:** `engine/`

## Architecture
- Standalone C++17 rule-based diagnostic engine built with CMake.
- Completely decoupled from Flutter and FastAPI — communicates via the versioned JSON contract `v1.0.0` documented in [engine-contract-v1.md](engine-contract-v1.md).
- Active implementation work (`engine/engine_diagnostic_engine.cpp` and `engine/engine_data_repairlens_faults.json`) lives on branch **`feature/diagnostic-engine`** awaiting team review and integration.

## Backend Adapter
`backend/app/services/engine_bridge.py` provides:
- `DiagnosticEngineBridge` (ABC)
- `UnavailableEngineBridge` (honest default returning `status: "unavailable"`)
- `SubprocessEngineBridge` (ready to invoke Komal's compiled binary once `DIAGNOSTIC_ENGINE_PATH` is set)

## Catalog Validation
Use `backend/scripts/import_catalog.py` to validate JSON fault datasets in `--dry-run` mode before any database import. Unreviewed content is refused without `--approved-reviewed`.
