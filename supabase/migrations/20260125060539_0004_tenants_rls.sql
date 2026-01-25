-- 0004_tenants_rls

alter table public.tenants enable row level security;

drop policy if exists tenants_select_member on public.tenants;
create policy tenants_select_member
on public.tenants for select
to authenticated
using (public.is_tenant_member(id));

-- INSERT/UPDATE/DELETE zatím přes RPC (nepovolujeme přímo)