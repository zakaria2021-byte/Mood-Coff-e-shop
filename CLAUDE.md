# CLAUDE.md — Working rules for this repository

## Project
MoodCoffee (public name: Mood Coffee Shop) digital loyalty platform. Real business project: demo first, then real customers. Read `docs/` before changing anything.

## Hard rules
1. **Audit before coding.** Inspect the repo, dependencies and Supabase connection first. Do not assume a service is connected.
2. **No destructive changes.** Do not delete or overwrite existing files, tables or data without explicit approval.
3. **No secrets in Git, logs or chat.** Never print, commit or hardcode API keys, passwords, certificates or the Supabase service-role key. Use `.env.local` (git-ignored) and `.env.example` (placeholders only).
4. **Service-role key is server-only.** Never import it in client components or expose it via `NEXT_PUBLIC_*`.
5. **No deployment and no production credentials** without explicit approval.
6. **No fake functionality.** No buttons that do nothing. Do not claim Apple/Google Wallet works until real credentials and test flows exist.
7. **Plan, then wait.** Propose each phase and wait for approval before implementing it.

## Product rules
- Reward threshold and reward value are **configurable by the owner**. Never hardcode them.
- The **only** promotion is birthday offers. No welcome, inactivity or automatic campaigns.
- Menu prices must match `docs/PROJECT_PLAN.md` exactly unless the owner changes them.
- Do not track customers by phone number. Do not collect precise location without explicit permission.
- Never claim Wallet location notifications are guaranteed.
- Customers identify with phone number + PIN. No OTP, no SMS provider. Staff can register a customer at the counter, and customers without internet must still be able to collect stamps by giving their phone number to staff.

## Engineering rules
- TypeScript strict mode. Validate all input server-side (e.g. Zod). Add database constraints as well.
- Every table has RLS enabled. Write policies deliberately; test them.
- The stamp ledger is append-only. Corrections are new entries, never edits.
- Every staff/owner mutation writes to `audit_log`.
- Schema changes only via versioned migrations in `supabase/migrations/`.
- Rate-limit registration, PIN login, stamp and redeem endpoints.
- Add tests with each feature. Run lint, type-check and tests before proposing a commit.
- Use the latest stable, mutually compatible dependency versions when development begins; do not guess versions from memory.
- Mobile-first UI. Warm coffee tones, elegant typography, clean layouts.

## Language
Project docs and code in English. Customer-facing text may need French/Arabic (to be decided by the owner).
