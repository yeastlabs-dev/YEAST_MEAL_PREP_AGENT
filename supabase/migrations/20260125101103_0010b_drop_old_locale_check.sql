-- 0010b_drop_old_locale_check
-- Drop legacy locale constraint that restricts to en/cs

ALTER TABLE public.ingredient_aliases
  DROP CONSTRAINT IF EXISTS ingredient_aliases_locale_check;