-- MoodCoffee loyalty platform: migration 0001 (initial schema)
-- Customers are identified by phone + PIN through server routes (service role).
-- Staff/owner are Supabase Auth users.
create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create or replace function public.forbid_modification()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  raise exception '% is append-only: % is not allowed', tg_table_name, tg_op;
end;
$$;

create table public.staff_members (
  id          uuid primary key references auth.users (id) on delete restrict,
  full_name   text not null,
  role        text not null check (role in ('staff', 'manager', 'owner')),
  active      boolean not null default true,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

create table public.customers (
  id                      uuid primary key default gen_random_uuid(),
  phone                   text not null unique
                          check (phone ~ '^\+[1-9][0-9]{7,14}$'),
  full_name               text,
  pin_hash                text,
  failed_pin_attempts     int not null default 0 check (failed_pin_attempts >= 0),
  locked_until            timestamptz,
  birth_date              date,
  consent_at              timestamptz,
  registered_by_staff_id  uuid references public.staff_members (id),
  status                  text not null default 'active' check (status in ('active', 'blocked')),
  created_at              timestamptz not null default now(),
  updated_at              timestamptz not null default now()
);

create table public.loyalty_programs (
  id                          uuid primary key default gen_random_uuid(),
  name                        text not null,
  stamps_required             int not null check (stamps_required > 0),
  reward_label                text not null,
  reward_max_value_dh         numeric(6, 2) check (reward_max_value_dh >= 0),
  min_minutes_between_stamps  int not null default 0 check (min_minutes_between_stamps >= 0),
  max_stamps_per_day          int not null default 1 check (max_stamps_per_day > 0),
  active                      boolean not null default true,
  created_at                  timestamptz not null default now(),
  updated_at                  timestamptz not null default now()
);

create unique index loyalty_programs_one_active on public.loyalty_programs ((true)) where active;

create table public.stamp_ledger (
  id               uuid primary key default gen_random_uuid(),
  customer_id      uuid not null references public.customers (id),
  program_id       uuid not null references public.loyalty_programs (id),
  delta            int not null check (delta <> 0),
  reason           text not null check (reason in ('visit', 'correction', 'redemption')),
  staff_id         uuid not null references public.staff_members (id),
  idempotency_key  text not null unique,
  note             text,
  created_at       timestamptz not null default now(),
  check (
    (reason = 'visit' and delta > 0)
    or (reason = 'redemption' and delta < 0)
    or reason = 'correction'
  ),
  check (reason <> 'correction' or note is not null)
);

create index stamp_ledger_customer_idx on public.stamp_ledger (customer_id, created_at desc);

create table public.redemptions (
  id            uuid primary key default gen_random_uuid(),
  customer_id   uuid not null references public.customers (id),
  program_id    uuid not null references public.loyalty_programs (id),
  ledger_id     uuid not null unique references public.stamp_ledger (id),
  staff_id      uuid not null references public.staff_members (id),
  reward_label  text not null,
  created_at    timestamptz not null default now()
);

create index redemptions_customer_idx on public.redemptions (customer_id, created_at desc);

create table public.birthday_offers (
  id                          uuid primary key default gen_random_uuid(),
  title                       text not null,
  description                 text,
  valid_days_around_birthday  int not null default 7 check (valid_days_around_birthday >= 0),
  active                      boolean not null default true,
  created_at                  timestamptz not null default now(),
  updated_at                  timestamptz not null default now()
);

create table public.birthday_offer_grants (
  id                  uuid primary key default gen_random_uuid(),
  customer_id         uuid not null references public.customers (id),
  offer_id            uuid not null references public.birthday_offers (id),
  year                int not null check (year between 2000 and 2100),
  used_at             timestamptz,
  used_by_staff_id    uuid references public.staff_members (id),
  created_at          timestamptz not null
  