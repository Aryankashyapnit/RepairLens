# RepairLens API Reference (`/api/v1`)

Interactive OpenAPI documentation when running locally:
- Swagger UI: `http://127.0.0.1:8000/docs`
- ReDoc: `http://127.0.0.1:8000/redoc`

## Authentication
All `/sessions/{session_id}/*` endpoints require:
```http
Authorization: Bearer <session_token>
```
Tokens are generated per session (`secrets.token_urlsafe(32)`), returned once on creation, and stored server-side only as SHA-256 hashes.

## Endpoints

| Method | Path | Auth | Purpose |
| --- | --- | --- | --- |
| `GET` | `/api/v1/health` | None | Liveness + honest integration status (`supabase`, `cpp_engine`, `ai_gemini`) |
| `POST` | `/api/v1/sessions` | None | Create session (`input_mode`, optional `initial_prompt`); returns `201` + `session_token` |
| `POST` | `/api/v1/sessions/{id}/safety` | Bearer | Mandatory hazard assessment; triggers `critical_stop` on any hazard |
| `POST` | `/api/v1/sessions/{id}/device` | Bearer | Set brand/model, manual entry, or `is_unknown_device: true` |
| `POST` | `/api/v1/sessions/{id}/symptoms` | Bearer | Record canonical symptom IDs + free-text hazard scan |
| `POST` | `/api/v1/sessions/{id}/media` | Bearer | Multipart image upload (`consent_confirmed=true`, JPEG/PNG/WEBP magic bytes, ≤5 MiB) |
| `POST` | `/api/v1/sessions/{id}/turns` | Bearer | Submit one conversational turn + continuous hazard scan |
| `GET` | `/api/v1/sessions/{id}/report` | Bearer | Retrieve structured report (honest `unavailable` when engine unconnected) |
| `POST` | `/api/v1/sessions/{id}/feedback` | Bearer | Submit `helpful` boolean + optional comment |
| `DELETE` | `/api/v1/sessions/{id}` | Bearer | Delete session and cascade associated records |

## Standard Error Format
```json
{
  "error": {
    "code": "critical_safety_stop",
    "message": "Human-readable explanation.",
    "request_id": "uuid"
  }
}
```
Common codes: `unauthorized` (`401`), `not_found` (`404`), `critical_safety_stop` (`409`), `consent_required` (`422`), `invalid_image_signature` (`422`), `rate_limit_exceeded` (`429`).
