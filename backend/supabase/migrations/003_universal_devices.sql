-- RepairLens Universal Device Ecosystem Migration (003)
-- Backward-compatible: preserves all existing smartphone records and sessions.

CREATE TABLE IF NOT EXISTS public.device_categories (
    id TEXT PRIMARY KEY,
    display_name TEXT NOT NULL,
    domain_group TEXT NOT NULL, -- consumer_electronics | home_appliances | electrical_equipment | industrial_future
    support_status TEXT NOT NULL DEFAULT 'experimental', -- supported | experimental | unsupported
    description TEXT NOT NULL DEFAULT '',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.device_brands (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    category_id TEXT NOT NULL REFERENCES public.device_categories(id) ON DELETE CASCADE,
    brand_name TEXT NOT NULL,
    region_focus TEXT NOT NULL DEFAULT 'global',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (category_id, brand_name)
);

CREATE TABLE IF NOT EXISTS public.device_safety_rules (
    id TEXT PRIMARY KEY,
    category_id TEXT REFERENCES public.device_categories(id) ON DELETE CASCADE,
    hazard_label TEXT NOT NULL,
    trigger_keywords JSONB NOT NULL DEFAULT '[]'::jsonb,
    emergency_steps JSONB NOT NULL DEFAULT '[]'::jsonb,
    requires_critical_stop BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.device_models
    ADD COLUMN IF NOT EXISTS category_id TEXT NOT NULL DEFAULT 'smartphones';

ALTER TABLE public.diagnostic_faults
    ADD COLUMN IF NOT EXISTS device_category TEXT NOT NULL DEFAULT 'smartphones';

ALTER TABLE public.diagnostic_sessions
    ADD COLUMN IF NOT EXISTS device_category TEXT NOT NULL DEFAULT 'smartphones';

ALTER TABLE public.diagnostic_reports
    ADD COLUMN IF NOT EXISTS device_category TEXT NOT NULL DEFAULT 'smartphones';

CREATE INDEX IF NOT EXISTS idx_device_models_category ON public.device_models (category_id);
CREATE INDEX IF NOT EXISTS idx_diagnostic_faults_category ON public.diagnostic_faults (device_category);
CREATE INDEX IF NOT EXISTS idx_diagnostic_sessions_category ON public.diagnostic_sessions (device_category);

ALTER TABLE public.device_categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.device_brands ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.device_safety_rules ENABLE ROW LEVEL SECURITY;

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_policies WHERE tablename = 'device_categories' AND policyname = 'public_read_device_categories'
    ) THEN
        CREATE POLICY public_read_device_categories ON public.device_categories FOR SELECT USING (true);
    END IF;
    IF NOT EXISTS (
        SELECT 1 FROM pg_policies WHERE tablename = 'device_brands' AND policyname = 'public_read_device_brands'
    ) THEN
        CREATE POLICY public_read_device_brands ON public.device_brands FOR SELECT USING (true);
    END IF;
    IF NOT EXISTS (
        SELECT 1 FROM pg_policies WHERE tablename = 'device_safety_rules' AND policyname = 'public_read_device_safety_rules'
    ) THEN
        CREATE POLICY public_read_device_safety_rules ON public.device_safety_rules FOR SELECT USING (true);
    END IF;
END $$;

INSERT INTO public.device_categories (id, display_name, domain_group, support_status, description)
VALUES
    ('smartphones', 'Smartphones', 'consumer_electronics', 'supported', 'Android & iOS smartphones (32 reviewed records)'),
    ('laptops', 'Laptops & Computers', 'consumer_electronics', 'experimental', 'Windows, macOS & Linux laptops (30 draft records)'),
    ('air_conditioners', 'Air Conditioners', 'home_appliances', 'experimental', 'Split, window & inverter ACs (30 draft records)'),
    ('refrigerators', 'Refrigerators', 'home_appliances', 'experimental', 'Single, double & side-by-side fridges (30 draft records)'),
    ('washing_machines', 'Washing Machines', 'home_appliances', 'experimental', 'Front-load & top-load washers (30 draft records)'),
    ('televisions', 'Televisions', 'consumer_electronics', 'experimental', 'LED, QLED, OLED & Smart TVs (30 draft records)'),
    ('kitchen_appliances', 'Kitchen Appliances', 'home_appliances', 'unsupported', 'Microwaves, mixer grinders, kettles, induction cooktops (safety-gated)'),
    ('electrical_equipment', 'Electrical Equipment', 'electrical_equipment', 'unsupported', 'Fans, motors, pumps, inverters, UPS, batteries, solar (safety-gated)')
ON CONFLICT (id) DO NOTHING;
