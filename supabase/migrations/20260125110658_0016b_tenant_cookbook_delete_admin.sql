-- 0016b_tenant_cookbook_delete_admin

-- Helper: admin/owner check (role-based)
create or replace function public.is_tenant_admin_or_owner(_tenant_id uuid)
returns boolean
language sql
stable
as $$
  select exists (
    select 1
    from public.tenant_memberships tm
    where tm.tenant_id = _tenant_id
      and tm.user_id = auth.uid()
      and tm.role in ('owner', 'admin')
  );
$$;

-- Replace DELETE policy
drop policy if exists tenant_cookbook_entries_delete_member on public.tenant_cookbook_entries;

create policy tenant_cookbook_entries_delete_admin
on public.tenant_cookbook_entries for delete
to authenticated
using (public.is_tenant_admin_or_owner(tenant_id));