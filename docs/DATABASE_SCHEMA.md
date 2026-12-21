# RepairLens Database Schema (Supabase PostgreSQL)

Migration file: [`backend/supabase/migrations/001_initial_schema.sql`](../backend/supabase/migrations/001_initial_schema.sql)  
**Status:** Applied and live CRUD verified for `diagnostic_sessions`.

## Tables (11 Total)

| Table | Purpose | RLS Policy |
| --- | --- | --- |
| `verified_sources` | Provenance for reviewed fault rules and actions | RLS enabled (service role write) |
| `device_models` | Brand/model catalog (`unique (brand, model)`) | Public read where `is_active = true` |
| `diagnostic_faults` | Canonical fault entries keyed by `rule_id` | RLS enabled |
| `fault_signals` | Symptom keys mapped to faults & critical flag | RLS enabled |
| `diagnostic_questions` | Ordered conversational follow-up prompts (`jsonb` options) | Public read where `is_active = true` |
| `approved_troubleshooting_actions` | Reviewed safe checks vs. professional-only actions | Public read where `is_approved = true` & `risk_level = 'safe_user_check'` |
| `diagnostic_sessions` | Active sessions, hashed token, safety state, TTL (`expires_at`) | Owner-only via `auth.uid() = owner_user_id` |
| `conversation_turns` | Ordered turn log (`ON DELETE CASCADE`) | Owner-only via parent session |
| `uploaded_media` | Private media metadata, SHA-256 checksum, `consent_confirmed = true` | Owner-only via parent session |
| `diagnostic_reports` | Structured reports (**no percentage columns**) | Owner read via parent session |
| `user_feedback` | User helpfulness feedback | Owner insert via parent session |

## Storage & Retention
- **Private bucket:** `repairlens-private-media` (`public = false`, max 5 MiB, `image/jpeg`, `image/png`, `image/webp`).
- **TTL cleanup:** `public.purge_expired_diagnostic_sessions()` removes expired sessions and cascades child rows.
