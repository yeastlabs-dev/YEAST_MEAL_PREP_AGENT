-- 0024_planned_meals

create table if not exists public.planned_meals (
  weekly_plan_id uuid not null references public.weekly_plans(id) on delete cascade,
  person_id uuid not null references public.household_people(id) on delete cascade,
  day_date date not null,
  slot public.meal_slot not null,

  -- optional: note for the slot (e.g. "post-workout version")
  notes text,

  created_by_user_id uuid not null references auth.users(id) on delete restrict,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),

  primary key (weekly_plan_id, person_id, day_date, slot),

  -- guardrail: must exist in day slots config (keeps consistency)
  constraint planned_meals_slot_exists_fk
    foreign key (weekly_plan_id, person_id, day_date, slot)
    references public.weekly_plan_participant_day_slots (weekly_plan_id, person_id, day_date, slot)
    on delete cascade
);

drop trigger if exists set_planned_meals_updated_at on public.planned_meals;
create trigger set_planned_meals_updated_at
before update on public.planned_meals
for each row execute function public.set_updated_at();

create index if not exists planned_meals_person_id_idx
  on public.planned_meals (person_id);

create index if not exists planned_meals_day_date_idx
  on public.planned_meals (day_date);

alter table public.planned_meals enable row level security;

-- READ: tenant member can view planned meals for plans in their tenant
drop policy if exists planned_meals_select_member on public.planned_meals;
create policy planned_meals_select_member
on public.planned_meals for select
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
drop policy if exists planned_meals_write_admin on public.planned_meals;
create policy planned_meals_write_admin
on public.planned_meals for all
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