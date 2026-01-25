-- 0011_recipes_core

do $$ begin
  create type public.recipe_status as enum ('draft', 'published', 'archived');
exception when duplicate_object then null;
end $$;

create table if not exists public.recipes (
  id uuid primary key default gen_random_uuid(),

  created_by_user_id uuid not null references auth.users(id) on delete restrict,
  curator_user_id uuid not null references auth.users(id) on delete restrict,

  default_servings integer not null default 2,
  status public.recipe_status not null default 'draft',

  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- updated_at trigger
drop trigger if exists set_recipes_updated_at on public.recipes;
create trigger set_recipes_updated_at
before update on public.recipes
for each row execute function public.set_updated_at();

-- Helper: contributor check
create or replace function public.is_recipe_contributor(_user_id uuid)
returns boolean
language sql
stable
as $$
  select exists (
    select 1
    from public.profiles p
    where p.user_id = _user_id
      and p.global_role = 'recipe_contributor'
  );
$$;

-- RLS
alter table public.recipes enable row level security;

-- READ: všichni přihlášení vidí published
drop policy if exists recipes_select_published on public.recipes;
create policy recipes_select_published
on public.recipes for select
to authenticated
using (status = 'published');

-- INSERT: jen contributor, creator = auth.uid(), curator musí být taky contributor
drop policy if exists recipes_insert_contributor on public.recipes;
create policy recipes_insert_contributor
on public.recipes for insert
to authenticated
with check (
  public.is_recipe_contributor(auth.uid())
  and created_by_user_id = auth.uid()
  and public.is_recipe_contributor(curator_user_id)
);

-- UPDATE: jen contributor, a musí být buď creator nebo curator
-- (kurátora můžeš změnit jen na jiného contributora)
drop policy if exists recipes_update_contributor_curator on public.recipes;
create policy recipes_update_contributor_curator
on public.recipes for update
to authenticated
using (
  public.is_recipe_contributor(auth.uid())
  and (created_by_user_id = auth.uid() or curator_user_id = auth.uid())
)
with check (
  public.is_recipe_contributor(auth.uid())
  and public.is_recipe_contributor(curator_user_id)
);

-- DELETE: zatím zakázáno (úmyslně). Až budeme mít životní cyklus, přidáme policy nebo RPC.