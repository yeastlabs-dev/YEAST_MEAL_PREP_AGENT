-- 0016_tenant_cookbook_entries

do $$ begin
  create type public.cookbook_entry_status as enum ('active', 'hidden');
exception when duplicate_object then null;
end $$;

create table if not exists public.tenant_cookbook_entries (
  tenant_id uuid not null references public.tenants(id) on delete cascade,
  recipe_id uuid not null references public.recipes(id) on delete cascade,

  status public.cookbook_entry_status not null default 'active',

  tags_override text[] not null default '{}',
  notes_override text,
  portion_rules_override jsonb not null default '{}'::jsonb,

  created_by_user_id uuid not null references auth.users(id) on delete restrict,

  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),

  primary key (tenant_id, recipe_id)
);

drop trigger if exists set_tenant_cookbook_entries_updated_at on public.tenant_cookbook_entries;
create trigger set_tenant_cookbook_entries_updated_at
before update on public.tenant_cookbook_entries
for each row execute function public.set_updated_at();

create index if not exists tenant_cookbook_entries_tenant_id_idx
  on public.tenant_cookbook_entries (tenant_id);

create index if not exists tenant_cookbook_entries_recipe_id_idx
  on public.tenant_cookbook_entries (recipe_id);

alter table public.tenant_cookbook_entries enable row level security;

-- SELECT: člen tenantu vidí kuchařku svého tenantu
drop policy if exists tenant_cookbook_entries_select_member on public.tenant_cookbook_entries;
create policy tenant_cookbook_entries_select_member
on public.tenant_cookbook_entries for select
to authenticated
using (public.is_tenant_member(tenant_id));

-- INSERT: člen tenantu si může přidat recept do kuchařky (created_by = auth.uid)
drop policy if exists tenant_cookbook_entries_insert_member on public.tenant_cookbook_entries;
create policy tenant_cookbook_entries_insert_member
on public.tenant_cookbook_entries for insert
to authenticated
with check (
  public.is_tenant_member(tenant_id)
  and created_by_user_id = auth.uid()
);

-- UPDATE/DELETE: zatím jen člen tenantu (MVP). Později můžeme omezit na admin/owner.
drop policy if exists tenant_cookbook_entries_update_member on public.tenant_cookbook_entries;
create policy tenant_cookbook_entries_update_member
on public.tenant_cookbook_entries for update
to authenticated
using (public.is_tenant_member(tenant_id))
with check (public.is_tenant_member(tenant_id));

drop policy if exists tenant_cookbook_entries_delete_member on public.tenant_cookbook_entries;
create policy tenant_cookbook_entries_delete_member
on public.tenant_cookbook_entries for delete
to authenticated
using (public.is_tenant_member(tenant_id));