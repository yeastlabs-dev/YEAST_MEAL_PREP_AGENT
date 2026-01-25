-- 0013b_ingredients_rls

-- Enable RLS
alter table public.ingredient_categories enable row level security;
alter table public.ingredients enable row level security;
alter table public.ingredient_aliases enable row level security;

-- READ policies (authenticated can read global catalog)
drop policy if exists ingredient_categories_select_authenticated on public.ingredient_categories;
create policy ingredient_categories_select_authenticated
on public.ingredient_categories for select
to authenticated
using (true);

drop policy if exists ingredients_select_authenticated on public.ingredients;
create policy ingredients_select_authenticated
on public.ingredients for select
to authenticated
using (true);

drop policy if exists ingredient_aliases_select_authenticated on public.ingredient_aliases;
create policy ingredient_aliases_select_authenticated
on public.ingredient_aliases for select
to authenticated
using (true);

-- WRITE policies (only recipe_contributor)
drop policy if exists ingredient_categories_write_contributor on public.ingredient_categories;
create policy ingredient_categories_write_contributor
on public.ingredient_categories for all
to authenticated
using (public.is_recipe_contributor(auth.uid()))
with check (public.is_recipe_contributor(auth.uid()));

drop policy if exists ingredients_write_contributor on public.ingredients;
create policy ingredients_write_contributor
on public.ingredients for all
to authenticated
using (public.is_recipe_contributor(auth.uid()))
with check (public.is_recipe_contributor(auth.uid()));

drop policy if exists ingredient_aliases_write_contributor on public.ingredient_aliases;
create policy ingredient_aliases_write_contributor
on public.ingredient_aliases for all
to authenticated
using (public.is_recipe_contributor(auth.uid()))
with check (public.is_recipe_contributor(auth.uid()));