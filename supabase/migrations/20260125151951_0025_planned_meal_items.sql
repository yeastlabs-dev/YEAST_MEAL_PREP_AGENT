-- 0025_planned_meal_items

create table if not exists public.planned_meal_items (
  id uuid primary key default gen_random_uuid(),

  weekly_plan_id uuid not null,
  person_id uuid not null,
  day_date date not null,
  slot public.meal_slot not null,

  recipe_id uuid not null references public.recipes(id) on delete restrict,

  -- ordering of components inside the slot (0=main, 10=side, 20=veg, etc.)
  position integer not null default 0,

  -- scaling factor for this component for this person/slot/day
  multiplier numeric not null default 1.0
    check (multiplier > 0 and multiplier <= 10),

  notes text,

  created_by_user_id uuid not null references auth.users(id) on delete restrict,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),

  constraint planned_meal_items_parent_fk
    foreign key (weekly_plan_id, person_id, day_date, slot)
    references public.planned_meals (weekly_plan_id, person_id, day_date, slot)
    on delete cascade
);

drop trigger if exists set_planned_meal_items_updated_at on public.planned_meal_items;
create trigger set_planned_meal_items_updated_at
before update on public.planned_meal_items
for each row execute function public.set_updated_at();

create index if not exists planned_meal_items_parent_idx
  on public.planned_meal_items (weekly_plan_id, person_id, day_date, slot);

create index if not exists planned_meal_items_recipe_id_idx
  on public.planned_meal_items (recipe_id);

create index if not exists planned_meal_items_position_idx
  on public.planned_meal_items (weekly_plan_id, person_id, day_date, slot, position);

alter table public.planned_meal_items enable row level security;

-- READ: tenant member can view items for plans in their tenant
drop policy if exists planned_meal_items_select_member on public.planned_meal_items;
create policy planned_meal_items_select_member
on public.planned_meal_items for select
to authenticated
using (
  exists (
    select 1
    from public.weekly_plans wp
    where wp.id = weekly_plan_id
      and public.is_tenant_member(wp.tenant_id)
  )
);

-- WRITE: admin/owner only + person must belong to same tenant
drop policy if exists planned_meal_items_write_admin on public.planned_meal_items;
create policy planned_meal_items_write_admin
on public.planned_meal_items for all
to authenticated
using (
  exists (
    select 1
    from public.weekly_plans wp
    join public.household_people hp on hp.id = person_id
    where wp.id = weekly_plan_id
      and hp.tenant_id = wp.tenant_id
      and public.is_tenant_admin_or_owner(wp.tenant_id)
  )
)
with check (
  created_by_user_id = auth.uid()
  and exists (
    select 1
    from public.weekly_plans wp
    join public.household_people hp on hp.id = person_id
    where wp.id = weekly_plan_id
      and hp.tenant_id = wp.tenant_id
      and public.is_tenant_admin_or_owner(wp.tenant_id)
  )
);