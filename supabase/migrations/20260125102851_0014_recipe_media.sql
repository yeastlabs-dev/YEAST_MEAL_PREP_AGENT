-- 0014_recipe_media

create table if not exists public.recipe_media (
  id uuid primary key default gen_random_uuid(),
  recipe_id uuid not null references public.recipes(id) on delete cascade,

  bucket_id text not null default 'recipe-images',
  object_path text not null, -- e.g. recipes/<recipe_id>/<uuid>.jpg

  is_primary boolean not null default false,
  alt_text text,

  created_by_user_id uuid not null references auth.users(id) on delete restrict,

  created_at timestamptz not null default now()
);

-- zajistí max 1 primary per recipe
create unique index if not exists recipe_media_one_primary_per_recipe
  on public.recipe_media (recipe_id)
  where is_primary;

alter table public.recipe_media enable row level security;

-- READ: authenticated jen pro published recepty
drop policy if exists recipe_media_select_published on public.recipe_media;
create policy recipe_media_select_published
on public.recipe_media for select
to authenticated
using (
  exists (
    select 1
    from public.recipes r
    where r.id = recipe_id
      and r.status = 'published'
  )
);

-- WRITE: contributor + creator/curator receptu
drop policy if exists recipe_media_write_contributor on public.recipe_media;
create policy recipe_media_write_contributor
on public.recipe_media for all
to authenticated
using (
  public.is_recipe_contributor(auth.uid())
  and exists (
    select 1
    from public.recipes r
    where r.id = recipe_id
      and (r.created_by_user_id = auth.uid() or r.curator_user_id = auth.uid())
  )
)
with check (
  public.is_recipe_contributor(auth.uid())
  and created_by_user_id = auth.uid()
  and exists (
    select 1
    from public.recipes r
    where r.id = recipe_id
      and (r.created_by_user_id = auth.uid() or r.curator_user_id = auth.uid())
  )
);