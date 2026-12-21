"""Safe catalog validation & import tool for Komal's knowledge-base dataset.

Defaults to --dry-run and refuses to publish unreviewed diagnostic content.
Never modifies Komal's ``engine/`` directory.

Usage:
    python scripts/import_catalog.py --input path/to/dataset.json
    python scripts/import_catalog.py --input path/to/dataset.json --apply --approved-reviewed
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

REQUIRED_KEYS = {
    "id",
    "title",
    "category",
    "required_symptoms",
    "probable_cause",
    "severity",
    "recommended_checks",
}
ALLOWED_SEVERITIES = {"low", "medium", "high", "critical"}
ALLOWED_CATEGORIES = {
    "battery",
    "charging",
    "display",
    "thermal",
    "audio",
    "camera",
    "other",
}


def validate_records(records: list[dict]) -> list[str]:
    errors: list[str] = []
    seen_ids: set[str] = set()
    for index, record in enumerate(records):
        missing = REQUIRED_KEYS - set(record.keys())
        if missing:
            errors.append(f"Record #{index}: missing keys {sorted(missing)}")
            continue
        rid = str(record["id"]).strip()
        if not rid or rid in seen_ids:
            errors.append(f"Record #{index}: empty or duplicate id '{rid}'")
        seen_ids.add(rid)
        if str(record["severity"]).lower() not in ALLOWED_SEVERITIES:
            errors.append(f"Record '{rid}': invalid severity '{record['severity']}'")
        if str(record["category"]).lower() not in ALLOWED_CATEGORIES:
            errors.append(f"Record '{rid}': invalid category '{record['category']}'")
        if not isinstance(record["required_symptoms"], list) or not record["required_symptoms"]:
            errors.append(f"Record '{rid}': required_symptoms must be a non-empty list")
        if not isinstance(record["recommended_checks"], list):
            errors.append(f"Record '{rid}': recommended_checks must be a list")
    return errors


def main() -> int:
    parser = argparse.ArgumentParser(description="Validate & stage RepairLens catalog records.")
    parser.add_argument("--input", required=True, help="Path to JSON dataset file.")
    parser.add_argument(
        "--apply",
        action="store_true",
        help="Write to Supabase (disabled unless --approved-reviewed is also passed).",
    )
    parser.add_argument(
        "--approved-reviewed",
        action="store_true",
        help="Confirm records have been human-reviewed for safety before publishing.",
    )
    args = parser.parse_args()

    path = Path(args.input)
    if not path.is_file():
        print(f"ERROR: Input file not found: {path}", file=sys.stderr)
        return 1

    raw = json.loads(path.read_text(encoding="utf-8"))
    records = raw.get("rules", raw) if isinstance(raw, dict) else raw
    if not isinstance(records, list):
        print("ERROR: Expected a JSON list or object with a 'rules' list.", file=sys.stderr)
        return 1

    errors = validate_records(records)
    if errors:
        print(f"VALIDATION FAILED ({len(errors)} issue(s)):", file=sys.stderr)
        for err in errors:
            print(f"  - {err}", file=sys.stderr)
        return 1

    print(f"VALIDATION OK: {len(records)} record(s) conform to RepairLens schema.")

    if args.apply:
        if not args.approved_reviewed:
            print(
                "REFUSED: Unreviewed diagnostic content cannot be published. "
                "Re-run with --approved-reviewed after safety review.",
                file=sys.stderr,
            )
            return 2
        print(
            "STAGED ONLY: Automated live upsert is intentionally gated until "
            "Komal's 32-record dataset is finalized and reviewed."
        )
    else:
        print("DRY RUN: No records were written to Supabase.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
