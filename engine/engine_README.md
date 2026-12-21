# RepairLens C++ Diagnostic Engine (`engine/`)

Standalone C++17 rule-based smartphone diagnostic engine for the `feature/diagnostic-engine` branch.

## Structure
- `diagnostic_engine.cpp`: Rule-based symptom matcher, fault ranker, Tier 3 mandatory safety gate, follow-up question flow, and 22 automated test cases.
- `data/repairlens_faults.json`: Structured JSON dataset containing all 32 smartphone fault records.

## Build & Run
```bash
g++ -std=c++17 -O2 -Wall -Wextra engine/diagnostic_engine.cpp -o engine/repairlens_engine
./engine/repairlens_engine --test
./engine/repairlens_engine --query "swollen battery pushing screen up"
./engine/repairlens_engine
```
