-- Spare Forge customer payment access tokens.
-- Run once in Supabase SQL Editor before deploying the updated create-order function.
create table if not exists public.order_payment_access (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null unique references public.orders(id) on delete cascade,
  token_hash text not null unique,
  expires_at timestamptz not null,
  created_at timestamptz not null default now()
);
alter table public.order_payment_access enable row level security;
revoke all on public.order_payment_access from anon, authenticated;
grant all on public.order_payment_access to service_role;
create index if not exists order_payment_access_expiry_idx
  on public.order_payment_access(expires_at);
