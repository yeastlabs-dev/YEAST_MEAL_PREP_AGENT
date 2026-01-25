-- 0022_cookday_groups

create table if not exists public.cookday_groups (
  id uuid primary key default gen_random_uuid(),
  weekly_plan_id uuid not null references public.weekly_plans(id) on delete cascade,

  -- e.g. "Sunday prep", "Wednesday prep"
  label text not null,

  -- actual date when cooking happens (within the plan week)
  cook_date date not null,

  created_by_user_id uuid not null references auth.users(id) on delete restrict,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

drop trigger if exists set_cookday_groups_updated_at on public.cookday_groups;
create trigger set_cookday_groups_updated_at
before update on public.cookday_groups
for each row execute function public.set_updated_at();

create index if not exists cookday_groups_weekly_plan_id_idx
  on public.cookday_groups (weekly_plan_id);

alter table public.cookday_groups enable row level security;

-- READ: tenant member can view cookday groups for plans in their tenant
drop policy if exists cookday_groups_select_member on public.cookday_groups;
create policy cookday_groups_select_member
on public.cookday_groups for select
to authenticated
using (
  exists (
    select 1
    from public.weekly_plans wp
    where wp.id = weekly_plan_id
      and public.is_tenant_member(wp.tenant_id)
  )
);

-- WRITE: admin/owner only
drop policy if exists cookday_groups_write_admin on public.cookday_groups;
create policy cookday_groups_write_admin
on public.cookday_groups for all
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
    where wp.id = weekly_plan_id
      and public.is_tenant_admin_or_owner(wp.tenant_id)
  )
);