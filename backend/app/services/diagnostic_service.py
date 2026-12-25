"""Application service orchestrating RepairLens V1 conversational diagnostic flow."""

from datetime import datetime, timezone
from uuid import uuid4

from app.core.config import settings
from app.core.errors import NotFoundError, SafetyStopError
from app.core.security import generate_session_token, hash_token
from app.repositories.session_repository import SessionRecord, SessionRepository
from app.schemas.common import SessionStatus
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
from app.schemas.engine import EngineSymptomInput
from app.services.ai_service import AIExplanationRequest, AIService
from app.services.engine_bridge import DiagnosticEngineBridge
from app.services.error_code_service import resolve_error_code
from app.services.media_service import validate_image_upload
from app.services.source_registry import lookup_sources
from app.services.safety_service import (
    APPROVED_SAFE_GUIDANCE,
    EMERGENCY_STEPS,
    PROFESSIONAL_REFERRAL_MESSAGE,
    evaluate_structured_safety,
    filter_approved_actions,
    scan_text_for_hazards,
)

FOLLOW_UP_QUESTIONS: list[dict[str, object]] = [
    {
        "id": "onset",
        "prompt": "When did you first notice the issue?",
        "options": [
            {"id": "today", "label": "Today / suddenly"},
            {"id": "past_week", "label": "Within the past week"},
            {"id": "gradual", "label": "Gradually over weeks or months"},
            {"id": "unsure", "label": "Not sure"},
        ],
    },
    {
        "id": "warmth_context",
        "prompt": "Does the phone feel warm only while charging, or even when sitting idle?",
        "options": [
            {"id": "charging_only", "label": "Only while charging"},
            {"id": "normal_use", "label": "During normal apps or browsing"},
            {
                "id": "while_idle",
                "label": "Even while idle / screen off",
                "triggers_critical": True,
            },
            {"id": "not_warm", "label": "Doesn't feel warm / not sure"},
        ],
    },
]


