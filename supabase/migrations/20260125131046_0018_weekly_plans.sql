-- 0018_weekly_plans

do $$ begin
  create type public.weekly_plan_status as enum ('draft', 'locked', 'archived');
exception when duplicate_object then null;
end $$;

create table if not exists public.weekly_plans (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants(id) on delete cascade,

  -- Monday of the week (source of truth)
  week_start_date date not null,

  -- UI label (ISO week-year can differ near year boundaries)
  iso_week_year integer not null,
  iso_week integer not null check (iso_week between 1 and 53),

  status public.weekly_plan_status not null default 'draft',

  created_by_user_id uuid not null references auth.users(id) on delete restrict,

  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),

  unique (tenant_id, week_start_date)
);

drop trigger if exists set_weekly_plans_updated_at on public.weekly_plans;
create trigger set_weekly_plans_updated_at
before update on public.weekly_plans
for each row execute function public.set_updated_at();

create index if not exists weekly_plans_tenant_id_idx
  on public.weekly_plans (tenant_id);

create index if not exists weekly_plans_week_start_date_idx
  on public.weekly_plans (week_start_date);

alter table public.weekly_plans enable row level security;

-- READ: member can view
drop policy if exists weekly_plans_select_member on public.weekly_plans;
create policy weekly_plans_select_member
on public.weekly_plans for select
to authenticated
using (public.is_tenant_member(tenant_id));

-- WRITE: admin/owner only
drop policy if exists weekly_plans_insert_admin on public.weekly_plans;
create policy weekly_plans_insert_admin
on public.weekly_plans for insert
to authenticated
with check (
  public.is_tenant_admin_or_owner(tenant_id)
  and created_by_user_id = auth.uid()
);

drop policy if exists weekly_plans_update_admin on public.weekly_plans;
create policy weekly_plans_update_admin
on public.weekly_plans for update
to authenticated
using (public.is_tenant_admin_or_owner(tenant_id))
with check (public.is_tenant_admin_or_owner(tenant_id));

drop policy if exists weekly_plans_delete_admin on public.weekly_plans;
create policy weekly_plans_delete_admin
on public.weekly_plans for delete
to authenticated
using (public.is_tenant_admin_or_owner(tenant_id));