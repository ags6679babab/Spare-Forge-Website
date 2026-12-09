-- Spare Forge international commerce and KES settlement foundation
-- Run once in Supabase SQL Editor after the existing supabase-setup.sql.
create extension if not exists pgcrypto;

alter table public.products add column if not exists cost_price numeric(12,2);
alter table public.products drop constraint if exists products_cost_price_nonnegative;
alter table public.products add constraint products_cost_price_nonnegative check (cost_price is null or cost_price >= 0);

create table if not exists public.orders (
 id uuid primary key default gen_random_uuid(),
 order_number text not null unique,
 customer_name text not null,
 customer_email text not null,
 customer_phone text,
 country text not null,
 city text,
 address text,
 display_currency text not null default 'KES',
 exchange_rate_to_kes numeric(18,8) not null default 1,
 subtotal_kes numeric(12,2) not null check (subtotal_kes >= 0),
 discount_kes numeric(12,2) not null default 0 check (discount_kes >= 0),
 shipping_kes numeric(12,2),
 total_kes numeric(12,2),
 status text not null default 'awaiting_shipping_quote'
  check (status in ('awaiting_shipping_quote','pending_payment','paid','processing','shipped','completed','cancelled','refunded')),
 payment_status text not null default 'unpaid'
  check (payment_status in ('unpaid','pending','paid','partially_paid','failed','refunded')),
 notes text,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
create index if not exists orders_created_at_idx on public.orders(created_at desc);
create index if not exists orders_payment_status_idx on public.orders(payment_status);

create table if not exists public.order_items (
 id uuid primary key default gen_random_uuid(),
 order_id uuid not null references public.orders(id) on delete cascade,
 product_id integer references public.products(id) on delete set null,
 product_name text not null,
 part_number text,
 quantity integer not null check (quantity > 0),
 unit_price_kes numeric(12,2) not null check (unit_price_kes >= 0),
 unit_cost_kes numeric(12,2),
 line_total_kes numeric(12,2) not null check (line_total_kes >= 0),
 created_at timestamptz not null default now()
);
create index if not exists order_items_order_id_idx on public.order_items(order_id);

create table if not exists public.payments (
 id uuid primary key default gen_random_uuid(),
 order_id uuid not null references public.orders(id) on delete restrict,
 provider text not null,
 provider_reference text not null unique,
 amount_kes numeric(12,2) not null check (amount_kes > 0),
 charged_currency text not null default 'KES',
 status text not null default 'pending' check (status in ('pending','successful','failed','cancelled','refunded')),
 gateway_fee_kes numeric(12,2) not null default 0,
 transaction_id text,
 checkout_url text,
 provider_payload jsonb,
 paid_at timestamptz,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
create index if not exists payments_order_id_idx on public.payments(order_id);
create index if not exists payments_status_idx on public.payments(status);

create table if not exists public.payment_events (
 id uuid primary key default gen_random_uuid(),
 provider text not null,
 event_key text not null,
 payment_id uuid references public.payments(id) on delete set null,
 verified boolean not null default false,
 payload jsonb not null default '{}'::jsonb,
 created_at timestamptz not null default now(),
 unique(provider,event_key)
);

create table if not exists public.refunds (
 id uuid primary key default gen_random_uuid(),
 payment_id uuid not null references public.payments(id) on delete restrict,
 amount_kes numeric(12,2) not null check (amount_kes > 0),
 reason text,
 status text not null default 'requested' check (status in ('requested','processing','successful','failed','rejected')),
 provider_reference text,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);

create table if not exists public.expenses (
 id uuid primary key default gen_random_uuid(),
 expense_date date not null default current_date,
 category text not null,
 description text not null,
 amount_kes numeric(12,2) not null check (amount_kes >= 0),
 reference text,
 created_at timestamptz not null default now()
);

create table if not exists public.settlements (
 id uuid primary key default gen_random_uuid(),
 provider text not null,
 settlement_reference text not null unique,
 settlement_date date,
 gross_kes numeric(12,2) not null default 0,
 fees_kes numeric(12,2) not null default 0,
 net_kes numeric(12,2) not null default 0,
 bank_reference text,
 status text not null default 'pending' check (status in ('pending','received','reconciled','disputed')),
 notes text,
 created_at timestamptz not null default now()
);

create table if not exists public.bank_payment_channels (
 id uuid primary key default gen_random_uuid(),
 channel_type text not null check (channel_type in ('bank_transfer','mpesa_paybill','mpesa_till','mobile_money','other')),
 display_name text not null,
 provider_or_bank text not null,
 country text not null default 'Kenya',
 currency text not null default 'KES',
 account_holder text,
 account_identifier text not null,
 branch text,
 swift_bic text,
 iban text,
 instructions text,
 is_active boolean not null default true,
 customer_visible boolean not null default true,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
alter table public.bank_payment_channels enable row level security;
drop policy if exists "Public can view active payment channels" on public.bank_payment_channels;
create policy "Public can view active payment channels" on public.bank_payment_channels
 for select to anon,authenticated using (is_active=true and customer_visible=true);
drop policy if exists "Admins manage bank payment channels" on public.bank_payment_channels;
create policy "Admins manage bank payment channels" on public.bank_payment_channels
 for all to authenticated using (exists(select 1 from public.admin_users a where a.user_id=auth.uid()))
 with check (exists(select 1 from public.admin_users a where a.user_id=auth.uid()));
grant select on public.bank_payment_channels to anon,authenticated;
grant insert,update,delete on public.bank_payment_channels to authenticated;

create table if not exists public.exchange_rates (
 id uuid primary key default gen_random_uuid(),
 base_currency text not null,
 quote_currency text not null,
 rate numeric(18,8) not null check (rate > 0),
 source text not null,
 effective_at timestamptz not null default now(),
 unique(base_currency,quote_currency,effective_at)
);

create table if not exists public.ledger_entries (
 id uuid primary key default gen_random_uuid(),
 entry_date date not null default current_date,
 entry_type text not null check (entry_type in ('sale','payment','refund','gateway_fee','expense','settlement','adjustment')),
 reference_type text,
 reference_id uuid,
 description text not null,
 debit_kes numeric(12,2) not null default 0 check (debit_kes >= 0),
 credit_kes numeric(12,2) not null default 0 check (credit_kes >= 0),
 created_at timestamptz not null default now(),
 check (debit_kes = 0 or credit_kes = 0)
);
create index if not exists ledger_entries_date_idx on public.ledger_entries(entry_date desc);

create unique index if not exists ledger_entries_reference_unique
 on public.ledger_entries(entry_type,reference_type,reference_id);

-- Only authenticated owner/admin accounts may read or change financial records.
do $$
declare t text;
begin
 foreach t in array array['orders','order_items','payments','payment_events','refunds','expenses','settlements','exchange_rates','ledger_entries'] loop
  execute format('alter table public.%I enable row level security',t);
  execute format('drop policy if exists "Admins manage %s" on public.%I',t,t);
  execute format(
   'create policy "Admins manage %s" on public.%I for all to authenticated using (exists(select 1 from public.admin_users a where a.user_id=auth.uid())) with check (exists(select 1 from public.admin_users a where a.user_id=auth.uid()))',
   t,t
  );
 end loop;
end $$;

-- Public users do not receive direct access to orders or payments.
revoke all on public.orders,public.order_items,public.payments,public.payment_events,public.refunds,public.expenses,public.settlements,public.exchange_rates,public.ledger_entries from anon;
grant select,insert,update,delete on public.orders,public.order_items,public.payments,public.payment_events,public.refunds,public.expenses,public.settlements,public.exchange_rates,public.ledger_entries to authenticated;
notify pgrst,'reload schema';
