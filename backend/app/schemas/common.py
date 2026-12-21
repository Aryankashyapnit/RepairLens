from enum import Enum

from pydantic import BaseModel, Field


class SessionStatus(str, Enum):
    CREATED = "created"
    SAFETY_PASSED = "safety_passed"
    CRITICAL_STOP = "critical_stop"
    IN_PROGRESS = "in_progress"
    COMPLETED = "completed"
    SERVICE_UNAVAILABLE = "service_unavailable"


class InputMode(str, Enum):
    TEXT_ONLY = "text_only"
    CAMERA_AND_TEXT = "camera_and_text"


class HealthResponse(BaseModel):
    status: str = "ok"
    service: str = "repairlens-backend"
    version: str
    integrations: dict[str, str] = Field(
        default_factory=dict,
        description="Honest connectivity status of optional external services.",
    )
