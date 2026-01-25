-- 0009_unit_labels

create table if not exists public.unit_labels (
  unit public.unit_code primary key,
  label_en text not null,
  label_cs text not null
);

-- seed (idempotent)
insert into public.unit_labels (unit, label_en, label_cs)
values
  ('g',  'g',  'g'),
  ('ml', 'ml', 'ml'),
  ('pcs','pcs','ks')
on conflict (unit) do update
set
  label_en = excluded.label_en,
  label_cs = excluded.label_cs;

-- RLS: read-only pro přihlášené (globální katalog)
alter table public.unit_labels enable row level security;

drop policy if exists unit_labels_select_authenticated on public.unit_labels;
create policy unit_labels_select_authenticated
on public.unit_labels for select
to authenticated
using (true);