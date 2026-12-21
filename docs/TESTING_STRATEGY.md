# RepairLens Testing Strategy

## Current Verified Baseline (`main` `2a15c57`, 2026-12-21)

| Layer | Tooling | Latest Result |
| --- | --- | --- |
| Flutter static analysis | `flutter analyze --no-pub` | **0 issues** (`9.3s`) |
| Flutter unit & widget tests | `flutter test --no-pub` | **8 / 8 passed** (includes 390×844 viewport checks) |
| Backend unit, API, security & safety | `pytest -v` | **11 / 11 passed** (`0.51s`) |
| Live Supabase CRUD | FastAPI → PostgREST probe | **Verified** (create, safety, device, report, delete) |
| Android debug APK | `flutter build apk --debug` | **Built** (`31.5s`) |
| C++ engine tests | `ctest` | *Pending C++17 toolchain & `feature/diagnostic-engine` merge* |

## Required Checks Before Merging PRs
- **Mobile PRs:** `dart format --output=none --set-exit-if-changed lib test`, `flutter analyze --no-pub`, `flutter test --no-pub`
- **Backend PRs:** `pytest -v` (zero failures, no `.env` or secret values in diff)
- **Engine PRs:** `cmake -S . -B build && cmake --build build && ctest --test-dir build --output-on-failure`
- **Safety-critical PRs:** Verify hazard interrupts block downstream progression on both Flutter and FastAPI.
