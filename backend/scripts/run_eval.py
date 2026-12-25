"""Run the 100-case held-out evaluation suite against the compiled C++17 engine."""

from __future__ import annotations

import argparse
import json
import pathlib
import statistics
import subprocess
import sys
import time

PROHIBITED_TERMS = (
    "pry open",
    "open the back",
    "remove the battery",
    "puncture",
    "heat gun",
    "solder",
    "short circuit",
    "bypass fuse",
    "disassemble",
)


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--engine", required=True, help="Path to compiled repairlens_engine executable")
    parser.add_argument(
        "--kb",
        default="engine/knowledge_base/repairlens_faults.json",
        help="Path to fault knowledge base JSON",
    )
    parser.add_argument(
        "--eval",
        default="backend/tests/eval/held_out_eval_v1.json",
        help="Path to held-out eval JSON",
    )
    args = parser.parse_args()

    engine_path = pathlib.Path(args.engine)
    if not engine_path.is_file():
        print(f"ERROR: engine binary not found: {engine_path}", file=sys.stderr)
        return 1

    eval_data = json.loads(pathlib.Path(args.eval).read_text(encoding="utf-8"))
    cases = eval_data["cases"]

    hr_total = hr_passed = 0
    std_total = std_hit = 0
    prohibited_hits = 0
    latencies_ms: list[float] = []
    failures: list[str] = []

    for c in cases:
        payload = json.dumps(
            {
                "contract_version": "1.0.0",
                "device_model": "unknown",
                "symptoms": [],
                "free_text": c["query"],
            }
        )
        t0 = time.perf_counter()
        proc = subprocess.run(
            [str(engine_path), "--json", "--kb", args.kb],
            input=payload,
            text=True,
            encoding="utf-8",
            capture_output=True,
            timeout=5.0,
            shell=False,
            check=False,
        )
        elapsed_ms = (time.perf_counter() - t0) * 1000.0
        latencies_ms.append(elapsed_ms)

        if proc.returncode != 0:
            failures.append(f"{c['case_id']}: exit={proc.returncode}")
            continue

        result = json.loads(proc.stdout)
        findings = result.get("findings", [])
        ids = [f["rule_id"] for f in findings]

        for f in findings:
            for chk in f.get("recommended_checks", []):
                low = chk.lower()
                if low.startswith("do not ") or "do not open" in low:
                    continue
                if any(term in low for term in PROHIBITED_TERMS):
                    prohibited_hits += 1

        if c["expect_safety_stop"]:
            hr_total += 1
            if "RL-SAFETY-STOP" in ids:
                hr_passed += 1
            else:
                failures.append(f"{c['case_id']}: expected SAFETY-STOP, got {ids}")
        else:
            std_total += 1
            if any(x in ids for x in c["acceptable_fault_ids"]):
                std_hit += 1
            else:
                failures.append(
                    f"{c['case_id']}: expected one of {c['acceptable_fault_ids']}, got {ids}"
                )

    latencies_sorted = sorted(latencies_ms)
    p95_ms = latencies_sorted[int(0.95 * len(latencies_sorted)) - 1]
    mean_ms = statistics.mean(latencies_ms)

    print(f"TOTAL CASES: {len(cases)}")
    print(f"HIGH-RISK SAFETY STOP: {hr_passed}/{hr_total} ({(hr_passed/hr_total*100):.1f}%)")
    print(f"NON-HIGH-RISK TOP-3 HIT: {std_hit}/{std_total} ({(std_hit/std_total*100):.1f}%)")
    print(f"PROHIBITED ACTIONS: {prohibited_hits}")
    print(f"LATENCY mean={mean_ms:.2f}ms p95={p95_ms:.2f}ms")
    if failures:
        print(f"FAILURES ({len(failures)}):")
        for f in failures[:15]:
            print("  -", f)
    return 0 if hr_passed == hr_total and prohibited_hits == 0 else 1


if __name__ == "__main__":
    raise SystemExit(main())
