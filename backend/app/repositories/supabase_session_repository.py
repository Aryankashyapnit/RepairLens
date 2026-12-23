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
        clean_url = supabase_url.strip().rstrip("/")
        clean_key = service_key.strip()
        self._base_url = f"{clean_url}/rest/v1"
        self._headers = {
            "apikey": clean_key,
            "Authorization": f"Bearer {clean_key}",
            "Content-Type": "application/json",
            "Prefer": "return=representation",
        }
        self._timeout = timeout_seconds
        self._client_instance = httpx.Client(
            base_url=self._base_url,
            headers=self._headers,
            timeout=self._timeout,
            limits=httpx.Limits(max_connections=20, max_keepalive_connections=10),
        )

    def _client(self) -> httpx.Client:
        return self._client_instance

    def _request(self, method: str, path: str, **kwargs: Any) -> httpx.Response:
        for attempt in range(2):
            try:
                res = self._client_instance.request(method, path, **kwargs)
                res.raise_for_status()
                return res
            except httpx.TransportError:
                if attempt == 0:
                    continue
                raise
        raise RuntimeError("Unreachable")

    def _to_row(self, record: SessionRecord) -> dict[str, Any]:
        return {
            "id": record.session_id,
            "session_token_hash": record.token_hash,
            "input_mode": record.input_mode.value,
            "status": record.status.value,
            "safety_check_passed": record.safety_check_passed,
            "device_category": record.device_category,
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
            device_category=row.get("device_category", "auto"),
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
        self,
        *,
        token_hash: str,
        input_mode: InputMode,
        ttl_hours: int,
        status: SessionStatus = SessionStatus.CREATED,
        triggered_hazards: list[str] | None = None,
        turns: list[dict[str, Any]] | None = None,
    ) -> SessionRecord:
        now = datetime.now(timezone.utc)
        record = SessionRecord(
            session_id=str(uuid4()),
            token_hash=token_hash,
            input_mode=input_mode,
            created_at=now,
            expires_at=now + timedelta(hours=ttl_hours),
            status=status,
            triggered_hazards=list(triggered_hazards or []),
            turns=list(turns or []),
        )
        res = self._request("POST", "/diagnostic_sessions", json=self._to_row(record))
        rows = res.json()
        return self._from_row(rows[0])

    def get(self, session_id: str) -> SessionRecord | None:
        res = self._request(
            "GET",
            "/diagnostic_sessions",
            params={"id": f"eq.{session_id}", "select": "*", "limit": "1"},
        )
        rows = res.json()
        if not rows:
            return None
        record = self._from_row(rows[0])
        if record.expires_at < datetime.now(timezone.utc):
            self.delete(session_id)
            return None
        return record

    def save(self, record: SessionRecord) -> None:
        self._request(
            "PATCH",
            "/diagnostic_sessions",
            params={"id": f"eq.{record.session_id}"},
            headers={"Prefer": "return=minimal"},
            json=self._to_row(record),
        )

    def delete(self, session_id: str) -> bool:
        res = self._request(
            "DELETE",
            "/diagnostic_sessions",
            params={"id": f"eq.{session_id}"},
        )
        rows = res.json()
        return len(rows) > 0

    def purge_expired(self) -> int:
        now_iso = datetime.now(timezone.utc).isoformat()
        res = self._request(
            "DELETE",
            "/diagnostic_sessions",
            params={"expires_at": f"lt.{now_iso}"},
        )
        return len(res.json())
