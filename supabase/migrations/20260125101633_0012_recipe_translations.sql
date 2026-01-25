-- 0012_recipe_translations

create table if not exists public.recipe_translations (
  recipe_id uuid not null references public.recipes(id) on delete cascade,
  locale text not null,
  title text not null,
  instructions_md text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (recipe_id, locale)
);

-- updated_at trigger
drop trigger if exists set_recipe_translations_updated_at on public.recipe_translations;
create trigger set_recipe_translations_updated_at
before update on public.recipe_translations
for each row execute function public.set_updated_at();

-- Locale format guardrail (same idea as ingredients)
alter table public.recipe_translations
  add constraint recipe_translations_locale_format_check
  check (locale ~ '^[a-z]{2}(-[A-Z]{2})?$');

alter table public.recipe_translations enable row level security;

-- READ: všichni přihlášení vidí překlady jen u publikovaných receptů
drop policy if exists recipe_translations_select_published on public.recipe_translations;
create policy recipe_translations_select_published
on public.recipe_translations for select
to authenticated
using (
  exists (
    select 1
    from public.recipes r
    where r.id = recipe_id
      and r.status = 'published'
  )
);

-- WRITE: jen contributor a pouze pro recepty, kde je creator nebo curator
drop policy if exists recipe_translations_write_contributor on public.recipe_translations;
create policy recipe_translations_write_contributor
on public.recipe_translations for all
to authenticated
using (
  public.is_recipe_contributor(auth.uid())
  and exists (
    select 1
    from public.recipes r
    where r.id = recipe_id
      and (r.created_by_user_id = auth.uid() or r.curator_user_id = auth.uid())
  )
)
with check (
  public.is_recipe_contributor(auth.uid())
  and exists (
    select 1
    from public.recipes r
    where r.id = recipe_id
      and (r.created_by_user_id = auth.uid() or r.curator_user_id = auth.uid())
  )
);