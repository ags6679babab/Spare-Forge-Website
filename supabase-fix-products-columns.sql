-- Spare Forge: repair an existing products table without deleting catalogue data.
-- Run this entire script in Supabase Dashboard > SQL Editor.

alter table public.products add column if not exists name text;
alter table public.products add column if not exists category text;
alter table public.products add column if not exists group_name text;
alter table public.products add column if not exists part_number text;
alter table public.products add column if not exists description text;
alter table public.products add column if not exists image_url text;
alter table public.products add column if not exists was_price numeric(12,2);
alter table public.products add column if not exists offer_price numeric(12,2);
alter table public.products add column if not exists active boolean not null default true;
alter table public.products add column if not exists updated_at timestamptz not null default now();

-- Ensure the admin's name-based upsert has a matching unique constraint.
create unique index if not exists products_name_unique_idx
  on public.products (name)
  where name is not null;

-- Refresh the API schema cache so the website can see the new columns.
notify pgrst, 'reload schema';
