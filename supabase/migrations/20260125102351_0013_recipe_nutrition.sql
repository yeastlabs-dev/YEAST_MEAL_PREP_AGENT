-- 0013_recipe_nutrition

create table if not exists public.recipe_nutrition (
  recipe_id uuid primary key references public.recipes(id) on delete cascade,

  kcal_total numeric not null check (kcal_total >= 0),
  protein_g_total numeric not null check (protein_g_total >= 0),
  carbs_g_total numeric not null check (carbs_g_total >= 0),
  fat_g_total numeric not null check (fat_g_total >= 0),

  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

drop trigger if exists set_recipe_nutrition_updated_at on public.recipe_nutrition;
create trigger set_recipe_nutrition_updated_at
before update on public.recipe_nutrition
for each row execute function public.set_updated_at();

alter table public.recipe_nutrition enable row level security;

-- READ: authenticated jen pro published recepty
drop policy if exists recipe_nutrition_select_published on public.recipe_nutrition;
create policy recipe_nutrition_select_published
on public.recipe_nutrition for select
to authenticated
using (
  exists (
    select 1
    from public.recipes r
    where r.id = recipe_id
      and r.status = 'published'
  )
);

-- WRITE: contributor a pouze pro recepty, kde je creator nebo curator
drop policy if exists recipe_nutrition_write_contributor on public.recipe_nutrition;
create policy recipe_nutrition_write_contributor
on public.recipe_nutrition for all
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