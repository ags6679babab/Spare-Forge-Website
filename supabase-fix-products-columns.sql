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

-- Product names are intentionally NOT unique: the same label can occur in different groups.
-- The admin portal inserts new rows and edits existing rows by their UUID.
alter table public.products drop constraint if exists products_name_key;
drop index if exists public.products_name_unique_idx;

-- Refresh the API schema cache so the website can see the new columns.
notify pgrst, 'reload schema';
