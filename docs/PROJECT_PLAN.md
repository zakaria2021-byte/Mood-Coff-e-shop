# PROJECT_PLAN (provisional)

## Goal
Let Mood Coffee Shop customers collect and redeem loyalty stamps digitally, with no app install, while the owner controls rules, staff, menu and reports.

## Users
- **Customer**: registers with phone number, views card, history, menu.
- **Staff**: authorised to add stamps and redeem rewards.
- **Owner/admin**: full control, reports, configuration.

## In scope
Public site and digital menu; phone-number registration/login (phone number + PIN, no OTP); digital loyalty card (web) + Apple/Google Wallet; QR and NFC entry points; stamp and reward history; staff stamping/redemption with authorisation; owner dashboard (customers, search by phone, staff, corrections with audit trail, rewards, menu, loyalty settings, birthday offers, reports, CSV exports); Wallet location features (merchant locations).

## Out of scope
Welcome promotions, inactivity promotions, automatic campaigns, a native mobile app, online ordering/payments, customer phone-number tracking.

## Open decisions (owner)
- Stamps required per reward and the reward itself: proposed defaults below, to be confirmed by the owner.
- Rules per stamp (one per visit? per purchase amount? daily limit?).
- Minimum delay between stamps (anti-duplicate).
- Languages (French, Arabic, English?).
- Number of staff accounts and permission levels; one or several locations.
- Domain name, logo, brand assets, shop coordinates.
- Birthday offer content and whether birthdate is collected (optional, with consent).

## Decisions taken
- **No OTP for customers.** Customers are identified by phone number (plus a PIN to view their card online). Reason: some customers have no data connection, and SMS costs are avoided. A customer without internet can still collect stamps by giving their phone number to staff at the counter.
- Staff can register a customer at the counter.

## Proposed loyalty defaults (owner can change anytime in the dashboard)
- 6 stamps = 1 free drink.
- One stamp per customer per day.
- Reward: one drink up to 14 DH; for a more expensive drink the customer pays the difference.
- Birthday offer (the only promotion): one free drink during the birthday week.
- Context: new shop in Safi (small city); goal is to attract visitors and encourage repeat visits.

## Success criteria
Customer can register in under a minute; staff can stamp in a few seconds; no duplicate stamps; owner can correct and audit every change; no secret ever exposed.

## Menu data (exact, from the business)
**Hot coffee**: Espresso 7 DH, Americano 7 DH, Latte 8 DH, Nass-Nass 8 DH, Cappuccino 8 DH, Chocolate Milk 8 DH, Hot Chocolate 10 DH, Dark Mocha 10 DH, White Mocha 10 DH.

**Iced coffee**: Iced Americano 12 DH, Iced Latte 14 DH, Iced Spanish Latte 15 DH, Iced Dark Mocha 15 DH, Iced White Mocha 15 DH, Iced Espresso Tonic 17 DH.

**Piña colada**: Piña Colada 15 DH, Piña Strawberry 17 DH, Piña Mango 17 DH, Piña Frambo 17 DH, Piña Tropical 17 DH, Piña Bleu 17 DH.

**Mojito**: Mojito Classique 12 DH, Strawberry Dream 14 DH, Sunny Mango 14 DH, Blue Vibe 14 DH, Tropical Crown 14 DH, Frambo 14 DH, Passion 14 DH, Wave 14 DH, Coco 14 DH.

Contact: +212 682 706 542, Instagram @MOODCOFFEE07.
