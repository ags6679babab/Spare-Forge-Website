-- Mechanica Portal: persistent mechanic profiles, admin approval, photo storage and customer booking requests.
create extension if not exists pgcrypto;
create table if not exists public.mechanics (
 id uuid primary key default gen_random_uuid(),
 full_name text not null,
 phone text not null,
 specialty text not null,
 service_mode text not null check(service_mode in ('Garage service','Mobile mechanic','Garage and mobile')),
 location text not null,
 experience_years integer check(experience_years is null or experience_years between 0 and 70),
 vehicle_makes text,
 credentials text,
 bio text,
 photo_url text,
 approval_status text not null default 'Pending' check(approval_status in ('Pending','Approved','Rejected','Suspended')),
 verified boolean not null default false,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
create index if not exists mechanics_public_search_idx on public.mechanics(approval_status,location,specialty);
create table if not exists public.mechanic_bookings (
 id uuid primary key default gen_random_uuid(),
 mechanic_id uuid references public.mechanics(id) on delete set null,
 customer_name text not null,
 customer_phone text not null,
 vehicle text not null,
 service text not null,
 service_mode text not null check(service_mode in ('Garage service','Mobile mechanic')),
 service_location text not null,
 problem text not null,
 preferred_date date,
 status text not null default 'New' check(status in ('New','Contacted','Scheduled','In progress','Completed','Cancelled')),
 created_at timestamptz not null default now()
);
-- Data API table privileges (RLS policies still control which rows are visible).
grant usage on schema public to anon, authenticated;
grant select, insert on table public.mechanics to anon, authenticated;
grant select, insert, update, delete on table public.mechanics to authenticated;
grant insert on table public.mechanic_bookings to anon;
grant select, insert, update, delete on table public.mechanic_bookings to authenticated;
grant select on table public.admin_users to authenticated;

alter table public.mechanics enable row level security;
alter table public.mechanic_bookings enable row level security;
drop policy if exists "Public can view approved mechanics" on public.mechanics;
create policy "Public can view approved mechanics" on public.mechanics for select to anon,authenticated using(approval_status='Approved' and verified=true);
drop policy if exists "Public can register mechanic" on public.mechanics;
create policy "Public can register mechanic" on public.mechanics for insert to anon,authenticated with check(approval_status='Pending' and verified=false and length(trim(full_name)) between 2 and 100 and length(trim(phone)) between 7 and 30 and length(trim(specialty)) between 2 and 160);
drop policy if exists "Admins manage mechanics" on public.mechanics;
create policy "Admins manage mechanics" on public.mechanics for all to authenticated using(exists(select 1 from public.admin_users a where a.user_id=auth.uid())) with check(exists(select 1 from public.admin_users a where a.user_id=auth.uid()));
drop policy if exists "Public can submit mechanic bookings" on public.mechanic_bookings;
create policy "Public can submit mechanic bookings" on public.mechanic_bookings for insert to anon,authenticated with check(length(trim(customer_name)) between 2 and 100 and length(trim(customer_phone)) between 7 and 30 and status='New');
drop policy if exists "Admins manage mechanic bookings" on public.mechanic_bookings;
create policy "Admins manage mechanic bookings" on public.mechanic_bookings for all to authenticated using(exists(select 1 from public.admin_users a where a.user_id=auth.uid())) with check(exists(select 1 from public.admin_users a where a.user_id=auth.uid()));
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values('mechanic-profile-photos','mechanic-profile-photos',true,5242880,array['image/jpeg','image/png','image/webp'])
on conflict(id) do update set public=true,file_size_limit=5242880,allowed_mime_types=array['image/jpeg','image/png','image/webp'];
drop policy if exists "Public read mechanic profile photos" on storage.objects;
create policy "Public read mechanic profile photos" on storage.objects for select to public using(bucket_id='mechanic-profile-photos');
drop policy if exists "Admins upload mechanic profile photos" on storage.objects;
create policy "Admins upload mechanic profile photos" on storage.objects for insert to authenticated with check(bucket_id='mechanic-profile-photos' and exists(select 1 from public.admin_users a where a.user_id=auth.uid()));
drop policy if exists "Admins update mechanic profile photos" on storage.objects;
create policy "Admins update mechanic profile photos" on storage.objects for update to authenticated using(bucket_id='mechanic-profile-photos' and exists(select 1 from public.admin_users a where a.user_id=auth.uid())) with check(bucket_id='mechanic-profile-photos' and exists(select 1 from public.admin_users a where a.user_id=auth.uid()));
drop policy if exists "Admins delete mechanic profile photos" on storage.objects;
create policy "Admins delete mechanic profile photos" on storage.objects for delete to authenticated using(bucket_id='mechanic-profile-photos' and exists(select 1 from public.admin_users a where a.user_id=auth.uid()));

notify pgrst, 'reload schema';
