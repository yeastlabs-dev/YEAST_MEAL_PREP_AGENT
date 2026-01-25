alter table public.planned_meal_items
  add constraint planned_meal_items_unique_position_per_slot
  unique (weekly_plan_id, person_id, day_date, slot, position);