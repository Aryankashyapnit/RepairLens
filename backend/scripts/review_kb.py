"""Protected CLI for reviewing RepairLens draft fault knowledge records.

States: pending | approved | rejected | revision_required
Never automatically marks AI-generated drafts as technician-approved.
"""

from __future__ import annotations

import argparse
import json
from datetime import datetime, timezone
from pathlib import Path

KB_DIR = Path(__file__).resolve().parents[2] / "engine" / "knowledge_base" / "categories"
VALID_STATES = ("pending", "approved", "rejected", "revision_required")
STATE_TO_STATUS = {
    "pending": "ai_draft_pending_review",
    "approved": "reviewed_technician_approved",
    "rejected": "rejected",
    "revision_required": "revision_required",
}


def iter_kb_files() -> list[Path]:
    return sorted(KB_DIR.glob("*.json"))


def cmd_list(category: str | None) -> int:
    for path in iter_kb_files():
        if category and path.stem != category:
            continue
        data = json.loads(path.read_text(encoding="utf-8"))
        counts: dict[str, int] = {}
        for r in data.get("records", []):
            st = str(r.get("review_status", "unknown"))
            counts[st] = counts.get(st, 0) + 1
        print(f"{path.stem}: {counts}")
    return 0


def cmd_review(
    *,
    fault_id: str,
    state: str,
    reviewer: str,
    source_url: str | None,
    notes: str | None,
) -> int:
    if state not in VALID_STATES:
        raise SystemExit(f"Invalid state '{state}'. Choose from {VALID_STATES}.")
    if not reviewer.strip():
        raise SystemExit("Reviewer name/identifier is required.")

    target_status = STATE_TO_STATUS[state]
    for path in iter_kb_files():
        data = json.loads(path.read_text(encoding="utf-8"))
        updated = False
        for rec in data.get("records", []):
            if rec.get("fault_id") == fault_id:
                rec["review_status"] = target_status
                rec["reviewer"] = reviewer.strip()
                rec["reviewed_at"] = datetime.now(timezone.utc).isoformat()
                if source_url:
                    rec["verified_source_link"] = source_url.strip()
                if notes:
                    rec["review_notes"] = notes.strip()
                updated = True
                break
        if updated:
            path.write_text(json.dumps(data, indent=2), encoding="utf-8")
            print(f"Updated {fault_id} -> {target_status} by {reviewer.strip()} in {path.name}")
            return 0
    raise SystemExit(f"Fault ID '{fault_id}' not found in {KB_DIR}.")


def main() -> int:
    parser = argparse.ArgumentParser(description="RepairLens Knowledge Base Review CLI")
    sub = parser.add_subparsers(dest="cmd", required=True)

    p_list = sub.add_parser("list", help="List review status counts per category")
    p_list.add_argument("--category", default=None)

    p_rev = sub.add_parser("review", help="Record a genuine human review decision")
    p_rev.add_argument("--fault-id", required=True)
    p_rev.add_argument("--status", required=True, choices=VALID_STATES)
    p_rev.add_argument("--reviewer", required=True)
    p_rev.add_argument("--source", default=None)
    p_rev.add_argument("--notes", default=None)

    args = parser.parse_args()
    if args.cmd == "list":
        return cmd_list(args.category)
    return cmd_review(
        fault_id=args.fault_id,
        state=args.status,
        reviewer=args.reviewer,
        source_url=args.source,
        notes=args.notes,
    )


if __name__ == "__main__":
    raise SystemExit(main())
