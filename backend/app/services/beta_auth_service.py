"""Server-validated, revocable private beta invitation service.

Replaces any shared APK-embedded invite secret with per-tester revocable,
expiring, usage-capped invitation codes stored as SHA-256 hashes.
"""

from __future__ import annotations

import hashlib
from dataclasses import dataclass
from datetime import datetime, timedelta, timezone
from threading import Lock


def hash_invite_code(code: str) -> str:
    return hashlib.sha256(code.strip().encode("utf-8")).hexdigest()


@dataclass
class BetaInvitationRecord:
    invite_hash: str
    tester_label: str
    expires_at: datetime
    max_sessions: int = 25
    sessions_used: int = 0
    is_revoked: bool = False


class BetaAuthService:
    """In-memory / server-validated revocable beta invitation registry."""

    def __init__(self) -> None:
        self._invites: dict[str, BetaInvitationRecord] = {}
        self._lock = Lock()

    def register_invite(
        self,
        *,
        code: str,
        tester_label: str,
        ttl_days: int = 14,
        max_sessions: int = 25,
    ) -> str:
        h = hash_invite_code(code)
        with self._lock:
            self._invites[h] = BetaInvitationRecord(
                invite_hash=h,
                tester_label=tester_label,
                expires_at=datetime.now(timezone.utc) + timedelta(days=ttl_days),
                max_sessions=max_sessions,
            )
        return h

    def revoke_invite(self, *, code: str) -> bool:
        h = hash_invite_code(code)
        with self._lock:
            rec = self._invites.get(h)
            if rec is None:
                return False
            rec.is_revoked = True
            return True

    def validate_and_consume(self, *, code: str) -> tuple[bool, str]:
        h = hash_invite_code(code)
        now = datetime.now(timezone.utc)
        with self._lock:
            rec = self._invites.get(h)
            if rec is None:
                return False, "Invalid private beta invitation code."
            if rec.is_revoked:
                return False, "This private beta invitation has been revoked."
            if rec.expires_at < now:
                return False, "This private beta invitation has expired."
            if rec.sessions_used >= rec.max_sessions:
                return False, "Session quota reached for this private beta invitation."
            rec.sessions_used += 1
            return True, rec.tester_label
