-- Spare Forge vehicle fitment fields (additive migration)
-- Safe to run against the existing public.products table.
-- Adds no chassis-code field and does not delete or rewrite existing product rows.
ALTER TABLE public.products
  ADD COLUMN IF NOT EXISTS car_make text,
  ADD COLUMN IF NOT EXISTS car_model text,
  ADD COLUMN IF NOT EXISTS vehicle_type text,
  ADD COLUMN IF NOT EXISTS production_year text,
  ADD COLUMN IF NOT EXISTS engine_code text;
