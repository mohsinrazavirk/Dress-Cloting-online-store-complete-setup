# ONLINE STORE AI Update — v1.1

## Customer-facing additions
- AI Style Finder floating launcher and chat panel.
- Four guided prompts: Eid look, women's office look, men's casual look, and gift finder.
- English and Roman Urdu shopping requests.
- Filters: Men/Women/Unisex, PKR budget, item type, occasion, colour, size, and available stock.
- Recommendations include why each product matched and open the product detail view when clicked.
- Clear chat control and short in-session conversation context for Gemini mode.

## Backend additions
- Smarter D1 catalogue matching and in-stock filtering.
- Optional server-side Gemini generation with catalogue-grounded prompt instructions.
- Common email, phone, OTP, and card-number patterns are redacted before chat/history text is sent to Gemini.
- Gemini key is read only from the Cloudflare Worker secret `GEMINI_API_KEY`.
- If no Gemini key exists or Gemini fails, the smart catalogue guide remains available.

## Existing functionality preserved
- 86 sample products and 32 bundled clothing images.
- D1 SQL tables, customer registration/login, owner-only admin, COD orders and stock updates.
- Existing D1 binding must remain named `DB`.

## Verification
- `node --check backend/worker.mjs` — passed.
- `node --check frontend/script.js` — passed.
- `node tests/smoke.mjs` — 37 API/D1-simulated integration checks passed.
- HTML parse — passed; no duplicate IDs; AI controls found.
- Gemini network request was mocked in tests. A real Gemini key and live Cloudflare deployment were not tested.


## 2026-12-19 — Storefront and admin clarification
- Added a visible four-feature AI shopping section with working links to the existing assistant and smart search.
- Confirmed both men's and women's seeded collections and local catalogue images are included.
- Clarified owner-only admin permissions in the dashboard login screen and README.
- Owner email is collected during secure bootstrap, not embedded in source files.
- Checkout remains disabled until real stock and store policies are verified.


## 2026-12-19 — Feature launch and fallback reliability
- Fixed Smart Outfit Recommendation so clicking its card opens the assistant before the starter prompt is sent.
- Routed AI Smart Search to the natural-language assistant input; standard keyword search remains available.
- Added a sample-catalogue fallback for empty/offline backend responses and kept checkout closed in preview mode.
- Added a local catalogue recommendation fallback if the Worker assistant endpoint is unavailable.
- Added UI/catalogue smoke tests for both genders, all four AI feature cards, bundled images and owner-only admin guards.

## 2026-12-19 — AI-first fashion discovery refresh
- Refreshed the storefront hero into an original AI-first outfit discovery experience inspired by the reference site's flow (not a copy of its branding or assets).
- Added a direct occasion prompt and quick prompts for wedding guest, office, casual weekend and Eid looks.
- Connected the hero form to the existing AI Personal Stylist assistant so prompts use the existing Gemini-backed Worker and catalogue fallback.
- Preserved the existing Men/Women catalogue, cart, wishlist, account, checkout safeguards and owner-only admin dashboard.
- Verified with `npm test` and `npm run check`.
