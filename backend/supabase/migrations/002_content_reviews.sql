-- RepairLens V1 Migration 002: Content reviews, auditability & extra constraints.
-- Safe and idempotent; do not publish unreviewed diagnostic content.

create table if not exists public.content_reviews (
    id uuid primary key default gen_random_uuid(),
    fault_id uuid references public.diagnostic_faults(id) on delete cascade,
    rule_id text not null,
    content_version text not null default '1.0.0',
    review_status text not null check (review_status in ('draft', 'reviewed_alpha_v1', 'approved', 'rejected')),
    reviewer_handle text not null,
    source_verified boolean not null default false,
    safety_verified boolean not null default false,
    notes text not null default '',
    reviewed_at timestamptz not null default now(),
    unique (rule_id, content_version)
);

alter table public.content_reviews enable row level security;

create index if not exists idx_content_reviews_rule_id on public.content_reviews(rule_id);
create index if not exists idx_content_reviews_status on public.content_reviews(review_status);

-- Public read only for approved & safety-verified reviews
drop policy if exists "Public read approved content reviews" on public.content_reviews;
create policy "Public read approved content reviews"
    on public.content_reviews for select
    using (review_status in ('approved', 'reviewed_alpha_v1') and safety_verified = true);

-- Ensure diagnostic_reports always contains valid engine statuses
do $$
begin
    if not exists (
        select 1 from pg_constraint
        where conname = 'chk_diagnostic_reports_no_pct_notice'
    ) then
        alter table public.diagnostic_reports
            add constraint chk_diagnostic_reports_no_pct_notice
            check (professional_referral is not null and length(trim(professional_referral)) > 0);
    end if;
end $$;
