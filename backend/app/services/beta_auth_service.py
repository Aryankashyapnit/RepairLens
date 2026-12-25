"""Server-validated, revocable private beta invitation service.

Replaces any shared APK-embedded invite secret with per-tester revocable,
expiring, usage-capped invitation codes stored as SHA-256 hashes.
"""

from __future__ import annotations

import hashlib
import logging
from dataclasses import dataclass
from datetime import datetime, timedelta, timezone
from threading import Lock

import httpx

logger = logging.getLogger("repairlens.beta_auth")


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
    """Server-validated revocable beta invitation registry (Supabase + in-memory)."""

    def __init__(
        self,
        *,
        supabase_url: str = "",
        service_key: str = "",
    ) -> None:
        self._invites: dict[str, BetaInvitationRecord] = {}
        self._lock = Lock()
        self._supabase_url = supabase_url.strip().rstrip("/")
        self._service_key = service_key.strip()
        self._client = (
            httpx.Client(
                base_url=self._supabase_url,
                headers={
                    "apikey": self._service_key,
                    "Authorization": f"Bearer {self._service_key}",
                    "Content-Type": "application/json",
                },
                timeout=8.0,
            )
            if self._supabase_url and self._service_key
            else None
        )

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
            if rec is not None:
                if rec.is_revoked:
                    return False, "This private beta invitation has been revoked."
                if rec.expires_at < now:
                    return False, "This private beta invitation has expired."
                if rec.sessions_used >= rec.max_sessions:
                    return False, "Session quota reached for this private beta invitation."
                rec.sessions_used += 1
                return True, rec.tester_label

        if self._client is not None and code.strip():
            try:
                res = self._client.get(
                    "/rest/v1/beta_invitations",
                    params={"invite_code_hash": f"eq.{h}", "select": "*", "limit": "1"},
                )
                if res.status_code != 200:
                    logger.warning("Supabase beta_invitations lookup returned HTTP %s", res.status_code)
                elif res.json():
                    row = res.json()[0]
                    if row.get("is_revoked"):
                        return False, "This private beta invitation has been revoked."
                    exp_raw = str(row.get("expires_at", ""))
                    if exp_raw:
                        exp_dt = datetime.fromisoformat(exp_raw.replace("Z", "+00:00"))
                        if exp_dt < now:
                            return False, "This private beta invitation has expired."
                    used = int(row.get("sessions_used") or 0)
                    max_s = int(row.get("max_sessions") or 25)
                    if used >= max_s:
                        return False, "Session quota reached for this private beta invitation."
                    self._client.patch(
                        "/rest/v1/beta_invitations",
                        params={"id": f"eq.{row['id']}"},
                        json={"sessions_used": used + 1},
                    )
                    return True, str(row.get("tester_label") or "beta_tester")
            except Exception as exc:
                logger.warning("Supabase beta_invitations lookup failed: %s", exc.__class__.__name__)
        return False, "Invalid private beta invitation code."
