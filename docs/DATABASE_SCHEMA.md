# DATABASE_SCHEMA (provisional draft — not yet applied to any database)

All tables: RLS enabled, `created_at timestamptz default now()`. Schema changes only through migrations in `supabase/migrations/`.

## Identity and access
- **customers**: `id uuid pk default gen_random_uuid()`, `phone text unique not null` (E.164, validated), `full_name text`, `pin_hash text` (never the PIN), `failed_pin_attempts int default 0`, `locked_until timestamptz null`, `birth_date date null` (optional, consent), `consent_at timestamptz`, `registered_by_staff_id uuid null`, `status text`.
- **staff_members**: `id uuid pk` (= auth user id), `full_name`, `role text check in ('staff','manager','owner')`, `active boolean`.

## Loyalty configuration (owner-controlled)
- **loyalty_programs**: `id`, `name`, `stamps_required int check > 0`, `reward_label text`, `min_minutes_between_stamps int`, `max_stamps_per_day int`, `active boolean`. No hardcoded values.

## Loyalty data
- **stamp_ledger** (append-only): `id`, `customer_id fk`, `program_id fk`, `delta int not null` (+ stamp, − correction/redeem), `reason text check in ('visit','purchase','correction','redemption')`, `staff_id fk`, `idempotency_key text unique not null`, `note text`. UPDATE/DELETE denied by policy and trigger. Balance = `sum(delta)`.
- **redemptions**: `id`, `customer_id`, `program_id`, `ledger_id fk`, `staff_id`, `redeemed_at`.
- **birthday_offers**: `id`, `title`, `description`, `valid_days_around_birthday int`, `active`.
- **birthday_offer_grants**: `id`, `customer_id`, `offer_id`, `year int`, `used_at null`, `unique(customer_id, offer_id, year)`.

## Menu
- **menu_categories**: `id`, `name`, `sort_order`, `active`.
- **menu_items**: `id`, `category_id fk`, `name`, `price_dh numeric(6,2) check >= 0`, `active`, `sort_order`. Seeded with the exact prices in PROJECT_PLAN.

## Wallet and locations
- **merchant_locations**: `id`, `name`, `address`, `latitude`, `longitude`, `active`.
- **wallet_passes**: `id`, `customer_id`, `platform check in ('apple','google')`, `serial_or_object_id unique`, `push_token null`, `last_updated_at`, `status`.

## Audit
- **audit_log** (append-only): `id`, `actor_id`, `actor_role`, `action`, `entity`, `entity_id`, `before jsonb`, `after jsonb`, `ip inet null`, `created_at`.
- **export_log**: `id`, `actor_id`, `export_type`, `row_count`, `created_at`.

## RLS outline
- Customers do not use Supabase Auth: they are identified by phone + PIN through server routes. Direct anon/authenticated access to customer and loyalty tables is denied by RLS; the server (service role) returns only the logged-in customer's own data. Menu tables are publicly readable.
- Staff: read customers/ledger as needed; writes only through server routes.
- Owner: full read; configuration writes via server routes; audit log read-only.
- Menu tables: public read of active rows; writes owner only.
- Service-role key used only on the server.

## Constraints that prevent duplicates
`unique(idempotency_key)`; minimum-delay and daily-limit checks inside a transaction with row locking on the customer/program pair.
