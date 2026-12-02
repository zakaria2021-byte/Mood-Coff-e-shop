# IMPLEMENTATION_ROADMAP (provisional)

Each phase needs approval before it starts. Complexity: L low, M medium, H high.

| # | Phase | Main deliverables | Complexity |
|---|---|---|---|
| 0 | Audit and setup | Verify repo and Supabase access; project scaffold; env handling; CI; migrations folder | M |
| 1 | Foundation | Auth, roles, base schema migrations, RLS skeleton, audit log | M |
| 2 | Public site and menu | Branding, responsive home, menu from DB with exact prices | L–M |
| 3 | Customer accounts | Phone + PIN registration/login (also at the counter), web loyalty card, history | M |
| 4 | Staff stamping and redemption | QR token, stamp/redeem APIs, duplicate prevention, rate limits | H |
| 5 | Owner dashboard | Customers, phone search, staff, corrections, rules, menu, birthday offers | M–H |
| 6 | Reports and exports | Analytics, CSV exports (logged) | M |
| 7 | QR and NFC | Public QR, NFC tag URLs, print assets | L |
| 8 | Wallet | Apple and Google passes, updates | H |
| 9 | Locations, hardening, launch | Merchant locations in passes, e2e tests, security review, staging, go-live | M |

## External requirements (before the relevant phase)
- Phase 0: GitHub repo access; Supabase project (separate staging/production recommended).
- Phase 8: Apple Developer Program membership, Pass Type ID and certificate; Google Wallet issuer account and service account.
- Launch: domain, commercial hosting plan, logo and assets, shop coordinates, owner decisions on threshold/reward, legal check.

## Risks
- Wallet location notifications are best-effort and not guaranteed.
- Phone + PIN is weaker than OTP: someone could register another person's number. Mitigated by staff checks at redemption and PIN lockout; OTP can be added later.
- Apple pass updates need a web service and push.
- Staff misuse can be limited, not eliminated.
- Data-protection compliance.

## First implementation step (Phase 0, after approval)
Confirm the Supabase project is visible and accessible, then scaffold the Next.js + TypeScript + Tailwind project in an empty branch, add `.gitignore`, copy `.env.example`, and set up lint, type-check and tests. No features yet.
