# SECURITY_PLAN (provisional)

## Secrets
- Real values only in local `.env.local` and the hosting provider's secret store. Never in Git, logs, screenshots or chat.
- `.env*` (except `.env.example`) in `.gitignore`. Add secret scanning on GitHub.
- Service-role key: server-only. If it ever leaks, rotate immediately.

## Authentication and authorisation
- Customers: phone number + PIN (no OTP). PIN hashed (strong hash + server-side pepper), attempt limits and temporary lockout, PIN reset by staff/owner. Staff/owner separate login; MFA for owner.
- Roles checked server-side on every sensitive route. RLS as a second line of defence.

## Data protection
- Collect the minimum: phone number, optional name, optional birth date (with consent).
- No phone-number-based tracking. No precise location collection without explicit permission.
- Moroccan personal-data law (Law 09-08, CNDP) may require a declaration/authorisation for collecting customer data. **To be verified with the competent authority before real customers.**
- Privacy notice and consent wording on registration.
- Exports are limited to owner/manager, logged, and handled carefully.

## Abuse prevention
- Rate limiting on registration, PIN login, stamp, redeem.
- Anti-duplicate: idempotency keys, minimum delay, daily cap, row locking.
- Staff misuse (stamping without a sale) cannot be fully eliminated; mitigated by audit log, per-staff reports and anomaly review.

## Known trade-off of phone + PIN (no OTP)
Someone could register a number that is not theirs. Mitigations: stamps are only added by staff, redemption happens in person with staff checking, PIN lockout, and the number is not trusted as proof of identity for anything sensitive. OTP can be added later if abuse appears.

## Integrity
- Append-only ledger and audit log. Corrections are new entries with a reason.
- Database constraints plus server validation.

## Application security
- Input validation (Zod), output encoding, CSRF-safe patterns, secure cookies, strict security headers/CSP, dependency updates, no secrets in client bundles.

## Operations
- Backups and point-in-time recovery on the production Supabase plan; restore test before launch.
- Separate staging and production. Logs without personal data or secrets.
- Incident basics: revoke keys, disable staff accounts, review audit log.

## Pre-launch checklist
RLS tests pass; no service-role key in client bundle; PIN lockout and rate limits tested; backups verified; privacy notice live; legal declaration checked; owner MFA enabled.
