-- 0015_recipe_ingredients

create table if not exists public.recipe_ingredients (
  recipe_id uuid not null references public.recipes(id) on delete cascade,
  ingredient_id uuid not null references public.ingredients(id) on delete restrict,

  quantity numeric not null check (quantity > 0),
  unit public.unit_code not null default 'g',

  note text,
  sort_order integer not null default 0,

  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),

  primary key (recipe_id, ingredient_id, sort_order)
);

drop trigger if exists set_recipe_ingredients_updated_at on public.recipe_ingredients;
create trigger set_recipe_ingredients_updated_at
before update on public.recipe_ingredients
for each row execute function public.set_updated_at();

create index if not exists recipe_ingredients_recipe_id_idx
  on public.recipe_ingredients (recipe_id);

create index if not exists recipe_ingredients_ingredient_id_idx
  on public.recipe_ingredients (ingredient_id);

alter table public.recipe_ingredients enable row level security;

-- READ: authenticated jen pro published recepty
drop policy if exists recipe_ingredients_select_published on public.recipe_ingredients;
create policy recipe_ingredients_select_published
on public.recipe_ingredients for select
to authenticated
using (
  exists (
    select 1
    from public.recipes r
    where r.id = recipe_id
      and r.status = 'published'
  )
);

-- WRITE: contributor + jen pro recepty kde je creator/curator
drop policy if exists recipe_ingredients_write_contributor on public.recipe_ingredients;
create policy recipe_ingredients_write_contributor
on public.recipe_ingredients for all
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