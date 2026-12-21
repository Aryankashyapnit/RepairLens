-- RepairLens V1 Initial Database Schema (Supabase-compatible PostgreSQL)
-- Run in a staging/production Supabase project only after reviewing credentials and policies.
-- NOT automatically applied to any live database by this repository setup.

create extension if not exists "pgcrypto";

-- 1. Verified sources (knowledge base provenance)
create table if not exists public.verified_sources (
    id uuid primary key default gen_random_uuid(),
    title text not null,
    publisher text not null,
    url text,
    source_type text not null check (source_type in ('manufacturer', 'safety_standard', 'repair_manual', 'internal_review')),
    reviewed_at timestamptz,
    created_at timestamptz not null default now()
);

-- 2. Device models catalog
create table if not exists public.device_models (
    id uuid primary key default gen_random_uuid(),
    brand text not null,
    model text not null,
    release_year integer check (release_year is null or (release_year >= 2010 and release_year <= 2100)),
    is_active boolean not null default true,
    created_at timestamptz not null default now(),
    unique (brand, model)
);

-- 3. Diagnostic faults (aligned with Komal's C++ rule IDs)
create table if not exists public.diagnostic_faults (
    id uuid primary key default gen_random_uuid(),
    rule_id text not null unique,
    title text not null,
    category text not null check (category in ('battery', 'charging', 'display', 'thermal', 'audio', 'camera', 'other')),
    severity text not null check (severity in ('low', 'medium', 'high', 'critical')),
    description text not null,
    source_id uuid references public.verified_sources(id) on delete set null,
    created_at timestamptz not null default now()
);

-- 4. Fault signals (canonical symptoms mapped to faults)
create table if not exists public.fault_signals (
    id uuid primary key default gen_random_uuid(),
    signal_key text not null unique,
    label text not null,
    category text not null,
    is_critical_hazard boolean not null default false,
    fault_id uuid references public.diagnostic_faults(id) on delete set null,
    created_at timestamptz not null default now()
);

-- 5. Diagnostic questions (conversational follow-up prompts)
create table if not exists public.diagnostic_questions (
    id uuid primary key default gen_random_uuid(),
    question_key text not null unique,
    prompt text not null,
    helper_text text not null default '',
    options jsonb not null default '[]'::jsonb,
    display_order integer not null default 0,
    is_safety_sensitive boolean not null default false,
    is_active boolean not null default true,
    created_at timestamptz not null default now()
);

-- 6. Approved troubleshooting actions (never includes unsafe DIY opening instructions)
create table if not exists public.approved_troubleshooting_actions (
    id uuid primary key default gen_random_uuid(),
    action_key text not null unique,
    instruction text not null,
    risk_level text not null check (risk_level in ('safe_user_check', 'professional_only')),
    is_approved boolean not null default false,
    fault_id uuid references public.diagnostic_faults(id) on delete cascade,
    source_id uuid references public.verified_sources(id) on delete set null,
    reviewed_by text,
    reviewed_at timestamptz,
    created_at timestamptz not null default now()
);

-- 7. Diagnostic sessions (session-scoped token hash, TTL expiry, cascade delete)
create table if not exists public.diagnostic_sessions (
    id uuid primary key default gen_random_uuid(),
    session_token_hash text not null,
    owner_user_id uuid references auth.users(id) on delete cascade,
    device_model_id uuid references public.device_models(id) on delete set null,
    device_brand text not null default 'Unknown',
    device_model text not null default 'Unspecified device',
    is_manual_device boolean not null default false,
    is_unknown_device boolean not null default false,
    input_mode text not null check (input_mode in ('text_only', 'camera_and_text')) default 'text_only',
    status text not null check (status in ('created', 'safety_passed', 'critical_stop', 'in_progress', 'completed', 'service_unavailable')) default 'created',
    safety_check_passed boolean not null default false,
    triggered_hazards jsonb not null default '[]'::jsonb,
    symptom_ids jsonb not null default '[]'::jsonb,
    observations jsonb not null default '[]'::jsonb,
    questionnaire_answers jsonb not null default '{}'::jsonb,
    expires_at timestamptz not null default (now() + interval '24 hours'),
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);

-- 8. Conversation turns
create table if not exists public.conversation_turns (
    id uuid primary key default gen_random_uuid(),
    session_id uuid not null references public.diagnostic_sessions(id) on delete cascade,
    turn_index integer not null check (turn_index >= 0),
    role text not null check (role in ('user', 'assistant', 'system')),
    content text not null,
    question_key text,
    selected_option_id text,
    created_at timestamptz not null default now(),
    unique (session_id, turn_index)
);

-- 9. Uploaded media metadata (stored in private bucket with explicit consent)
create table if not exists public.uploaded_media (
    id uuid primary key default gen_random_uuid(),
    session_id uuid not null references public.diagnostic_sessions(id) on delete cascade,
    storage_bucket text not null default 'repairlens-private-media',
    storage_path text not null unique,
    content_type text not null check (content_type in ('image/jpeg', 'image/png', 'image/webp')),
    size_bytes integer not null check (size_bytes > 0 and size_bytes <= 5242880),
    sha256_checksum text not null,
    consent_confirmed boolean not null default false check (consent_confirmed = true),
    expires_at timestamptz not null default (now() + interval '24 hours'),
    created_at timestamptz not null default now()
);

-- 10. Diagnostic reports (NO fabricated accuracy percentage columns)
create table if not exists public.diagnostic_reports (
    id uuid primary key default gen_random_uuid(),
    session_id uuid not null references public.diagnostic_sessions(id) on delete cascade,
    engine_contract_version text not null default '1.0.0',
    engine_status text not null check (engine_status in ('ok', 'not_implemented', 'unavailable', 'error')),
    confirmed_observations jsonb not null default '[]'::jsonb,
    possible_causes jsonb not null default '[]'::jsonb,
    approved_guidance jsonb not null default '[]'::jsonb,
    professional_referral text not null,
    service_notice text,
    created_at timestamptz not null default now()
);

-- 11. User feedback
create table if not exists public.user_feedback (
    id uuid primary key default gen_random_uuid(),
    session_id uuid not null references public.diagnostic_sessions(id) on delete cascade,
    helpful boolean not null,
    comment text not null default '',
    created_at timestamptz not null default now()
);

-- Indexes
create index if not exists idx_sessions_expires_at on public.diagnostic_sessions(expires_at);
create index if not exists idx_sessions_owner_user on public.diagnostic_sessions(owner_user_id);
create index if not exists idx_sessions_status on public.diagnostic_sessions(status);
create index if not exists idx_turns_session_id on public.conversation_turns(session_id);
create index if not exists idx_media_session_id on public.uploaded_media(session_id);
create index if not exists idx_media_expires_at on public.uploaded_media(expires_at);
create index if not exists idx_reports_session_id on public.diagnostic_reports(session_id);
create index if not exists idx_feedback_session_id on public.user_feedback(session_id);
create index if not exists idx_faults_category on public.diagnostic_faults(category);
create index if not exists idx_actions_approved on public.approved_troubleshooting_actions(is_approved);

-- Expiry cleanup function (invoke via pg_cron or scheduled backend job)
create or replace function public.purge_expired_diagnostic_sessions()
returns integer
language plpgsql
security definer
as $$
declare
    deleted_count integer;
begin
    delete from public.diagnostic_sessions where expires_at < now();
    get diagnostics deleted_count = row_count;
    return deleted_count;
end;
$$;

-- Row Level Security (RLS)
alter table public.verified_sources enable row level security;
alter table public.device_models enable row level security;
alter table public.diagnostic_faults enable row level security;
alter table public.fault_signals enable row level security;
alter table public.diagnostic_questions enable row level security;
alter table public.approved_troubleshooting_actions enable row level security;
alter table public.diagnostic_sessions enable row level security;
alter table public.conversation_turns enable row level security;
alter table public.uploaded_media enable row level security;
alter table public.diagnostic_reports enable row level security;
alter table public.user_feedback enable row level security;

-- Read-only public catalog policies (non-sensitive reference tables)
create policy "Public read active device models"
    on public.device_models for select
    using (is_active = true);

create policy "Public read active questions"
    on public.diagnostic_questions for select
    using (is_active = true);

create policy "Public read approved safe actions"
    on public.approved_troubleshooting_actions for select
    using (is_approved = true and risk_level = 'safe_user_check');

-- Strict owner-only policies for user/session data (backend service role bypasses RLS)
create policy "Users manage own sessions"
    on public.diagnostic_sessions for all
    using (auth.uid() = owner_user_id)
    with check (auth.uid() = owner_user_id);

create policy "Users access turns of own sessions"
    on public.conversation_turns for all
    using (
        exists (
            select 1 from public.diagnostic_sessions s
            where s.id = session_id and s.owner_user_id = auth.uid()
        )
    );

create policy "Users access media of own sessions"
    on public.uploaded_media for all
    using (
        exists (
            select 1 from public.diagnostic_sessions s
            where s.id = session_id and s.owner_user_id = auth.uid()
        )
    );

create policy "Users access reports of own sessions"
    on public.diagnostic_reports for select
    using (
        exists (
            select 1 from public.diagnostic_sessions s
            where s.id = session_id and s.owner_user_id = auth.uid()
        )
    );

create policy "Users submit feedback for own sessions"
    on public.user_feedback for insert
    with check (
        exists (
            select 1 from public.diagnostic_sessions s
            where s.id = session_id and s.owner_user_id = auth.uid()
        )
    );

-- Private storage bucket for uploaded smartphone photos (Supabase Storage)
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
    'repairlens-private-media',
    'repairlens-private-media',
    false,
    5242880,
    array['image/jpeg', 'image/png', 'image/webp']
)
on conflict (id) do nothing;
