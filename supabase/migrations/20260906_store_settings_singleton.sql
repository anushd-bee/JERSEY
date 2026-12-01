-- MIGRATION: ENFORCE SINGLETON DESIGN FOR STORE SETTINGS
-- Prevents multiple rows from existing to ensure single source of truth

-- 1. Ensure a singleton lock column exists
ALTER TABLE public.store_settings
ADD COLUMN IF NOT EXISTS singleton_id INT DEFAULT 1;

-- 2. Update existing rows (if any) to have singleton_id = 1
UPDATE public.store_settings SET singleton_id = 1;

-- 3. Do not delete existing settings rows. Stop so they can be reviewed and
-- reconciled explicitly if the singleton constraint cannot be applied.
DO $$
BEGIN
    IF (SELECT COUNT(*) FROM public.store_settings WHERE singleton_id = 1) > 1 THEN
        RAISE EXCEPTION
            'Multiple store_settings rows exist; reconcile them before applying the singleton constraint.';
    END IF;
END;
$$;

-- 4. Add the unique constraint so no other rows can be inserted with singleton_id = 1
-- Since singleton_id defaults to 1, any new insert attempt will violate this constraint.
ALTER TABLE public.store_settings
ADD CONSTRAINT store_settings_singleton_unique UNIQUE (singleton_id);

-- 5. Add a check constraint to enforce singleton_id is ALWAYS 1
ALTER TABLE public.store_settings
ADD CONSTRAINT store_settings_singleton_check CHECK (singleton_id = 1);

-- 6. Guarantee at least one row exists
INSERT INTO public.store_settings (id, singleton_id)
SELECT gen_random_uuid(), 1
WHERE NOT EXISTS (SELECT 1 FROM public.store_settings);

-- Reload PostgREST schema cache
NOTIFY pgrst, 'reload schema';
