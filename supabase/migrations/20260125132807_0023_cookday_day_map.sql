-- 0023_cookday_day_map

create table if not exists public.cookday_day_map (
  weekly_plan_id uuid not null references public.weekly_plans(id) on delete cascade,
  day_date date not null,

  cookday_group_id uuid not null references public.cookday_groups(id) on delete cascade,

  created_by_user_id uuid not null references auth.users(id) on delete restrict,
  created_at timestamptz not null default now(),

  primary key (weekly_plan_id, day_date)
);

create index if not exists cookday_day_map_group_id_idx
  on public.cookday_day_map (cookday_group_id);

alter table public.cookday_day_map enable row level security;

-- READ: tenant member can view map for plans in their tenant
drop policy if exists cookday_day_map_select_member on public.cookday_day_map;
create policy cookday_day_map_select_member
on public.cookday_day_map for select
to authenticated
using (
  exists (
    select 1
    from public.weekly_plans wp
    where wp.id = weekly_plan_id
      and public.is_tenant_member(wp.tenant_id)
  )
);

-- WRITE: admin/owner only + ensure cookday_group belongs to same weekly_plan
drop policy if exists cookday_day_map_write_admin on public.cookday_day_map;
create policy cookday_day_map_write_admin
on public.cookday_day_map for all
to authenticated
using (
  exists (
    select 1
    from public.weekly_plans wp
    where wp.id = weekly_plan_id
      and public.is_tenant_admin_or_owner(wp.tenant_id)
  )
)
with check (
  created_by_user_id = auth.uid()
  and exists (
    select 1
    from public.weekly_plans wp
    join public.cookday_groups cg on cg.id = cookday_group_id
    where wp.id = weekly_plan_id
      and cg.weekly_plan_id = wp.id
      and public.is_tenant_admin_or_owner(wp.tenant_id)
  )
);