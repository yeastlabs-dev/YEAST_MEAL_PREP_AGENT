-- 0007_tenant_user_directory_view

create or replace view public.tenant_user_directory as
select
  tm.tenant_id,
  tm.user_id,
  tm.role,
  coalesce(p.display_name, concat_ws(' ', p.first_name, p.last_name)) as display_name
from public.tenant_memberships tm
left join public.profiles p on p.user_id = tm.user_id;

-- RLS on view
alter view public.tenant_user_directory set (security_invoker = true);