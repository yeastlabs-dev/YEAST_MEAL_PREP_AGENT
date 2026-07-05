-- 0027b_fn_cookday_group_shopping_list
-- Locale-aware shopping list per cookday group.

create or replace function public.get_cookday_group_shopping_list(
  p_weekly_plan_id uuid,
  p_locale text
)
returns table (
  cookday_group_id uuid,
  ingredient_id uuid,
  ingredient_name text,
  unit text,
  total_quantity numeric,
  category_name text
)
language sql
security invoker
stable
as $$
  with base as (
    select
      v.cookday_group_id,
      v.ingredient_id,
      v.unit,
      v.total_quantity
    from public.v_cookday_group_ingredient_totals v
    where v.weekly_plan_id = p_weekly_plan_id
  ),
  names as (
    select
      i.id as ingredient_id,
      coalesce(
        ia.name,
        ia_fallback.name,
        i.base_name_en
      ) as ingredient_name,
      coalesce(
        case when left(p_locale, 2) = 'cs' then ic.name_cs else ic.name_en end,
        ic.name_en,
        ic.code
      ) as category_name
    from public.ingredients i
    left join public.ingredient_aliases ia
      on ia.ingredient_id = i.id
     and ia.locale = p_locale
    left join lateral (
      select ia2.name
      from public.ingredient_aliases ia2
      where ia2.ingredient_id = i.id
      order by (ia2.locale = 'en') desc, ia2.locale asc
      limit 1
    ) as ia_fallback on true
    left join public.ingredient_categories ic
      on ic.id = i.category_id
  )
  select
    b.cookday_group_id,
    b.ingredient_id,
    n.ingredient_name,
    b.unit::text as unit,
    b.total_quantity,
    n.category_name
  from base b
  join names n on n.ingredient_id = b.ingredient_id
  order by
    b.cookday_group_id,
    n.category_name nulls last,
    n.ingredient_name;
$$;

-- RLS note:
-- security invoker => permissions + RLS apply from the caller.
-- Caller must be able to read underlying rows (planned_meal_items, cookday_day_map, etc.)

grant execute on function public.get_cookday_group_shopping_list(uuid, text) to authenticated;