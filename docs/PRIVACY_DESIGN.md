# RepairLens Privacy Design

## Data Minimization
- No account registration or email/phone required in Alpha.
- No personal identifiers are required in Technician Handover summaries.
- Local-only history option keeps diagnostic summaries on the user's device.

## Session Security
- Per-session opaque Bearer tokens generated with `secrets.token_urlsafe(32)`.
- Only **SHA-256 hashes** are stored in memory or PostgreSQL (`diagnostic_sessions.session_token_hash`).
- Constant-time comparison via `hmac.compare_digest`.

## Media Privacy
- Camera access is strictly optional (full text-only parity).
- Backend rejects uploads unless `consent_confirmed=true` and file magic bytes match declared MIME type (`JPEG`, `PNG`, `WEBP`, ≤5 MiB).
- Supabase Storage bucket `repairlens-private-media` is configured with `public = false`.
- Handover summaries default to excluding attached photos.

## Retention & Deletion
- Sessions expire after 24 hours (`expires_at`).
- `DELETE /api/v1/sessions/{session_id}` deletes the session and cascades turns, media metadata, reports, and feedback.
- `public.purge_expired_diagnostic_sessions()` cleans up expired rows in PostgreSQL.
- Settings screen provides one-tap **Clear cached photos** and **Delete all local history**.
