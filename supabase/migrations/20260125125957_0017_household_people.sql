-- 0017_household_people

create table if not exists public.household_people (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants(id) on delete cascade,

  -- optional link to an authenticated user (adult/child with login)
  linked_user_id uuid references auth.users(id) on delete set null,

  -- household display name (can differ from profiles.display_name)
  display_name text not null,
  notes text,

  -- daily targets (source of truth for planning)
  kcal_target integer not null check (kcal_target > 0),
  protein_g_target numeric not null check (protein_g_target >= 0),
  carbs_g_target numeric not null check (carbs_g_target >= 0),
  fat_g_target numeric not null check (fat_g_target >= 0),

  created_by_user_id uuid not null references auth.users(id) on delete restrict,

  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- One linked auth user can map to max one household person per tenant
create unique index if not exists household_people_unique_linked_user_per_tenant
  on public.household_people (tenant_id, linked_user_id)
  where linked_user_id is not null;

-- updated_at trigger
drop trigger if exists set_household_people_updated_at on public.household_people;
create trigger set_household_people_updated_at
before update on public.household_people
for each row execute function public.set_updated_at();

alter table public.household_people enable row level security;

-- READ: any tenant member can view household people for that tenant
drop policy if exists household_people_select_member on public.household_people;
create policy household_people_select_member
on public.household_people for select
to authenticated
using (public.is_tenant_member(tenant_id));

-- WRITE: only tenant admin/owner can manage household people
drop policy if exists household_people_insert_admin on public.household_people;
create policy household_people_insert_admin
on public.household_people for insert
to authenticated
with check (
  public.is_tenant_admin_or_owner(tenant_id)
  and created_by_user_id = auth.uid()
);

drop policy if exists household_people_update_admin on public.household_people;
create policy household_people_update_admin
on public.household_people for update
to authenticated
using (public.is_tenant_admin_or_owner(tenant_id))
with check (public.is_tenant_admin_or_owner(tenant_id));

drop policy if exists household_people_delete_admin on public.household_people;
create policy household_people_delete_admin
on public.household_people for delete
to authenticated
using (public.is_tenant_admin_or_owner(tenant_id));