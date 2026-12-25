from abc import ABC, abstractmethod
from dataclasses import dataclass, field
from datetime import datetime, timedelta, timezone
from threading import Lock
from typing import Any
from uuid import uuid4

from app.schemas.common import InputMode, SessionStatus


@dataclass
class SessionRecord:
    session_id: str
    token_hash: str
    input_mode: InputMode
    created_at: datetime
    expires_at: datetime
    status: SessionStatus = SessionStatus.CREATED
    safety_check_passed: bool = False
    device_category: str = "auto"
    device_brand: str = "Unknown"
    device_model: str = "Unspecified device"
    is_manual_device: bool = False
    is_unknown_device: bool = False
    triggered_hazards: list[str] = field(default_factory=list)
    symptom_ids: list[str] = field(default_factory=list)
    observations: list[str] = field(default_factory=list)
    questionnaire_answers: dict[str, str] = field(default_factory=dict)
    turns: list[dict[str, Any]] = field(default_factory=list)
    media: list[dict[str, Any]] = field(default_factory=list)
    reports: list[dict[str, Any]] = field(default_factory=list)
    feedback: list[dict[str, Any]] = field(default_factory=list)


class SessionRepository(ABC):
    @abstractmethod
    def create(
        self,
        *,
        token_hash: str,
        input_mode: InputMode,
        ttl_hours: int,
        status: SessionStatus = SessionStatus.CREATED,
        triggered_hazards: list[str] | None = None,
        turns: list[dict[str, Any]] | None = None,
    ) -> SessionRecord: ...

    @abstractmethod
    def get(self, session_id: str) -> SessionRecord | None: ...

    @abstractmethod
    def save(self, record: SessionRecord) -> None: ...

    @abstractmethod
    def delete(self, session_id: str) -> bool: ...

    @abstractmethod
    def purge_expired(self) -> int: ...


class InMemorySessionRepository(SessionRepository):
    """Thread-safe in-memory repository for local V1 development and tests.

    Swap with a Supabase/PostgreSQL implementation once live DB credentials
    are configured and verified.
    """

    def __init__(self) -> None:
        self._sessions: dict[str, SessionRecord] = {}
        self._lock = Lock()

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
        with self._lock:
            self._sessions[record.session_id] = record
        return record

    def get(self, session_id: str) -> SessionRecord | None:
        with self._lock:
            record = self._sessions.get(session_id)
            if record is None:
                return None
            if record.expires_at < datetime.now(timezone.utc):
                del self._sessions[session_id]
                return None
            return record

    def save(self, record: SessionRecord) -> None:
        with self._lock:
            self._sessions[record.session_id] = record

    def delete(self, session_id: str) -> bool:
        with self._lock:
            return self._sessions.pop(session_id, None) is not None

    def purge_expired(self) -> int:
        now = datetime.now(timezone.utc)
        with self._lock:
            expired = [k for k, v in self._sessions.items() if v.expires_at < now]
            for key in expired:
                del self._sessions[key]
            return len(expired)
