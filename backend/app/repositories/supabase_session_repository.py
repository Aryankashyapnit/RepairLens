"""Supabase PostgreSQL REST repository implementing SessionRepository.

Uses PostgREST over HTTPS with the server-side secret key (``SUPABASE_SERVICE_KEY``).
Never use the client-side publishable key for this repository.
"""

from datetime import datetime, timedelta, timezone
from typing import Any
from uuid import uuid4

import httpx

from app.repositories.session_repository import SessionRecord, SessionRepository
from app.schemas.common import InputMode, SessionStatus


class SupabaseSessionRepository(SessionRepository):
    def __init__(
        self,
        *,
        supabase_url: str,
        service_key: str,
        timeout_seconds: float = 10.0,
    ) -> None:
        self._base_url = f"{supabase_url.rstrip('/')}/rest/v1"
        self._headers = {
            "apikey": service_key,
            "Authorization": f"Bearer {service_key}",
            "Content-Type": "application/json",
            "Prefer": "return=representation",
        }
        self._timeout = timeout_seconds

    def _client(self) -> httpx.Client:
        return httpx.Client(
            base_url=self._base_url,
            headers=self._headers,
            timeout=self._timeout,
        )

    def _to_row(self, record: SessionRecord) -> dict[str, Any]:
        return {
            "id": record.session_id,
            "session_token_hash": record.token_hash,
            "input_mode": record.input_mode.value,
            "status": record.status.value,
            "safety_check_passed": record.safety_check_passed,
            "device_brand": record.device_brand,
            "device_model": record.device_model,
            "is_manual_device": record.is_manual_device,
            "is_unknown_device": record.is_unknown_device,
            "triggered_hazards": record.triggered_hazards,
            "symptom_ids": record.symptom_ids,
            "observations": record.observations,
            "questionnaire_answers": record.questionnaire_answers,
            "expires_at": record.expires_at.isoformat(),
            "updated_at": datetime.now(timezone.utc).isoformat(),
        }

    def _from_row(self, row: dict[str, Any]) -> SessionRecord:
        return SessionRecord(
            session_id=row["id"],
            token_hash=row["session_token_hash"],
            input_mode=InputMode(row.get("input_mode", "text_only")),
            created_at=datetime.fromisoformat(row["created_at"].replace("Z", "+00:00")),
            expires_at=datetime.fromisoformat(row["expires_at"].replace("Z", "+00:00")),
            status=SessionStatus(row.get("status", "created")),
            safety_check_passed=bool(row.get("safety_check_passed", False)),
            device_brand=row.get("device_brand", "Unknown"),
            device_model=row.get("device_model", "Unspecified device"),
            is_manual_device=bool(row.get("is_manual_device", False)),
            is_unknown_device=bool(row.get("is_unknown_device", False)),
            triggered_hazards=list(row.get("triggered_hazards") or []),
            symptom_ids=list(row.get("symptom_ids") or []),
            observations=list(row.get("observations") or []),
            questionnaire_answers=dict(row.get("questionnaire_answers") or {}),
        )

    def create(
        self, *, token_hash: str, input_mode: InputMode, ttl_hours: int
    ) -> SessionRecord:
        now = datetime.now(timezone.utc)
        record = SessionRecord(
            session_id=str(uuid4()),
            token_hash=token_hash,
            input_mode=input_mode,
            created_at=now,
            expires_at=now + timedelta(hours=ttl_hours),
        )
        with self._client() as client:
            res = client.post("/diagnostic_sessions", json=self._to_row(record))
            res.raise_for_status()
            rows = res.json()
            return self._from_row(rows[0])

    def get(self, session_id: str) -> SessionRecord | None:
        with self._client() as client:
            res = client.get(
                "/diagnostic_sessions",
                params={"id": f"eq.{session_id}", "select": "*", "limit": "1"},
            )
            res.raise_for_status()
            rows = res.json()
            if not rows:
                return None
            record = self._from_row(rows[0])
            if record.expires_at < datetime.now(timezone.utc):
                self.delete(session_id)
                return None
            return record

    def save(self, record: SessionRecord) -> None:
        with self._client() as client:
            res = client.patch(
                "/diagnostic_sessions",
                params={"id": f"eq.{record.session_id}"},
                json=self._to_row(record),
            )
            res.raise_for_status()

    def delete(self, session_id: str) -> bool:
        with self._client() as client:
            res = client.delete(
                "/diagnostic_sessions",
                params={"id": f"eq.{session_id}"},
            )
            res.raise_for_status()
            rows = res.json()
            return len(rows) > 0

    def purge_expired(self) -> int:
        now_iso = datetime.now(timezone.utc).isoformat()
        with self._client() as client:
            res = client.delete(
                "/diagnostic_sessions",
                params={"expires_at": f"lt.{now_iso}"},
            )
            res.raise_for_status()
            return len(res.json())
