

-- 0027_view_cookday_group_ingredient_totals
-- Splits ingredient totals into cookday groups using cookday_day_map.
-- Uses recipe_ingredients(quantity, unit) as the source.

create or replace view public.v_cookday_group_ingredient_totals as
select
  pmi.weekly_plan_id,
  cdm.cookday_group_id,
  ri.ingredient_id,
  ri.unit,
  sum(ri.quantity * pmi.multiplier) as total_quantity
from public.planned_meal_items pmi
join public.recipe_ingredients ri
  on ri.recipe_id = pmi.recipe_id
join public.cookday_day_map cdm
  on cdm.weekly_plan_id = pmi.weekly_plan_id
 and cdm.day_date = pmi.day_date
group by
  pmi.weekly_plan_id,
  cdm.cookday_group_id,
  ri.ingredient_id,
  ri.unit;