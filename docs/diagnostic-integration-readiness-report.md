# Diagnostic Engine Integration Readiness Report

- **Branch:** `feature/engine-integration-prep` (branched from `origin/main` `fc989e9`)
- **Komal's `engine/` directory:** Confirmed **untouched**
- **Live Integration Status:** **Not connected** (waiting for Komal's engine fixes + local C++17 toolchain)

---

## 1. Windows C++ Development Toolchain Inspection

| Tool | Status |
| --- | --- |
| `g++` / `gcc` / `clang++` / `cl.exe` | **Not installed** |
| `cmake` / `ninja` / `make` / `mingw32-make` | **Not installed** |
| `winget.exe` | **Available** (`C:\Users\sahni\AppData\Local\Microsoft\WindowsApps\winget.exe`) |

**Authorization requested before installing** (not silently installed). Recommended command options:
- **Lightweight (MSYS2 / MinGW-w64 + CMake):**
  ```powershell
  winget install --id Kitware.CMake -e
  winget install --id BrechtSanders.WinLibs.POSIX.UCRT -e
  ```
- **Or Visual Studio Build Tools ("Desktop development with C++"):**
  ```powershell
  winget install --id Microsoft.VisualStudio.2022.BuildTools -e
  ```

---

## 2. Contract Documentation & Fixtures (`v1.0.0`)

- Updated [engine-contract-v1.md](engine-contract-v1.md) specifying `SubprocessEngineBridge` execution rules (`shell=False`, stdin/stdout UTF-8 JSON, `5.0s` timeout, non-bypassable backend safety gate, and approved-action filtering).
- Created 6 canonical JSON fixtures under `backend/tests/fixtures/engine_contract_v1/`:
  - `request_battery_heat.json`
  - `request_unknown_device.json`
  - `response_ok.json`
  - `response_unavailable.json`
  - `response_not_implemented.json`
  - `response_error.json`

---

## 3. Automated Contract, Failure-Mode & Safety Tests

Added [test_engine_integration_readiness.py](../backend/tests/test_engine_integration_readiness.py) covering:
- All 6 request/response fixtures validate cleanly against Pydantic `v1.0.0` schemas (zero `%` scores).
- Missing engine binary → `status: "unavailable"`.
- Malformed JSON stdout → `status: "error"` (no crash).
- Engine timeout (`TimeoutExpired`) → `status: "error"`.
- Non-zero exit code → `status: "error"`.
- Valid JSON stdout → parsed into `EngineDiagnosticResult`.
- **Non-bypassable safety stop:** Mock engine returning `status: "ok"` is **never invoked** when `critical_stop` is active (`engine_status: "bypassed_critical_safety_stop"`).
- **Approved-action filter:** Unsafe DIY recommendations (`heat gun`, `pry open`, `solder`) in engine output are stripped automatically.

**Verification:** `pytest -v` → **20 / 20 passed** in `0.59s`.

---

## 4. Security Audit (Public Repository)

- **All remote branches scanned:** **`ALL_PUBLIC_BRANCHES_CLEAN`** — zero `sb_secret_`, `sb_publishable_`, `supabase.co` URLs, `sk-`, `ghp_`, `github_pat_`, `AIza`, or private keys found.
- **Previous Supabase secret key rotation:** Verified **`OLD_KEY_REJECTED_HTTP=401`** (the previously shared key has been revoked/rotated). Update local `backend/.env` with your new active key whenever you want to run live Supabase persistence again.

---

## 5. Remaining Blockers Before Live Engine Integration

1. **Install C++17 compiler + CMake** on this workstation (once authorized) and verify with an isolated temp project.
2. **Komal's `engine/` PR fixes:**
   - Replace truncated `engine/knowledge_base/repairlens_faults.json` (line 654) with the valid 782-line, 32-record file from `feature/diagnostic-engine`.
   - Resolve duplicate `main()` between `engine/src/diagnostic_engine.cpp` and `engine/src/main.cpp`.
   - Restore `repairlens::DiagnosticEngine` interface or update `CMakeLists.txt` + `engine_test.cpp`.
   - Add `--json` stdin/stdout mode conforming to contract `v1.0.0`.
   - Add missing critical hazard phrases and tests for the remaining 10 fault records.
3. **Update `backend/.env`** locally with the newly rotated Supabase secret key.
