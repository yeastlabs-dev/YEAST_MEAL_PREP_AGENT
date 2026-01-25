-- 0003_tenant_memberships

-- Tenant role (per-tenant)
do $$ begin
  create type public.tenant_role as enum ('owner', 'admin', 'member', 'guest');
exception
  when duplicate_object then null;
end $$;

create table if not exists public.tenant_memberships (
  tenant_id uuid not null references public.tenants(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role public.tenant_role not null default 'member',
  created_at timestamptz not null default now(),
  primary key (tenant_id, user_id)
);

-- Helper function used by policies
create or replace function public.is_tenant_member(_tenant_id uuid)
returns boolean
language sql
stable
as $$
  select exists (
    select 1
    from public.tenant_memberships tm
    where tm.tenant_id = _tenant_id
      and tm.user_id = auth.uid()
  );
$$;

alter table public.tenant_memberships enable row level security;

-- SELECT: člen vidí členství v tenantu, kde je člen
drop policy if exists memberships_select_member on public.tenant_memberships;
create policy memberships_select_member
on public.tenant_memberships for select
to authenticated
using (public.is_tenant_member(tenant_id));

-- INSERT: v MVP povolíme insert jen sobě, ale jen do tenantu, kde už jsem člen
-- (reálně onboarding vyřešíme RPC, aby šel vytvořit první owner bezpečně)
drop policy if exists memberships_insert_member on public.tenant_memberships;
create policy memberships_insert_member
on public.tenant_memberships for insert
to authenticated
with check (
  user_id = auth.uid()
  and public.is_tenant_member(tenant_id)
);

-- UPDATE/DELETE: zatím zakázáno (budeme řídit přes RPC + role checks)