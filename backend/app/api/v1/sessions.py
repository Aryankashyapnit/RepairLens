from fastapi import APIRouter, Depends, File, Form, Header, UploadFile, status

from app.api.deps import (
    get_beta_auth_service,
    get_diagnostic_service,
    require_authorized_session,
)
from app.core.config import settings
from app.core.errors import UnauthorizedError, ValidationError
from app.repositories.session_repository import SessionRecord
from app.services.beta_auth_service import BetaAuthService
from app.schemas.diagnostics import (
    ConversationTurnRequest,
    ConversationTurnResponse,
    DeleteSessionResponse,
    DeviceIdentificationRequest,
    DeviceIdentificationResponse,
    DiagnosticReportResponse,
    ErrorCodeRequest,
    ErrorCodeResponse,
    FeedbackRequest,
    FeedbackResponse,
    MediaUploadResponse,
    SafetyAssessmentRequest,
    SafetyAssessmentResponse,
    SessionCreateRequest,
    SessionCreateResponse,
    SymptomSubmissionRequest,
    SymptomSubmissionResponse,
)
from app.services.diagnostic_service import DiagnosticService

router = APIRouter(prefix="/sessions", tags=["diagnostics"])


@router.post(
    "",
    response_model=SessionCreateResponse,
    status_code=status.HTTP_201_CREATED,
    summary="Create a new diagnostic session",
)
def create_session(
    payload: SessionCreateRequest,
    x_beta_invite: str | None = Header(default=None, alias="X-Beta-Invite"),
    service: DiagnosticService = Depends(get_diagnostic_service),
    beta_auth: BetaAuthService = Depends(get_beta_auth_service),
) -> SessionCreateResponse:
    if settings.beta_access_code:
        # Support either server-registered revocable per-user invites or configured fallback code
        code = (x_beta_invite or "").strip()
        ok, err_msg = beta_auth.validate_and_consume(code=code)
        if not ok and code != settings.beta_access_code:
            raise UnauthorizedError(err_msg)
    return service.create_session(payload)


@router.post(
    "/{session_id}/safety",
    response_model=SafetyAssessmentResponse,
    summary="Submit mandatory safety assessment",
)
def submit_safety(
    payload: SafetyAssessmentRequest,
    session: SessionRecord = Depends(require_authorized_session),
    service: DiagnosticService = Depends(get_diagnostic_service),
) -> SafetyAssessmentResponse:
    return service.submit_safety(session, payload)


@router.post(
    "/{session_id}/device",
    response_model=DeviceIdentificationResponse,
    summary="Identify device (catalog, manual, or unknown)",
)
def identify_device(
    payload: DeviceIdentificationRequest,
    session: SessionRecord = Depends(require_authorized_session),
    service: DiagnosticService = Depends(get_diagnostic_service),
) -> DeviceIdentificationResponse:
    return service.identify_device(session, payload)


@router.post(
    "/{session_id}/symptoms",
    response_model=SymptomSubmissionResponse,
    summary="Submit symptoms and free-text description",
)
def submit_symptoms(
    payload: SymptomSubmissionRequest,
    session: SessionRecord = Depends(require_authorized_session),
    service: DiagnosticService = Depends(get_diagnostic_service),
) -> SymptomSubmissionResponse:
    return service.submit_symptoms(session, payload)


@router.post(
    "/{session_id}/media",
    response_model=MediaUploadResponse,
    status_code=status.HTTP_201_CREATED,
    summary="Upload optional photo with explicit consent and validation",
)
async def upload_media(
    file: UploadFile = File(...),
    consent_confirmed: bool = Form(default=False),
    scan_mode: str = Form(default="device"),
    session: SessionRecord = Depends(require_authorized_session),
    service: DiagnosticService = Depends(get_diagnostic_service),
) -> MediaUploadResponse:
    chunks: list[bytes] = []
    total = 0
    while True:
        chunk = await file.read(65536)
        if not chunk:
            break
        total += len(chunk)
        if total > settings.max_upload_bytes:
            raise ValidationError(
                f"Uploaded file exceeds maximum allowed size of {settings.max_upload_bytes} bytes.",
                code="file_too_large",
            )
        chunks.append(chunk)
    content = b"".join(chunks)
    return service.upload_media(
        session,
        data=content,
        declared_content_type=file.content_type,
        consent_confirmed=consent_confirmed,
        scan_mode=scan_mode,
    )


@router.post(
    "/{session_id}/error-code",
    response_model=ErrorCodeResponse,
    summary="Resolve an appliance error code strictly by brand and category",
)
def lookup_error_code(
    payload: ErrorCodeRequest,
    session: SessionRecord = Depends(require_authorized_session),
    service: DiagnosticService = Depends(get_diagnostic_service),
) -> ErrorCodeResponse:
    return service.lookup_error_code(session, payload)


@router.post(
    "/{session_id}/turns",
    response_model=ConversationTurnResponse,
    summary="Submit a conversational diagnostic turn",
)
def submit_turn(
    payload: ConversationTurnRequest,
    session: SessionRecord = Depends(require_authorized_session),
    service: DiagnosticService = Depends(get_diagnostic_service),
) -> ConversationTurnResponse:
    return service.add_conversation_turn(session, payload)


@router.get(
    "/{session_id}/report",
    response_model=DiagnosticReportResponse,
    summary="Retrieve structured diagnostic report",
)
def get_report(
    session: SessionRecord = Depends(require_authorized_session),
    service: DiagnosticService = Depends(get_diagnostic_service),
) -> DiagnosticReportResponse:
    return service.get_report(session)


@router.post(
    "/{session_id}/feedback",
    response_model=FeedbackResponse,
    status_code=status.HTTP_201_CREATED,
    summary="Submit user feedback for a diagnostic session",
)
def submit_feedback(
    payload: FeedbackRequest,
    session: SessionRecord = Depends(require_authorized_session),
    service: DiagnosticService = Depends(get_diagnostic_service),
) -> FeedbackResponse:
    return service.submit_feedback(session, payload)


@router.delete(
    "/{session_id}",
    response_model=DeleteSessionResponse,
    summary="Delete a session and all associated data",
)
def delete_session(
    session: SessionRecord = Depends(require_authorized_session),
    service: DiagnosticService = Depends(get_diagnostic_service),
) -> DeleteSessionResponse:
    return service.delete_session(session.session_id)
