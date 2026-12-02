# ARCHITECTURE (provisional)

## Stack (to be confirmed at Phase 0)
Next.js (App Router) + TypeScript + Tailwind CSS; Supabase PostgreSQL, Auth and RLS; server-side route handlers for all sensitive operations; GitHub; Vercel (Pro or equivalent commercial plan).

## Environments
`local` (Supabase local or a dev project) → `staging` (separate Supabase project) → `production`. Separate credentials per environment. Nothing deployed without approval.

## Components
- **Public site**: home, menu, registration/login, customer account (card, history).
- **Staff interface**: scan/enter customer, add stamp, redeem reward.
- **Owner dashboard**: customers, staff, loyalty rules, menu, birthday offers, reports/export, audit log.
- **API layer**: Next.js route handlers using a server-only Supabase client; all validation here.
- **Database**: Postgres with RLS, constraints, append-only ledger, audit log.
- **Wallet service**: server code that issues/updates Apple and Google passes.

## Authentication
- **Customers**: phone number + 4-digit PIN. No OTP and no SMS provider. Customers do not use Supabase Auth directly: server routes verify phone + PIN (PIN stored hashed with a server-side pepper) and issue a signed session cookie. Staff can also register a customer at the counter. A customer with no internet can still collect stamps: staff search by phone number. Trade-off: weaker than OTP (someone could register another person's number); see SECURITY_PLAN.
- **Staff/owner**: separate login (email + password, MFA for owner), role stored server-side, never trusted from the client.

## Key flow: adding a stamp
1. Customer opens card (web or Wallet) showing a QR with a short-lived signed token.
2. Staff scans it in the staff interface (or searches by phone).
3. Server verifies: staff role, token signature/expiry, minimum delay since last stamp, daily limit, idempotency key.
4. Server inserts a `stamp_ledger` row and an `audit_log` row in one transaction.
5. Customer's card refreshes; Wallet pass update is queued.

## Key flow: redemption
Staff requests redemption → server checks balance ≥ threshold (from config) → inserts `redemptions` row and a negative ledger entry atomically → audit logged.

## QR and NFC
- Public QR/NFC tags contain only a URL to registration/loyalty page. NFC tags are written with an NDEF URL record. No secrets inside tags.
- Stamping uses the per-customer short-lived token, not the public tag.

## Wallet (Phase 8)
- **Apple Wallet**: Apple Developer Program, Pass Type ID, signing certificate; passes signed server-side; a web service plus push (APNs) for updates.
- **Google Wallet**: issuer account, service account, loyalty class and objects via the Google Wallet API.
- Web card remains the fallback.
- Location features use the merchant locations supported by each platform. They are best-effort; the platforms decide when to show them. Limits per pass apply (verify current platform documentation).

## Rate limiting
Registration, PIN login attempts, stamp and redeem endpoints (e.g. Redis-backed limiter or equivalent). Limits per IP, per phone number and per staff account.

## Testing
Unit tests (rules, validation), integration tests against a test database (including RLS policies), end-to-end tests for core flows. CI on GitHub Actions.