class DiagnosticService:
    def __init__(
        self,
        repository: SessionRepository,
        engine_bridge: DiagnosticEngineBridge,
        ai_service: AIService | None = None,
    ) -> None:
        self._repo = repository
        self._engine = engine_bridge
        self._ai = ai_service or AIService()

    def create_session(self, req: SessionCreateRequest) -> SessionCreateResponse:
        token = generate_session_token()
        initial_turns: list[dict[str, object]] = []
        initial_hazards: list[str] = []
        initial_status = SessionStatus.CREATED
        if req.initial_prompt:
            initial_turns.append(
                {
                    "turn_index": 0,
                    "role": "user",
                    "content": req.initial_prompt.strip(),
                }
            )
            hazards = scan_text_for_hazards(req.initial_prompt)
            if hazards:
                initial_hazards = list(dict.fromkeys(hazards))
                initial_status = SessionStatus.CRITICAL_STOP

        record = self._repo.create(
            token_hash=hash_token(token),
            input_mode=req.input_mode,
            ttl_hours=settings.session_ttl_hours,
            status=initial_status,
            triggered_hazards=initial_hazards,
            turns=initial_turns,
        )
        if req.device_category and req.device_category != "auto":
            record.device_category = req.device_category.strip().lower()
            self._repo.save(record)

        return SessionCreateResponse(
            session_id=record.session_id,
            session_token=token,
            status=record.status,
            expires_at=record.expires_at,
            safety_check_required=True,
        )

    def _halt_for_safety(self, record: SessionRecord, hazards: list[str]) -> None:
        record.safety_check_passed = False
        record.status = SessionStatus.CRITICAL_STOP
        for h in hazards:
            if h not in record.triggered_hazards:
                record.triggered_hazards.append(h)

    def _ensure_not_stopped_and_safe(self, record: SessionRecord) -> None:
        if record.status == SessionStatus.CRITICAL_STOP:
            raise SafetyStopError()
        if not record.safety_check_passed:
            raise SafetyStopError(
                "Mandatory safety assessment must be completed before continuing."
            )

    def submit_safety(
        self, record: SessionRecord, req: SafetyAssessmentRequest
    ) -> SafetyAssessmentResponse:
        hazards = evaluate_structured_safety(req)
        if hazards:
            self._halt_for_safety(record, hazards)
            self._repo.save(record)
            return SafetyAssessmentResponse(
                session_id=record.session_id,
                status=record.status,
                safety_check_passed=False,
                triggered_hazards=record.triggered_hazards,
                emergency_steps=EMERGENCY_STEPS,
                next_step="critical_stop",
            )

        record.safety_check_passed = True
        record.status = SessionStatus.SAFETY_PASSED
        self._repo.save(record)
        return SafetyAssessmentResponse(
            session_id=record.session_id,
            status=record.status,
            safety_check_passed=True,
            triggered_hazards=[],
            emergency_steps=[],
            next_step="device_identification",
        )

    def identify_device(
        self, record: SessionRecord, req: DeviceIdentificationRequest
    ) -> DeviceIdentificationResponse:
        self._ensure_not_stopped_and_safe(record)
        if req.device_category and req.device_category != "auto":
            record.device_category = req.device_category.strip().lower()
        if req.is_unknown_device:
            record.device_brand = "Unknown"
            record.device_model = "Unspecified device"
            record.is_unknown_device = True
            record.is_manual_device = False
        else:
            record.device_brand = req.brand.strip() or "Unknown"
            record.device_model = req.model.strip() or "Unspecified device"
            record.is_manual_device = req.is_manual_entry
            record.is_unknown_device = False
        record.status = SessionStatus.IN_PROGRESS
        self._repo.save(record)
        return DeviceIdentificationResponse(
            session_id=record.session_id,
            brand=record.device_brand,
            model=record.device_model,
            is_manual_entry=record.is_manual_device,
            is_unknown_device=record.is_unknown_device,
        )

    def submit_symptoms(
        self, record: SessionRecord, req: SymptomSubmissionRequest
    ) -> SymptomSubmissionResponse:
        self._ensure_not_stopped_and_safe(record)
        hazards = scan_text_for_hazards(req.free_text) if req.free_text else []
        if hazards:
            self._halt_for_safety(record, hazards)
            self._repo.save(record)
            return SymptomSubmissionResponse(
                session_id=record.session_id,
                status=record.status,
                recorded_observations=record.observations,
                triggered_hazards=record.triggered_hazards,
                next_question=None,
            )

        for sid in req.symptom_ids:
            clean = sid.strip()
            if clean and clean not in record.symptom_ids:
                record.symptom_ids.append(clean)
                record.observations.append(f"{clean} (user-reported)")
        if req.free_text.strip():
            record.observations.append(f"{req.free_text.strip()} (user-reported)")
        record.status = SessionStatus.IN_PROGRESS
        self._repo.save(record)
        return SymptomSubmissionResponse(
            session_id=record.session_id,
            status=record.status,
            recorded_observations=record.observations,
            next_question=FOLLOW_UP_QUESTIONS[0],
        )

    def upload_media(
        self,
        record: SessionRecord,
        *,
        data: bytes,
        declared_content_type: str | None,
        consent_confirmed: bool,
        scan_mode: str = "device",
    ) -> MediaUploadResponse:
        self._ensure_not_stopped_and_safe(record)
        validated = validate_image_upload(
            data=data,
            declared_content_type=declared_content_type,
            consent_confirmed=consent_confirmed,
        )
        media_id = str(uuid4())
        record.media.append(
            {
                "media_id": media_id,
                "content_type": validated.content_type,
                "size_bytes": validated.size_bytes,
                "sha256_checksum": validated.sha256_checksum,
                "consent_confirmed": True,
            }
        )

        if not self._ai.is_configured():
            record.observations.append("Photo attached with user consent (not analyzed yet)")
            self._repo.save(record)
            return MediaUploadResponse(
                media_id=media_id,
                session_id=record.session_id,
                content_type=validated.content_type,
                size_bytes=validated.size_bytes,
                consent_confirmed=True,
                analysis_status="not_connected",
                observations=[],
                message=(
                    "Image validated and recorded. Live AI vision analysis is not connected yet."
                ),
            )

        if scan_mode != "device":
            vision = self._ai.extract_visual_cues(
                image_bytes=data,
                mime_type=validated.content_type,
                sha256_checksum=validated.sha256_checksum,
                scan_mode=scan_mode,
            )
        else:
            vision = self._ai.extract_visual_cues(
                image_bytes=data,
                mime_type=validated.content_type,
                sha256_checksum=validated.sha256_checksum,
            )
        obs = [str(o).strip() for o in vision.get("observations", []) if str(o).strip()]
        for item in obs:
            if item not in record.observations:
                record.observations.append(item)

        if vision.get("safety_concern"):
            self._halt_for_safety(record, ["visual_hazard_detected"])
            self._repo.save(record)
            return MediaUploadResponse(
                media_id=media_id,
                session_id=record.session_id,
                content_type=validated.content_type,
                size_bytes=validated.size_bytes,
                consent_confirmed=True,
                analysis_status="safety_flagged",
                observations=obs,
                message=str(
                    vision.get("message")
                    or "Potential physical safety hazard observed in uploaded image. Diagnostics stopped."
                ),
            )

        if vision.get("is_available"):
            detected_cat = str(vision.get("device_category") or "").strip().lower()
            if (
                detected_cat
                and detected_cat != "unknown"
                and record.device_category in ("", "auto")
            ):
                record.device_category = detected_cat
            visible_codes = [str(c) for c in (vision.get("visible_error_codes") or []) if str(c).strip()]
            error_lookup = None
            if visible_codes:
                error_lookup = resolve_error_code(
                    code=visible_codes[0],
                    brand=str(vision.get("manufacturer") or record.device_brand),
                    device_category=record.device_category,
                )
            if not obs:
                obs_fallback = "Photo attached with user consent; no obvious external damage observed."
                record.observations.append(obs_fallback)
            self._repo.save(record)
            return MediaUploadResponse(
                media_id=media_id,
                session_id=record.session_id,
                content_type=validated.content_type,
                size_bytes=validated.size_bytes,
                consent_confirmed=True,
                scan_mode=scan_mode if scan_mode in ("device", "nameplate", "error_code") else "device",
                analysis_status="analyzed",
                device_category=vision.get("device_category"),
                possible_device_type=vision.get("possible_device_type"),
                visible_brand_or_model=vision.get("visible_brand_or_model"),
                manufacturer=vision.get("manufacturer") or None,
                model_number=vision.get("model_number") or None,
                specifications=list(vision.get("specifications") or []),
                visible_error_codes=visible_codes,
                needs_confirmation=bool(vision.get("needs_confirmation", False))
                or str(vision.get("image_quality", "")) in ("blurry", "dark", "partial"),
                error_code_lookup=error_lookup,
                image_quality=vision.get("image_quality"),
                observations=obs,
                missing_information=list(vision.get("missing_information") or []),
                message="Image validated and analyzed for external visual cues.",
            )

        record.observations.append("Photo attached with user consent (AI vision unavailable)")
        self._repo.save(record)
        return MediaUploadResponse(
            media_id=media_id,
            session_id=record.session_id,
            content_type=validated.content_type,
            size_bytes=validated.size_bytes,
            consent_confirmed=True,
            analysis_status="not_connected",
            observations=[],
            message=str(
                vision.get("message")
                or "Image validated and recorded. AI vision analysis was temporarily unavailable."
            ),
        )

    def add_conversation_turn(
        self, record: SessionRecord, req: ConversationTurnRequest
    ) -> ConversationTurnResponse:
        self._ensure_not_stopped_and_safe(record)
        hazards = scan_text_for_hazards(req.message)
        if req.selected_option_id == "while_idle":
            hazards.append("Overheating while idle")
        if hazards:
            self._halt_for_safety(record, hazards)
            self._repo.save(record)
            return ConversationTurnResponse(
                session_id=record.session_id,
                status=record.status,
                turn_index=len(record.turns),
                assistant_message=(
                    "Critical safety hazard detected. Please stop troubleshooting immediately "
                    "and review the emergency safety steps."
                ),
                triggered_hazards=record.triggered_hazards,
                ready_for_report=False,
            )

        turn_index = len(record.turns)
        record.turns.append(
            {
                "turn_index": turn_index,
                "role": "user",
                "content": req.message.strip(),
                "question_id": req.question_id,
                "selected_option_id": req.selected_option_id,
            }
        )
        if req.question_id and req.selected_option_id:
            record.questionnaire_answers[req.question_id] = req.selected_option_id

        asked_ids = set(record.questionnaire_answers.keys())
        remaining = [q for q in FOLLOW_UP_QUESTIONS if str(q["id"]) not in asked_ids]
        if remaining:
            next_q = remaining[0]
            reply = str(next_q["prompt"])
            ready = False
        else:
            next_q = None
            reply = "Thanks — you have enough details to view your structured diagnostic summary."
            ready = True

        self._repo.save(record)
        return ConversationTurnResponse(
            session_id=record.session_id,
            status=record.status,
            turn_index=turn_index,
            assistant_message=reply,
            next_question=next_q,
            ready_for_report=ready,
        )

    def get_report(self, record: SessionRecord) -> DiagnosticReportResponse:
        if record.status == SessionStatus.CRITICAL_STOP:
            return DiagnosticReportResponse(
                report_id=str(uuid4()),
                session_id=record.session_id,
                generated_at=datetime.now(timezone.utc),
                device_brand=record.device_brand,
                device_model=record.device_model,
                input_mode=record.input_mode,
                status=SessionStatus.CRITICAL_STOP,
                safety_check_passed=False,
                confirmed_observations=list(record.triggered_hazards),
                possible_causes=[],
                approved_guidance=EMERGENCY_STEPS,
                professional_referral=PROFESSIONAL_REFERRAL_MESSAGE,
                engine_status="bypassed_critical_safety_stop",
                service_notice=(
                    "Normal diagnostic processing was halted due to a reported critical safety hazard."
                ),
            )

        self._ensure_not_stopped_and_safe(record)
        engine_input = EngineSymptomInput(
            device_category=record.device_category or "auto",
            device_model=(
                "unknown"
                if record.is_unknown_device
                else f"{record.device_brand} {record.device_model}".strip()
            ),
            symptoms=list(record.symptom_ids),
            questionnaire_answers=dict(record.questionnaire_answers),
            include_unreviewed=False,
        )
        engine_result = self._engine.evaluate(engine_input)

        # Strict review-status gate + approved-action filter: never expose unreviewed drafts
        filtered_findings = []
        for finding in engine_result.findings:
            if finding.review_status == "ai_draft_pending_review":
                continue
            filtered_findings.append(
                finding.model_copy(
                    update={
                        "recommended_checks": filter_approved_actions(
                            finding.recommended_checks
                        )
                    }
                )
            )

        status_value = (
            SessionStatus.COMPLETED
            if engine_result.status == "ok"
            else SessionStatus.SERVICE_UNAVAILABLE
        )
        if record.status != status_value:
            record.status = status_value
            self._repo.save(record)

        # Build concise, relevant, deduplicated guidance (capped at 5 steps).
        guidance: list[str] = []
        for finding in filtered_findings:
            for check in finding.recommended_checks:
                if check not in guidance:
                    guidance.append(check)
                if len(guidance) >= 3:
                    break
            if len(guidance) >= 3:
                break

        ai_summary: str | None = None
        ai_missing: list[str] = []
        from app.services.category_registry import get_category

        cat_meta = get_category(record.device_category)
        if cat_meta is not None and cat_meta.support_status == "unsupported" and not filtered_findings:
            service_notice = (
                f"{cat_meta.display_name} is currently unsupported for automated fault diagnosis. "
                "Mandatory safety triage and qualified technician referral are provided."
            )
        else:
            service_notice = engine_result.message
        if engine_result.status == "ok" and filtered_findings and self._ai.is_configured():
            ai_res = self._ai.explain_findings(
                AIExplanationRequest(
                    device_model=engine_input.device_model,
                    user_observations=list(record.observations),
                    findings=filtered_findings,
                )
            )
            if ai_res.is_available:
                ai_summary = ai_res.plain_language_summary or None
                ai_missing = ai_res.missing_information
                for step in ai_res.safe_next_steps:
                    if step not in guidance and len(guidance) < 5:
                        guidance.append(step)
            elif not service_notice and ai_res.message:
                service_notice = ai_res.message

        for fallback_step in filter_approved_actions(APPROVED_SAFE_GUIDANCE):
            if len(guidance) >= 5:
                break
            if fallback_step not in guidance:
                guidance.append(fallback_step)

        return DiagnosticReportResponse(
            report_id=str(uuid4()),
            session_id=record.session_id,
            generated_at=datetime.now(timezone.utc),
            device_brand=record.device_brand,
            device_model=record.device_model,
            input_mode=record.input_mode,
            status=status_value,
            safety_check_passed=record.safety_check_passed,
            confirmed_observations=list(record.observations),
            possible_causes=filtered_findings,
            approved_guidance=guidance[:5],
            professional_referral=PROFESSIONAL_REFERRAL_MESSAGE,
            engine_status=engine_result.status,
            service_notice=service_notice,
            ai_summary=ai_summary,
            ai_missing_information=ai_missing,
            verified_sources=lookup_sources(
                brand=record.device_brand,
                device_category=record.device_category,
            ),
        )

    def lookup_error_code(
        self, record: SessionRecord, req: ErrorCodeRequest
    ) -> ErrorCodeResponse:
        self._ensure_not_stopped_and_safe(record)
        resolved = resolve_error_code(
            code=req.code,
            brand=req.brand or record.device_brand,
            device_category=req.device_category or record.device_category,
        )
        record.observations.append(f"Reported error code: {resolved.get('code')}")
        self._repo.save(record)
        return ErrorCodeResponse(
            session_id=record.session_id,
            status="verified" if resolved.get("status") == "verified" else "unknown",
            code=str(resolved.get("code") or ""),
            meaning=resolved.get("meaning") if isinstance(resolved.get("meaning"), str) else None,
            safe_next_step=(
                resolved.get("safe_next_step")
                if isinstance(resolved.get("safe_next_step"), str)
                else None
            ),
            source_url=(
                resolved.get("source_url")
                if isinstance(resolved.get("source_url"), str)
                else None
            ),
            message=resolved.get("message") if isinstance(resolved.get("message"), str) else None,
        )

    def submit_feedback(
        self, record: SessionRecord, req: FeedbackRequest
    ) -> FeedbackResponse:
        feedback_id = str(uuid4())
        record.feedback.append(
            {
                "feedback_id": feedback_id,
                "helpful": req.helpful,
                "comment": req.comment.strip(),
            }
        )
        self._repo.save(record)
        return FeedbackResponse(
            feedback_id=feedback_id,
            session_id=record.session_id,
            recorded=True,
        )

    def delete_session(self, session_id: str) -> DeleteSessionResponse:
        deleted = self._repo.delete(session_id)
        if not deleted:
            raise NotFoundError("Diagnostic session not found.")
        return DeleteSessionResponse(session_id=session_id, deleted=True)
