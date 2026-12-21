# RepairLens Diagnostic Engine (`engine/`)

**Owner:** [@komalsingh1792007-jpg](https://github.com/komalsingh1792007-jpg)  
**Stack:** C++17 · CMake · JSON Knowledge Base

## Responsibilities
- Standalone, deterministic rule-based smartphone fault evaluation decoupled from Flutter and FastAPI.
- Maintains the structured fault knowledge base (`knowledge_base/`).
- Implements the JSON contract defined in [docs/engine-contract-v1.md](../docs/engine-contract-v1.md).

## Current Status
- `main` currently holds the initialized C++17 stub (`include/repairlens/`, `src/`, `knowledge_base/schema.json`, `tests/engine_test.cpp`).
- Komal's active engine implementation and fault dataset are preserved untouched on branch **`feature/diagnostic-engine`**.

## Build & Test *(Requires C++17 Compiler + CMake)*
```powershell
cd engine
cmake -S . -B build
cmake --build build
ctest --test-dir build --output-on-failure
```

## Integration Note
Coordinate any changes to `types.hpp` or the JSON schema with `@Aryankashyapnit` so `backend/app/schemas/engine.py` stays aligned.
