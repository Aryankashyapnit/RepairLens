from datetime import datetime
from typing import Literal

from pydantic import BaseModel, Field

from app.schemas.common import InputMode, SessionStatus
from app.schemas.engine import EngineDiagnosticFinding


class SessionCreateRequest(BaseModel):
    input_mode: InputMode = InputMode.TEXT_ONLY
    device_category: str = Field(default="auto", max_length=64)
    initial_prompt: str | None = Field(default=None, max_length=1000)


class SessionCreateResponse(BaseModel):
    session_id: str
    session_token: str = Field(
        description="Opaque Bearer token scoped strictly to this session."
    )
    status: SessionStatus
    expires_at: datetime
    safety_check_required: bool = True


class SafetyAssessmentRequest(BaseModel):
    battery_swelling: bool = False
    smoke_or_sparks: bool = False
    idle_overheating: bool = False
    liquid_exposure: bool = False
    exposed_glass: bool = False
    electrical_shock: bool = False
    exposed_wiring: bool = False
    gas_or_refrigerant: bool = False
    moving_parts: bool = False
    additional_notes: str = Field(default="", max_length=500)


class SafetyAssessmentResponse(BaseModel):
    session_id: str
    status: SessionStatus
    safety_check_passed: bool
    triggered_hazards: list[str] = Field(default_factory=list)
    emergency_steps: list[str] = Field(default_factory=list)
    next_step: Literal["critical_stop", "device_identification"]


class DeviceIdentificationRequest(BaseModel):
    device_category: str = Field(default="auto", max_length=64)
    brand: str = Field(default="Unknown", max_length=80)
    model: str = Field(default="Unspecified device", max_length=120)
    is_manual_entry: bool = False
    is_unknown_device: bool = False


class DeviceIdentificationResponse(BaseModel):
    session_id: str
    brand: str
    model: str
    is_manual_entry: bool
    is_unknown_device: bool
    next_step: str = "symptom_submission"


class SymptomSubmissionRequest(BaseModel):
    symptom_ids: list[str] = Field(default_factory=list, max_length=20)
    free_text: str = Field(default="", max_length=1000)


class SymptomSubmissionResponse(BaseModel):
    session_id: str
    status: SessionStatus
    recorded_observations: list[str] = Field(default_factory=list)
    triggered_hazards: list[str] = Field(default_factory=list)
    next_question: dict[str, object] | None = None


class MediaUploadResponse(BaseModel):
    media_id: str
    session_id: str
    content_type: str
    size_bytes: int
    consent_confirmed: bool
    scan_mode: Literal["device", "nameplate", "error_code"] = "device"
    analysis_status: Literal["not_connected", "analyzed", "safety_flagged"] = "not_connected"
    device_category: str | None = None
    possible_device_type: str | None = None
    visible_brand_or_model: str | None = None
    manufacturer: str | None = None
    model_number: str | None = None
    specifications: list[str] = Field(default_factory=list)
    visible_error_codes: list[str] = Field(default_factory=list)
    needs_confirmation: bool = False
    error_code_lookup: dict[str, object] | None = None
    image_quality: str | None = None
    observations: list[str] = Field(default_factory=list)
    missing_information: list[str] = Field(default_factory=list)
    message: str


class ErrorCodeRequest(BaseModel):
    code: str = Field(min_length=1, max_length=32)
    brand: str | None = Field(default=None, max_length=80)
    device_category: str | None = Field(default=None, max_length=64)


class ErrorCodeResponse(BaseModel):
    session_id: str
    status: Literal["verified", "unknown"]
    code: str
    meaning: str | None = None
    safe_next_step: str | None = None
    source_url: str | None = None
    message: str | None = None


class ConversationTurnRequest(BaseModel):
    message: str = Field(min_length=1, max_length=1000)
    question_id: str | None = Field(default=None, max_length=64)
    selected_option_id: str | None = Field(default=None, max_length=64)


class ConversationTurnResponse(BaseModel):
    session_id: str
    status: SessionStatus
    turn_index: int
    assistant_message: str
    triggered_hazards: list[str] = Field(default_factory=list)
    next_question: dict[str, object] | None = None
    ready_for_report: bool = False


class DiagnosticReportResponse(BaseModel):
    report_id: str
    session_id: str
    generated_at: datetime
    device_brand: str
    device_model: str
    input_mode: InputMode
    status: SessionStatus
    safety_check_passed: bool
    confirmed_observations: list[str] = Field(default_factory=list)
    possible_causes: list[EngineDiagnosticFinding] = Field(default_factory=list)
    approved_guidance: list[str] = Field(default_factory=list)
    professional_referral: str
    engine_status: str
    service_notice: str | None = None
    ai_summary: str | None = None
    ai_missing_information: list[str] = Field(default_factory=list)
    error_code_explanations: list[dict[str, object]] = Field(default_factory=list)
    verified_sources: list[dict[str, str]] = Field(default_factory=list)


class FeedbackRequest(BaseModel):
    helpful: bool
    comment: str = Field(default="", max_length=1000)


class FeedbackResponse(BaseModel):
    feedback_id: str
    session_id: str
    recorded: bool = True


class DeleteSessionResponse(BaseModel):
    session_id: str
    deleted: bool = True
