-- 0005_rpc_create_tenant

create or replace function public.create_tenant(_name text)
returns uuid
language plpgsql
security definer
as $$
declare
  new_tenant_id uuid;
begin
  if auth.uid() is null then
    raise exception 'Not authenticated';
  end if;

  insert into public.tenants (name)
  values (_name)
  returning id into new_tenant_id;

  insert into public.tenant_memberships (tenant_id, user_id, role)
  values (new_tenant_id, auth.uid(), 'owner');

  return new_tenant_id;
end;
$$;

-- omez, kdo může funkci volat
revoke all on function public.create_tenant(text) from public;
grant execute on function public.create_tenant(text) to authenticated;