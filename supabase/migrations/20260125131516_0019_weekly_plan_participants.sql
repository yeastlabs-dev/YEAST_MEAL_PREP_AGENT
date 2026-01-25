-- 0019_weekly_plan_participants

create table if not exists public.weekly_plan_participants (
  weekly_plan_id uuid not null references public.weekly_plans(id) on delete cascade,
  person_id uuid not null references public.household_people(id) on delete cascade,

  created_by_user_id uuid not null references auth.users(id) on delete restrict,
  created_at timestamptz not null default now(),

  primary key (weekly_plan_id, person_id)
);

create index if not exists weekly_plan_participants_person_id_idx
  on public.weekly_plan_participants (person_id);

alter table public.weekly_plan_participants enable row level security;

-- READ: tenant member can view participants of plans in their tenant
drop policy if exists weekly_plan_participants_select_member on public.weekly_plan_participants;
create policy weekly_plan_participants_select_member
on public.weekly_plan_participants for select
to authenticated
using (
  exists (
    select 1
    from public.weekly_plans wp
    where wp.id = weekly_plan_id
      and public.is_tenant_member(wp.tenant_id)
  )
);

-- INSERT: admin/owner of the plan tenant; person must belong to same tenant
drop policy if exists weekly_plan_participants_insert_admin on public.weekly_plan_participants;
create policy weekly_plan_participants_insert_admin
on public.weekly_plan_participants for insert
to authenticated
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

-- DELETE: admin/owner of the plan tenant
drop policy if exists weekly_plan_participants_delete_admin on public.weekly_plan_participants;
create policy weekly_plan_participants_delete_admin
on public.weekly_plan_participants for delete
to authenticated
using (
  exists (
    select 1
    from public.weekly_plans wp
    where wp.id = weekly_plan_id
      and public.is_tenant_admin_or_owner(wp.tenant_id)
  )
);