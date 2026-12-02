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
   default now(),
  unique (customer_id, offer_id, year)
);

create table public.menu_categories (
  id          uuid primary key default gen_random_uuid(),
  name        text not null unique,
  sort_order  int not null default 0,
  active      boolean not null default true,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

create table public.menu_items (
  id           uuid primary key default gen_random_uuid(),
  category_id  uuid not null references public.menu_categories (id),
  name         text not null,
  price_dh     numeric(6, 2) not null check (price_dh >= 0),
  sort_order   int not null default 0,
  active       boolean not null default true,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now(),
  unique (category_id, name)
);

create table public.merchant_locations (
  id          uuid primary key default gen_random_uuid(),
  name        text not null,
  address     text,
  latitude    numeric(9, 6) not null check (latitude between -90 and 90),
  longitude   numeric(9, 6) not null check (longitude between -180 and 180),
  active      boolean not null default true,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

create table public.wallet_passes (
  id                    uuid primary key default gen_random_uuid(),
  customer_id           uuid not null references public.customers (id) on delete cascade,
  platform              text not null check (platform in ('apple', 'google')),
  serial_or_object_id   text not null unique,
  push_token            text,
  status                text not null default 'active' check (status in ('active', 'revoked')),
  last_updated_at       timestamptz not null default now(),
  created_at            timestamptz not null default now()
);

create table public.audit_log (
  id           bigint generated always as identity primary key,
  actor_id     uuid,
  actor_role   text,
  action       text not null,
  entity       text not null,
  entity_id    text,
  before_data  jsonb,
  after_data   jsonb,
  ip           inet,
  created_at   timestamptz not null default now()
);

create table public.export_log (
  id           bigint generated always as identity primary key,
  actor_id     uuid not null,
  export_type  text not null,
  row_count    int not null check (row_count >= 0),
  created_at   timestamptz not null default now()
);

create trigger set_updated_at before update on public.staff_members
  for each row execute function public.set_updated_at();
create trigger set_updated_at before update on public.customers
  for each row execute function public.set_updated_at();
create trigger set_updated_at before update on public.loyalty_programs
  for each row execute function public.set_updated_at();
create trigger set_updated_at before update on public.birthday_offers
  for each row execute function public.set_updated_at();
create trigger set_updated_at before update on public.menu_categories
  for each row execute function public.set_updated_at();
create trigger set_updated_at before update on public.menu_items
  for each row execute function public.set_updated_at();
create trigger set_updated_at before update on public.merchant_locations
  for each row execute function public.set_updated_at();

create trigger stamp_ledger_append_only before update or delete on public.stamp_ledger
  for each row execute function public.forbid_modification();
create trigger stamp_ledger_no_truncate before truncate on public.stamp_ledger
  for each statement execute function public.forbid_modification();

create trigger redemptions_append_only before update or delete on public.redemptions
  for each row execute function public.forbid_modification();

create trigger audit_log_append_only before update or delete on public.audit_log
  for each row execute function public.forbid_modification();
create trigger audit_log_no_truncate before truncate on public.audit_log
  for each statement execute function public.forbid_modification();

create trigger export_log_append_only before update or delete on public.export_log
  for each row execute function public.forbid_modification();

create view public.customer_balances
with (security_invoker = true) as
select customer_id, program_id, sum(delta)::int as balance
from public.stamp_ledger
group by customer_id, program_id;

alter table public.staff_members          enable row level security;
alter table public.customers              enable row level security;
alter table public.loyalty_programs       enable row level security;
alter table public.stamp_ledger           enable row level security;
alter table public.redemptions            enable row level security;
alter table public.birthday_offers        enable row level security;
alter table public.birthday_offer_grants  enable row level security;
alter table public.menu_categories        enable row level security;
alter table public.menu_items             enable row level security;
alter table public.merchant_locations     enable row level security;
alter table public.wallet_passes          enable row level security;
alter table public.audit_log              enable row level security;
alter table public.export_log             enable row level security;

create policy "public can read active menu categories"
  on public.menu_categories for select to anon, authenticated using (active);
create policy "public can read active menu items"
  on public.menu_items for select to anon, authenticated using (active);
create policy "public can read active loyalty program"
  on public.loyalty_programs for select to anon, authenticated using (active);
create policy "public can read active birthday offers"
  on public.birthday_offers for select to anon, authenticated using (active);
create policy "public can read active locations"
  on public.merchant_locations for select to anon, authenticated using (active);

revoke all on all tables in schema public from anon, authenticated;
revoke all on all sequences in schema public from anon, authenticated;
alter default privileges in schema public revoke all on tables from anon, authenticated;
alter default privileges in schema public revoke all on sequences from anon, authenticated;

grant select on public.menu_categories,
                public.menu_items,
                public.loyalty_programs,
                public.birthday_offers,
                public.merchant_locations
  to anon, authenticated;

insert into public.loyalty_programs
  (name, stamps_required, reward_label, reward_max_value_dh, min_minutes_between_stamps, max_stamps_per_day)
values
  ('Mood Coffee Loyalty', 6, 'Free drink up to 14 DH', 14.00, 0, 1);

insert into public.birthday_offers (title, description, valid_days_around_birthday)
values ('Birthday drink', 'One free drink during your birthday week', 7);

insert into public.menu_categories (name, sort_order) values
  ('Hot Coffee', 1),
  ('Iced Coffee', 2),
  ('Piña Colada', 3),
  ('Mojito', 4);

insert into public.menu_items (category_id, name, price_dh, sort_order)
select c.id, v.item_name, v.price, v.ord
from (values
  ('Hot Coffee', 'Espresso', 7, 1),
  ('Hot Coffee', 'Americano', 7, 2),
  ('Hot Coffee', 'Latte', 8, 3),
  ('Hot Coffee', 'Nass-Nass', 8, 4),
  ('Hot Coffee', 'Cappuccino', 8, 5),
  ('Hot Coffee', 'Chocolate Milk', 8, 6),
  ('Hot Coffee', 'Hot Chocolate', 10, 7),
  ('Hot Coffee', 'Dark Mocha', 10, 8),
  ('Hot Coffee', 'White Mocha', 10, 9),

  ('Iced Coffee', 'Iced Americano', 12, 1),
  ('Iced Coffee', 'Iced Latte', 14, 2),
  ('Iced Coffee', 'Iced Spanish Latte', 15, 3),
  ('Iced Coffee', 'Iced Dark Mocha', 15, 4),
  ('Iced Coffee', 'Iced White Mocha', 15, 5),
  ('Iced Coffee', 'Iced Espresso Tonic', 17, 6),

  ('Piña Colada', 'Piña Colada', 15, 1),
  ('Piña Colada', 'Piña Strawberry', 17, 2),
  ('Piña Colada', 'Piña Mango', 17, 3),
  ('Piña Colada', 'Piña Frambo', 17, 4),
  ('Piña Colada', 'Piña Tropical', 17, 5),
  ('Piña Colada', 'Piña Bleu', 17, 6),

  ('Mojito', 'Mojito Classique', 12, 1),
  ('Mojito', 'Strawberry Dream', 14, 2),
  ('Mojito', 'Sunny Mango', 14, 3),
  ('Mojito', 'Blue Vibe', 14, 4),
  ('Mojito', 'Tropical Crown', 14, 5),
  ('Mojito', 'Frambo', 14, 6),
  ('Mojito', 'Passion', 14, 7),
  ('Mojito', 'Wave', 14, 8),
  ('Mojito', 'Coco', 14, 9)
) as v (cat_name, item_name, price, ord)
join public.menu_categories c on c.name = v.cat_name;
