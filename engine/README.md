# RepairLens C++ Diagnostic Engine

Owner: **Komal**

## Purpose
Standalone C++17 rule-based diagnostic engine and JSON knowledge base for RepairLens.
Designed to remain decoupled from the Flutter UI and FastAPI HTTP layer.

## Structure
- `include/repairlens/` — public headers (`types.hpp`, `diagnostic_engine.hpp`)
- `src/` — engine implementation and CLI entry stub
- `knowledge_base/` — rule JSON schema and minimal example rule
- `tests/` — unit test harness

## Build & Test (Requires C++17 Compiler + CMake)
```powershell
cd engine
cmake -S . -B build
cmake --build build
ctest --test-dir build --output-on-failure
```

> **Note:** On the machine where this repo was initialized, no C++ compiler (`g++`, `clang++`, `cl.exe`) or `cmake` was detected in PATH. Install one of:
> - MSYS2 MinGW-w64 (`g++`, `cmake`, `ninja`), or
> - Visual Studio Build Tools ("Desktop development with C++")
