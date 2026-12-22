-- Spare Forge Automotive Hub: additive Supabase schema
-- Apply in Supabase SQL Editor after reviewing the existing project.
-- Does not alter or drop the existing products, admin_users or ledger_entries tables.
create extension if not exists pgcrypto;

create table if not exists public.hub_vehicle_makes (
 id uuid primary key default gen_random_uuid(),
 name text not null unique,
 country_of_origin text,
 created_at timestamptz not null default now()
);
create table if not exists public.hub_vehicle_models (
 id uuid primary key default gen_random_uuid(),
 make_id uuid not null references public.hub_vehicle_makes(id) on delete restrict,
 name text not null,
 vehicle_type text,
 created_at timestamptz not null default now(),
 unique(make_id,name)
);
create table if not exists public.hub_vehicle_generations (
 id uuid primary key default gen_random_uuid(),
 model_id uuid not null references public.hub_vehicle_models(id) on delete cascade,
 generation_name text,
 production_start smallint,
 production_end smallint,
 market text,
 created_at timestamptz not null default now(),
 check(production_start is null or production_start between 1886 and 2100),
 check(production_end is null or production_end between 1886 and 2100),
 check(production_end is null or production_start is null or production_end >= production_start)
);
create table if not exists public.hub_engines (
 id uuid primary key default gen_random_uuid(),
 make_id uuid references public.hub_vehicle_makes(id) on delete restrict,
 engine_code text not null,
 engine_family text,
 displacement_cc integer,
 fuel_type text,
 configuration text,
 aspiration text,
 production_start smallint,
 production_end smallint,
 technical_notes text,
 verification_status text not null default 'unverified' check(verification_status in ('unverified','source_checked','verified')),
 source_name text,
 source_url text,
 verified_at timestamptz,
 created_at timestamptz not null default now(),
 unique(make_id,engine_code),
 check(displacement_cc is null or displacement_cc between 1 and 20000)
);
create table if not exists public.hub_transmissions (
 id uuid primary key default gen_random_uuid(),
 make_id uuid references public.hub_vehicle_makes(id) on delete restrict,
 transmission_code text not null,
 transmission_type text,
 gears smallint,
 technical_notes text,
 verification_status text not null default 'unverified' check(verification_status in ('unverified','source_checked','verified')),
 source_url text,
 verified_at timestamptz,
 unique(make_id,transmission_code)
);
create table if not exists public.hub_vehicle_applications (
 id uuid primary key default gen_random_uuid(),
 generation_id uuid not null references public.hub_vehicle_generations(id) on delete cascade,
 engine_id uuid references public.hub_engines(id) on delete restrict,
 transmission_id uuid references public.hub_transmissions(id) on delete restrict,
 trim_level text,
 market text,
 notes text,
 verification_status text not null default 'unverified' check(verification_status in ('unverified','source_checked','verified')),
 source_url text,
 verified_at timestamptz,
 created_at timestamptz not null default now()
);
create table if not exists public.hub_parts (
 id uuid primary key default gen_random_uuid(),
 part_name text not null,
 category text not null,
 subcategory text,
 description text,
 brand text,
 condition text,
 created_at timestamptz not null default now()
);
create table if not exists public.hub_part_references (
 id uuid primary key default gen_random_uuid(),
 part_id uuid not null references public.hub_parts(id) on delete cascade,
 reference_number text not null,
 reference_type text not null check(reference_type in ('OEM','aftermarket','manufacturer','other')),
 reference_brand text,
 unique(reference_number,reference_type,reference_brand)
);
create table if not exists public.hub_part_applications (
 id uuid primary key default gen_random_uuid(),
 part_id uuid not null references public.hub_parts(id) on delete cascade,
 generation_id uuid references public.hub_vehicle_generations(id) on delete cascade,
 engine_id uuid references public.hub_engines(id) on delete set null,
 position text,
 notes text,
 verification_status text not null default 'unverified' check(verification_status in ('unverified','source_checked','verified')),
 source_url text,
 verified_at timestamptz,
 created_at timestamptz not null default now()
);
create table if not exists public.hub_suppliers (
 id uuid primary key default gen_random_uuid(),
 owner_user_id uuid references auth.users(id) on delete set null,
 business_name text not null,
 country_code char(2),
 city text,
 website text,
 contact_email text,
 description text,
 verification_status text not null default 'pending' check(verification_status in ('pending','verified','rejected')),
 created_at timestamptz not null default now()
);
create table if not exists public.hub_memberships (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 plan_code text not null check(plan_code in ('free','mechanic','professional','dealer','enterprise')),
 status text not null default 'pending' check(status in ('pending','active','past_due','cancelled','expired')),
 currency char(3) not null default 'KES',
 amount_minor bigint not null default 0 check(amount_minor >= 0),
 billing_interval text not null default 'month' check(billing_interval in ('month','year')),
 provider text,
 provider_customer_id text,
 provider_subscription_id text,
 current_period_start timestamptz,
 current_period_end timestamptz,
 created_at timestamptz not null default now()
);
create index if not exists hub_models_make_idx on public.hub_vehicle_models(make_id);
create index if not exists hub_engines_code_idx on public.hub_engines(engine_code);
create index if not exists hub_apps_generation_idx on public.hub_vehicle_applications(generation_id);
create index if not exists hub_parts_category_idx on public.hub_parts(category);
create index if not exists hub_memberships_user_idx on public.hub_memberships(user_id,status);

