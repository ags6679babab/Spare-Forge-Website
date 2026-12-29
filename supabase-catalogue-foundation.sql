-- Spare Forge catalogue foundation v1
-- Run in Supabase SQL Editor after review. No stock, prices, part numbers or fitments are fabricated.
create extension if not exists pgcrypto;
create table if not exists public.catalog_sources (
 id uuid primary key default gen_random_uuid(), source_name text not null,
 source_type text not null check(source_type in ('manufacturer','supplier','licensed_catalogue','government','manual_research','customer_submission')),
 source_url text, licence_notes text, created_at timestamptz not null default now()
);
create table if not exists public.catalog_import_batches (
 id uuid primary key default gen_random_uuid(), source_id uuid references public.catalog_sources(id),
 file_name text, imported_by uuid references auth.users(id),
 status text not null default 'staged' check(status in ('staged','validating','needs_review','approved','rejected','published')),
 rows_received integer not null default 0, rows_accepted integer not null default 0, rows_rejected integer not null default 0,
 notes text, created_at timestamptz not null default now(), reviewed_at timestamptz
);
create table if not exists public.catalog_vehicles (
 id uuid primary key default gen_random_uuid(),
 vehicle_type text not null check(vehicle_type in ('car','motorcycle','truck','bus','tractor','van','ev','other')),
 make text not null, model text not null, generation text, model_code text, chassis_code text,
 production_year_from smallint, production_year_to smallint, market text not null default 'Global',
 source_id uuid references public.catalog_sources(id),
 verification_status text not null default 'unverified' check(verification_status in ('unverified','partially_verified','verified')),
 is_published boolean not null default false, created_at timestamptz not null default now(),
 check(production_year_from is null or production_year_from between 1900 and 2100),
 check(production_year_to is null or production_year_to between 1900 and 2100),
 check(production_year_from is null or production_year_to is null or production_year_to >= production_year_from)
);
create index if not exists catalog_vehicles_lookup_idx on public.catalog_vehicles(vehicle_type,make,model);
create index if not exists catalog_vehicles_chassis_idx on public.catalog_vehicles(chassis_code);
create table if not exists public.catalog_engines (
 id uuid primary key default gen_random_uuid(), make text not null, engine_code text not null,
 displacement_cc integer, fuel text, cylinder_layout text, aspiration text, power_kw numeric(8,2), torque_nm numeric(8,2),
 source_id uuid references public.catalog_sources(id),
 verification_status text not null default 'unverified' check(verification_status in ('unverified','partially_verified','verified')),
 notes text, unique(make,engine_code), check(displacement_cc is null or displacement_cc > 0)
);
create table if not exists public.catalog_vehicle_engines (
 id uuid primary key default gen_random_uuid(),
 vehicle_id uuid not null references public.catalog_vehicles(id) on delete cascade,
 engine_id uuid not null references public.catalog_engines(id) on delete cascade,
 production_year_from smallint, production_year_to smallint, transmission text, transmission_code text, drive_type text,
 fitment_source_id uuid references public.catalog_sources(id),
 verification_status text not null default 'unverified' check(verification_status in ('unverified','partially_verified','verified')),
 check(production_year_from is null or production_year_to is null or production_year_to >= production_year_from)
);
create table if not exists public.catalog_categories (
 id uuid primary key default gen_random_uuid(), parent_id uuid references public.catalog_categories(id),
 name text not null, slug text not null unique, vehicle_type text, sort_order integer not null default 0, is_active boolean not null default true
);
create table if not exists public.catalog_parts (
 id uuid primary key default gen_random_uuid(), sku text unique, title text not null, brand text,
 category_id uuid references public.catalog_categories(id), description text,
 condition text check(condition is null or condition in ('new','used','refurbished','reconditioned','aftermarket')),
 origin text, oem_reference text, aftermarket_reference text, part_number text,
 technical_specifications jsonb not null default '{}'::jsonb, image_urls jsonb not null default '[]'::jsonb,
 source_id uuid references public.catalog_sources(id), import_batch_id uuid references public.catalog_import_batches(id),
 verification_status text not null default 'unverified' check(verification_status in ('unverified','partially_verified','verified')),
 publication_status text not null default 'draft' check(publication_status in ('draft','review','published','archived')),
 created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create index if not exists catalog_parts_search_idx on public.catalog_parts using gin(to_tsvector('simple',coalesce(title,'')||' '||coalesce(part_number,'')||' '||coalesce(oem_reference,'')||' '||coalesce(brand,'')));
create table if not exists public.catalog_part_fitments (
 id uuid primary key default gen_random_uuid(), part_id uuid not null references public.catalog_parts(id) on delete cascade,
 vehicle_id uuid not null references public.catalog_vehicles(id) on delete cascade, engine_id uuid references public.catalog_engines(id),
 production_year_from smallint, production_year_to smallint, transmission_code text, position text,
 side text check(side is null or side in ('left','right','front','rear','centre','both','not_applicable')),
 fitment_notes text, source_id uuid references public.catalog_sources(id),
 verification_status text not null default 'unverified' check(verification_status in ('unverified','partially_verified','verified')),
 check(production_year_from is null or production_year_to is null or production_year_to >= production_year_from)
);
create index if not exists catalog_fitment_vehicle_idx on public.catalog_part_fitments(vehicle_id,engine_id);
create index if not exists catalog_fitment_part_idx on public.catalog_part_fitments(part_id);
create table if not exists public.catalog_inventory (
 id uuid primary key default gen_random_uuid(), part_id uuid not null references public.catalog_parts(id) on delete cascade,
 location text, condition text, quantity integer not null default 0 check(quantity>=0),
 price_kes numeric(12,2) check(price_kes is null or price_kes>=0),
 availability text not null default 'enquiry' check(availability in ('in_stock','limited','on_order','enquiry','out_of_stock')),
 warranty text, updated_at timestamptz not null default now()
);
create index if not exists catalog_inventory_part_idx on public.catalog_inventory(part_id);
alter table public.catalog_sources enable row level security;
alter table public.catalog_import_batches enable row level security;
alter table public.catalog_vehicles enable row level security;
alter table public.catalog_engines enable row level security;
alter table public.catalog_vehicle_engines enable row level security;
alter table public.catalog_categories enable row level security;
alter table public.catalog_parts enable row level security;
alter table public.catalog_part_fitments enable row level security;
alter table public.catalog_inventory enable row level security;
drop policy if exists public_read_published on public.catalog_vehicles;
create policy public_read_published on public.catalog_vehicles for select to anon,authenticated using(is_published=true);
drop policy if exists public_read_published on public.catalog_engines;
create policy public_read_published on public.catalog_engines for select to anon,authenticated using(verification_status='verified');
drop policy if exists public_read_published on public.catalog_vehicle_engines;
create policy public_read_published on public.catalog_vehicle_engines for select to anon,authenticated using(verification_status='verified');
drop policy if exists public_read_published on public.catalog_categories;
create policy public_read_published on public.catalog_categories for select to anon,authenticated using(is_active=true);
drop policy if exists public_read_published on public.catalog_parts;
create policy public_read_published on public.catalog_parts for select to anon,authenticated using(publication_status='published');
drop policy if exists public_read_published on public.catalog_part_fitments;
create policy public_read_published on public.catalog_part_fitments for select to anon,authenticated using(verification_status='verified' and exists(select 1 from public.catalog_parts p where p.id=part_id and p.publication_status='published'));
drop policy if exists public_read_published on public.catalog_inventory;
create policy public_read_published on public.catalog_inventory for select to anon,authenticated using(exists(select 1 from public.catalog_parts p where p.id=part_id and p.publication_status='published'));
do $$
declare t text;
begin
 foreach t in array array['catalog_sources','catalog_import_batches','catalog_vehicles','catalog_engines','catalog_vehicle_engines','catalog_categories','catalog_parts','catalog_part_fitments','catalog_inventory'] loop
  execute format('drop policy if exists admin_manage_all on public.%I',t);
  execute format('create policy admin_manage_all on public.%I for all to authenticated using(exists(select 1 from public.admin_users a where a.user_id=auth.uid())) with check(exists(select 1 from public.admin_users a where a.user_id=auth.uid()))',t);
 end loop;
end $$;
grant select on public.catalog_vehicles,public.catalog_engines,public.catalog_vehicle_engines,public.catalog_categories,public.catalog_parts,public.catalog_part_fitments,public.catalog_inventory to anon,authenticated;
grant all on public.catalog_sources,public.catalog_import_batches,public.catalog_vehicles,public.catalog_engines,public.catalog_vehicle_engines,public.catalog_categories,public.catalog_parts,public.catalog_part_fitments,public.catalog_inventory to authenticated;
notify pgrst,'reload schema';
