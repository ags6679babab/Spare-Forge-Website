-- Spare Forge secure pricing database
-- Run this entire file in Supabase Dashboard > SQL Editor.
create extension if not exists pgcrypto;

create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  category text not null,
  was_price numeric(12,2),
  offer_price numeric(12,2),
  active boolean not null default true,
  updated_at timestamptz not null default now(),
  constraint valid_prices check (
    (was_price is null or was_price >= 0) and
    (offer_price is null or offer_price >= 0)
  )
);

create table if not exists public.admin_users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

create table if not exists public.bargain_offers (
  id uuid primary key default gen_random_uuid(),
  product_name text not null,
  customer_name text,
  customer_phone text,
  offer_amount numeric(12,2) not null check (offer_amount > 0),
  message text,
  status text not null default 'New' check (status in ('New','Accepted','Declined','Counter-offer')),
  created_at timestamptz not null default now()
);

alter table public.products enable row level security;
alter table public.admin_users enable row level security;
alter table public.bargain_offers enable row level security;

drop policy if exists "Public can view active products" on public.products;
create policy "Public can view active products" on public.products
for select to anon, authenticated using (active = true);

drop policy if exists "Admins can manage products" on public.products;
create policy "Admins can manage products" on public.products
for all to authenticated
using (exists(select 1 from public.admin_users a where a.user_id = auth.uid()))
with check (exists(select 1 from public.admin_users a where a.user_id = auth.uid()));

drop policy if exists "Admins can view admin list" on public.admin_users;
create policy "Admins can view admin list" on public.admin_users
for select to authenticated
using (user_id = auth.uid());

drop policy if exists "Public can submit bargain offers" on public.bargain_offers;
create policy "Public can submit bargain offers" on public.bargain_offers
for insert to anon, authenticated
with check (offer_amount > 0 and status = 'New');

drop policy if exists "Admins can manage bargain offers" on public.bargain_offers;
create policy "Admins can manage bargain offers" on public.bargain_offers
for all to authenticated
using (exists(select 1 from public.admin_users a where a.user_id = auth.uid()))
with check (exists(select 1 from public.admin_users a where a.user_id = auth.uid()));

-- After creating your admin user under Authentication > Users, replace
-- YOUR_AUTH_USER_UUID below with that user's UUID and run this statement:
-- insert into public.admin_users(user_id) values ('YOUR_AUTH_USER_UUID');


-- Spare Forge catalogue content and real photo uploads
alter table public.products add column if not exists group_name text;
alter table public.products add column if not exists description text;
alter table public.products add column if not exists image_url text;
alter table public.products add column if not exists part_number text;
alter table public.products add column if not exists active boolean not null default true;

-- A part name may repeat across different vehicle groups/categories.
alter table public.products drop constraint if exists products_name_key;
drop index if exists public.products_name_unique_idx;

insert into storage.buckets (id,name,public,file_size_limit,allowed_mime_types)
values ('spare-part-photos','spare-part-photos',true,10485760,array['image/jpeg','image/png','image/webp'])
on conflict (id) do update set public=true,file_size_limit=10485760,allowed_mime_types=array['image/jpeg','image/png','image/webp'];

drop policy if exists "Public can view Spare Forge part photos" on storage.objects;
create policy "Public can view Spare Forge part photos" on storage.objects
for select to public using (bucket_id='spare-part-photos');

drop policy if exists "Admins can upload Spare Forge part photos" on storage.objects;
create policy "Admins can upload Spare Forge part photos" on storage.objects
for insert to authenticated with check (
 bucket_id='spare-part-photos' and exists(select 1 from public.admin_users a where a.user_id=auth.uid())
);

drop policy if exists "Admins can update Spare Forge part photos" on storage.objects;
create policy "Admins can update Spare Forge part photos" on storage.objects
for update to authenticated using (
 bucket_id='spare-part-photos' and exists(select 1 from public.admin_users a where a.user_id=auth.uid())
) with check (
 bucket_id='spare-part-photos' and exists(select 1 from public.admin_users a where a.user_id=auth.uid())
);

drop policy if exists "Admins can delete Spare Forge part photos" on storage.objects;
create policy "Admins can delete Spare Forge part photos" on storage.objects
for delete to authenticated using (
 bucket_id='spare-part-photos' and exists(select 1 from public.admin_users a where a.user_id=auth.uid())
);


-- Vehicle compatibility database (make/model/year/engine/gearbox/chassis fitment)
create table if not exists public.vehicle_compatibility (
 id uuid primary key default gen_random_uuid(),
 make text not null,
 model text not null,
 vehicle_type text,
 year_from integer,
 year_to integer,
 engine_code text,
 engine_cc integer,
 fuel_type text,
 transmission text,
 gearbox_code text,
 chassis_code text,
 drivetrain text,
 notes text,
 active boolean not null default true,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now(),
 constraint valid_vehicle_years check (
  (year_from is null or year_from between 1950 and 2035) and
  (year_to is null or year_to between 1950 and 2035) and
  (year_from is null or year_to is null or year_from <= year_to)
 ),
 constraint valid_engine_cc check (engine_cc is null or engine_cc between 1 and 20000)
);
create index if not exists vehicle_compatibility_lookup_idx
 on public.vehicle_compatibility (lower(make), lower(model), year_from, year_to);
create index if not exists vehicle_compatibility_engine_idx
 on public.vehicle_compatibility (lower(engine_code));
alter table public.vehicle_compatibility enable row level security;
drop policy if exists "Public can view active vehicle compatibility" on public.vehicle_compatibility;
create policy "Public can view active vehicle compatibility" on public.vehicle_compatibility
 for select to anon, authenticated using (active = true);
drop policy if exists "Admins can manage vehicle compatibility" on public.vehicle_compatibility;
create policy "Admins can manage vehicle compatibility" on public.vehicle_compatibility
 for all to authenticated
 using (exists(select 1 from public.admin_users a where a.user_id = auth.uid()))
 with check (exists(select 1 from public.admin_users a where a.user_id = auth.uid()));


-- Product detail fields used by the public Shop and Product pages.
alter table public.products add column if not exists condition text;
alter table public.products add column if not exists stock_quantity integer;
alter table public.products add column if not exists warranty text;
alter table public.products drop constraint if exists products_stock_quantity_nonnegative;
alter table public.products add constraint products_stock_quantity_nonnegative check (stock_quantity is null or stock_quantity >= 0);