-- Public users can read only verified technical records. Unverified records remain admin-only.
alter table public.hub_vehicle_makes enable row level security;
alter table public.hub_vehicle_models enable row level security;
alter table public.hub_vehicle_generations enable row level security;
alter table public.hub_engines enable row level security;
alter table public.hub_transmissions enable row level security;
alter table public.hub_vehicle_applications enable row level security;
alter table public.hub_parts enable row level security;
alter table public.hub_part_references enable row level security;
alter table public.hub_part_applications enable row level security;
alter table public.hub_suppliers enable row level security;
alter table public.hub_memberships enable row level security;

drop policy if exists "public read makes" on public.hub_vehicle_makes;
create policy "public read makes" on public.hub_vehicle_makes for select to anon,authenticated using (true);
drop policy if exists "public read models" on public.hub_vehicle_models;
create policy "public read models" on public.hub_vehicle_models for select to anon,authenticated using (true);
drop policy if exists "public read generations" on public.hub_vehicle_generations;
create policy "public read generations" on public.hub_vehicle_generations for select to anon,authenticated using (true);
drop policy if exists "public read verified engines" on public.hub_engines;
create policy "public read verified engines" on public.hub_engines for select to anon,authenticated using (verification_status='verified');
drop policy if exists "public read verified transmissions" on public.hub_transmissions;
create policy "public read verified transmissions" on public.hub_transmissions for select to anon,authenticated using (verification_status='verified');
drop policy if exists "public read verified applications" on public.hub_vehicle_applications;
create policy "public read verified applications" on public.hub_vehicle_applications for select to anon,authenticated using (verification_status='verified');
drop policy if exists "public read parts" on public.hub_parts;
create policy "public read parts" on public.hub_parts for select to anon,authenticated using (true);
drop policy if exists "public read part references" on public.hub_part_references;
create policy "public read part references" on public.hub_part_references for select to anon,authenticated using (true);
drop policy if exists "public read verified part applications" on public.hub_part_applications;
create policy "public read verified part applications" on public.hub_part_applications for select to anon,authenticated using (verification_status='verified');
drop policy if exists "public read verified suppliers" on public.hub_suppliers;
create policy "public read verified suppliers" on public.hub_suppliers for select to anon,authenticated using (verification_status='verified');
drop policy if exists "members read own membership" on public.hub_memberships;
create policy "members read own membership" on public.hub_memberships for select to authenticated using (auth.uid()=user_id);

-- Seed manufacturer names only. No vehicle fitments or technical compatibility are fabricated.
insert into public.hub_vehicle_makes(name,country_of_origin) values
('Toyota','Japan'),('Nissan','Japan'),('Honda','Japan'),('Mitsubishi','Japan'),('Mazda','Japan'),('Suzuki','Japan'),('Subaru','Japan'),('Isuzu','Japan'),('Lexus','Japan'),('Infiniti','Japan'),('Acura','Japan'),('Daihatsu','Japan'),
('BMW','Germany'),('Mercedes-Benz','Germany'),('Volkswagen','Germany'),('Audi','Germany'),('Porsche','Germany'),('Opel','Germany'),('Smart','Germany'),
('Ford','United States'),('Chevrolet','United States'),('GMC','United States'),('Jeep','United States'),('Cadillac','United States'),('Dodge','United States'),('Chrysler','United States'),('Tesla','United States'),
('Hyundai','South Korea'),('Kia','South Korea'),('Genesis','South Korea'),('SsangYong','South Korea'),
('Volvo','Sweden'),('Polestar','Sweden'),('Peugeot','France'),('Renault','France'),('Citroën','France'),('DS Automobiles','France'),('Fiat','Italy'),('Alfa Romeo','Italy'),('Ferrari','Italy'),('Lamborghini','Italy'),('Maserati','Italy'),
('Škoda','Czech Republic'),('SEAT','Spain'),('Cupra','Spain'),('Land Rover','United Kingdom'),('Jaguar','United Kingdom'),('Mini','United Kingdom'),('Bentley','United Kingdom'),('Rolls-Royce','United Kingdom'),
('BYD','China'),('Geely','China'),('Chery','China'),('Great Wall','China'),('Haval','China'),('MG','China'),('SAIC','China'),('JAC','China'),('Tata','India'),('Mahindra','India')
on conflict(name) do nothing;
