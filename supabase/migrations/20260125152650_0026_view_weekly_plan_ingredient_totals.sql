-- 0026_view_weekly_plan_ingredient_totals
-- Aggregates ingredient totals for a weekly plan across all planned meal items.
-- Assumptions:
-- - recipe_ingredients.amount is for the recipe's default_servings
-- - planned_meal_items.multiplier scales the recipe amounts
-- Future: incorporate person/day multipliers + slot included flags if needed.

create or replace view public.v_weekly_plan_ingredient_totals as
select
  pmi.weekly_plan_id,
  ri.ingredient_id,
  ri.unit,
  sum(ri.quantity * pmi.multiplier) as total_quantity
from public.planned_meal_items pmi
join public.recipe_ingredients ri
  on ri.recipe_id = pmi.recipe_id
group by
  pmi.weekly_plan_id,
  ri.ingredient_id,
  ri.unit;