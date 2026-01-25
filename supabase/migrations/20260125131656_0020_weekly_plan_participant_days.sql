-- 0020_weekly_plan_participant_days

do $$ begin
  create type public.energy_mode as enum ('redistribute', 'external');
exception when duplicate_object then null;
end $$;

create table if not exists public.weekly_plan_participant_days (
  weekly_plan_id uuid not null references public.weekly_plans(id) on delete cascade,
  person_id uuid not null references public.household_people(id) on delete cascade,

  -- date within the plan week
  day_date date not null,

  target_multiplier numeric not null default 1.0
    check (target_multiplier >= 0.5 and target_multiplier <= 1.5),

  energy_mode public.energy_mode not null default 'redistribute',

  created_by_user_id uuid not null references auth.users(id) on delete restrict,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),

  primary key (weekly_plan_id, person_id, day_date)
);

drop trigger if exists set_weekly_plan_participant_days_updated_at on public.weekly_plan_participant_days;
create trigger set_weekly_plan_participant_days_updated_at
before update on public.weekly_plan_participant_days
for each row execute function public.set_updated_at();

create index if not exists weekly_plan_participant_days_person_id_idx
  on public.weekly_plan_participant_days (person_id);

create index if not exists weekly_plan_participant_days_day_date_idx
  on public.weekly_plan_participant_days (day_date);

alter table public.weekly_plan_participant_days enable row level security;

-- READ: tenant member can view day settings for plans in their tenant
drop policy if exists wpp_days_select_member on public.weekly_plan_participant_days;
create policy wpp_days_select_member
on public.weekly_plan_participant_days for select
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
drop policy if exists wpp_days_write_admin on public.weekly_plan_participant_days;
create policy wpp_days_write_admin
on public.weekly_plan_participant_days for all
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