-- 0021_weekly_plan_participant_day_slots

do $$ begin
  create type public.meal_slot as enum ('breakfast', 'snack_1', 'lunch', 'snack_2', 'dinner');
exception when duplicate_object then null;
end $$;

create table if not exists public.weekly_plan_participant_day_slots (
  weekly_plan_id uuid not null,
  person_id uuid not null,
  day_date date not null,

  slot public.meal_slot not null,
  included_in_prep boolean not null default true,

  -- if NULL => use weekly_plan_participant_days.energy_mode
  energy_mode_override public.energy_mode,

  created_by_user_id uuid not null references auth.users(id) on delete restrict,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),

  primary key (weekly_plan_id, person_id, day_date, slot),

  constraint wpp_day_slots_parent_fk
    foreign key (weekly_plan_id, person_id, day_date)
    references public.weekly_plan_participant_days (weekly_plan_id, person_id, day_date)
    on delete cascade
);

drop trigger if exists set_wpp_day_slots_updated_at on public.weekly_plan_participant_day_slots;
create trigger set_wpp_day_slots_updated_at
before update on public.weekly_plan_participant_day_slots
for each row execute function public.set_updated_at();

create index if not exists wpp_day_slots_person_id_idx
  on public.weekly_plan_participant_day_slots (person_id);

create index if not exists wpp_day_slots_day_date_idx
  on public.weekly_plan_participant_day_slots (day_date);

alter table public.weekly_plan_participant_day_slots enable row level security;

-- READ: tenant member can view slots for plans in their tenant
drop policy if exists wpp_day_slots_select_member on public.weekly_plan_participant_day_slots;
create policy wpp_day_slots_select_member
on public.weekly_plan_participant_day_slots for select
to authenticated
using (
  exists (
    select 1
    from public.weekly_plans wp
    where wp.id = weekly_plan_id
      and public.is_tenant_member(wp.tenant_id)
  )
);

-- WRITE: admin/owner only, and person must belong to same tenant as the plan
drop policy if exists wpp_day_slots_write_admin on public.weekly_plan_participant_day_slots;
create policy wpp_day_slots_write_admin
on public.weekly_plan_participant_day_slots for all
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