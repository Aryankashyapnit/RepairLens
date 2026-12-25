-- RepairLens Revocable Private Beta Invitations (004)
CREATE TABLE IF NOT EXISTS public.beta_invitations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    invite_code_hash TEXT NOT NULL UNIQUE,
    tester_label TEXT NOT NULL DEFAULT 'beta-tester',
    max_sessions INT NOT NULL DEFAULT 25,
    sessions_used INT NOT NULL DEFAULT 0,
    is_revoked BOOLEAN NOT NULL DEFAULT FALSE,
    expires_at TIMESTAMPTZ NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_beta_invitations_hash ON public.beta_invitations (invite_code_hash);
ALTER TABLE public.beta_invitations ENABLE ROW LEVEL SECURITY;
