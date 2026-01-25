

-- 0010_loosen_locale_checks
-- Goal: allow adding more locales beyond just ('en','cs') while keeping a sane format guardrail.

-- Drop the old hardcoded CHECK constraint on ingredient_aliases.locale (created in 0008).
-- We locate it by matching the constraint definition text to avoid relying on an auto-generated name.
DO $$
DECLARE
  c RECORD;
BEGIN
  FOR c IN
    SELECT conname
    FROM pg_constraint
    WHERE conrelid = 'public.ingredient_aliases'::regclass
      AND contype = 'c'
      AND pg_get_constraintdef(oid) ILIKE '%locale%in%(%en%cs%'
  LOOP
    EXECUTE format('ALTER TABLE public.ingredient_aliases DROP CONSTRAINT %I', c.conname);
  END LOOP;
END $$;

-- Add a future-proof locale format check.
-- Accepts: "en", "cs", "en-US", "pt-BR" (language + optional region).
-- Keep it strict enough for data quality; validate richer BCP47 tags in app code later if needed.
ALTER TABLE public.ingredient_aliases
  ADD CONSTRAINT ingredient_aliases_locale_format_check
  CHECK (locale ~ '^[a-z]{2}(-[A-Z]{2})?$');