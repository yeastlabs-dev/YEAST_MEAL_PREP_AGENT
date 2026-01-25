-- 0008_global_ingredients

create extension if not exists pg_trgm;
create extension if not exists unaccent;

do $$ begin
  create type public.unit_code as enum ('g', 'ml', 'pcs');
exception when duplicate_object then null;
end $$;

create table if not exists public.ingredient_categories (
  id uuid primary key default gen_random_uuid(),
  code text not null unique, -- e.g. 'meat', 'veg', 'grain'
  name_en text not null,
  name_cs text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.ingredients (
  id uuid primary key default gen_random_uuid(),
  category_id uuid references public.ingredient_categories(id) on delete set null,
  base_name_en text not null,
  default_unit public.unit_code not null default 'g',
  created_at timestamptz not null default now()
);

-- normalizační helper (lower + unaccent + trim + collapse spaces)
create or replace function public.normalize_search_key(input text)
returns text
language sql
immutable
as $$
  select regexp_replace(
           btrim(lower(unaccent(input))),
           '\s+',
           ' ',
           'g'
         );
$$;

create table if not exists public.ingredient_aliases (
  id uuid primary key default gen_random_uuid(),
  ingredient_id uuid not null references public.ingredients(id) on delete cascade,
  locale text not null check (locale in ('en','cs')),
  name text not null,
  search_key text generated always as (public.normalize_search_key(name)) stored,
  created_at timestamptz not null default now(),
  unique (locale, search_key)
);

-- indexy pro našeptávač
create index if not exists ingredient_aliases_trgm_idx
  on public.ingredient_aliases
  using gin (name gin_trgm_ops);

create index if not exists ingredient_aliases_search_key_idx
  on public.ingredient_aliases (locale, search_key);