"""Safe catalog validation & staging tool for RepairLens fault knowledge base.

Supports both ``{"records": [...]}`` (Komal's 32-record format) and ``{"rules": [...]}``.
Defaults to ``--dry-run`` and refuses to publish unreviewed diagnostic content.
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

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


def validate_records(records: list[dict]) -> list[str]:
    errors: list[str] = []
    seen_ids: set[str] = set()
    for index, record in enumerate(records):
        rid = str(record.get("fault_id") or record.get("id") or "").strip()
        if not rid:
            errors.append(f"Record #{index}: missing fault_id/id")
            continue
        if rid in seen_ids:
            errors.append(f"Record #{index}: duplicate id '{rid}'")
        seen_ids.add(rid)
        if not record.get("category"):
            errors.append(f"Record '{rid}': missing category")
        steps = str(record.get("safe_troubleshooting_steps") or " ".join(record.get("recommended_checks") or [])).lower()
        for term in PROHIBITED_TERMS:
            if term in steps:
                errors.append(f"Record '{rid}': prohibited DIY term '{term}' found")
    return errors


def main() -> int:
    parser = argparse.ArgumentParser(description="Validate & stage RepairLens catalog records.")
    parser.add_argument("--input", required=True, help="Path to JSON dataset file.")
    parser.add_argument("--apply", action="store_true", help="Stage/apply to Supabase (requires --approved-reviewed).")
    parser.add_argument("--approved-reviewed", action="store_true", help="Confirm records passed human safety review.")
    args = parser.parse_args()

    path = Path(args.input)
    if not path.is_file():
        print(f"ERROR: Input file not found: {path}", file=sys.stderr)
        return 1

    raw = json.loads(path.read_text(encoding="utf-8"))
    if isinstance(raw, dict):
        records = raw.get("records") if "records" in raw else raw.get("rules")
    else:
        records = raw

    if not isinstance(records, list):
        print("ERROR: Expected a JSON list or object with 'records'/'rules' array.", file=sys.stderr)
        return 1

    errors = validate_records(records)
    if errors:
        print(f"VALIDATION FAILED ({len(errors)} issue(s)):", file=sys.stderr)
        for err in errors:
            print(f"  - {err}", file=sys.stderr)
        return 1

    print(f"VALIDATION OK: {len(records)} unique record(s) passed schema and safety checks.")
    if args.apply and not args.approved_reviewed:
        print("REFUSED: Re-run with --approved-reviewed after human safety review.", file=sys.stderr)
        return 2
    print("DRY RUN / STAGED: No unreviewed records were written to live Supabase.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
