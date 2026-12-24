# Online Store — Updated Fix and Test Report

## Changes included in this archive

1. **Four AI feature cards are wired:** AI Personal Stylist and Personalized Shopping Assistant open the assistant; Smart Outfit Recommendation opens the assistant and sends its starter prompt; AI Smart Search opens the assistant with a natural-language search placeholder. The regular keyword search remains available in the header.
2. **Men/Women catalogues:** 86 sample records are included: 42 men, 42 women and 2 unisex. Both collections have navigation tabs and category tiles.
3. **Empty/offline catalogue recovery:** added `frontend/catalog.json` with sample records and bundled local images. If the Worker is unreachable or returns an empty product list, the site shows a clearly labelled catalogue preview instead of an empty collection. Checkout is forcibly kept closed in preview mode.
4. **Assistant fallback:** if the Worker assistant endpoint is unavailable, a local deterministic catalogue matcher can return preview recommendations by gender, budget, colour, size and item type. This is not a replacement for a live Gemini model.
5. **CORS allowlist:** Worker config includes the supplied Pages hostname and stable project hostname.
6. **Owner-only admin:** `/admin.html` is login-first. First-owner bootstrap is protected by a private one-time setup key; customer registrations receive the `customer` role. Backend `/api/admin/*` routes enforce admin role.
7. **Store settings:** owner can adjust delivery fee, free-delivery threshold and store-open switch. Production checkout additionally requires `STORE_READY=true`; both gates default closed.
8. **Payment clarity:** COD is the only implemented order method. Card payments are not integrated. Store footer now states checkout/COD are paused pending real inventory and policies.

## Local tests performed

- `node --check backend/worker.mjs` — PASS.
- `node --check frontend/script.js` — PASS.
- `node --check frontend/admin.js` — PASS.
- `node tests/smoke.mjs` — PASS: 51 Worker API requests using an in-memory SQLite/D1-compatible test shim. Includes owner bootstrap/login, customer role restrictions, admin authorization, CORS, settings gates, catalogue matching, carts, orders, stock and order tracking.
- `node tests/ui-smoke.mjs` — PASS: verifies all four feature cards and their click handlers, sample product counts, bundled image paths, local assistant fallback and admin role guards.
- SQLite schema + seed — PASS: 86 sample product rows (42 men, 42 women, 2 unisex).
- Bundled image validation — PASS: all 86 preview products point to existing local image files among the 32 bundled assets.

## Tests not performed / limits

- A real interactive browser E2E run was blocked by the execution environment's browser navigation restrictions; click behavior was checked through source-level UI smoke assertions, not a real browser session.
- The live Worker health endpoint and live D1 database could not be independently reached from this workspace. The public Pages HTML is accessible, but its live collection currently renders empty, which indicates the deployed frontend/backend/catalogue still needs live repair.
- No deployment was made to the user's Cloudflare account.
- No real Gemini key or Safepay merchant integration was available; Gemini remains optional and card payment is not implemented.
- Sample inventory/photos/prices must be replaced or verified by the owner.

## Required live deployment steps

1. Back up the existing D1 database. Do not recreate it, delete it, or blindly rerun seed data if it contains live products or orders.
2. Confirm the database ID and `DB` binding in `backend/wrangler.toml`.
3. Confirm private Worker secrets `AUTH_SECRET` (32+ chars) and `SETUP_KEY` (32+ chars).
4. Apply the schema migration only after confirming the existing D1 state; preserve existing orders and products.
5. Deploy the Worker and verify `/api/health` and `/api/products` return valid JSON with expected catalogue data.
6. Deploy the `frontend/` directory to the existing Pages project. Confirm `frontend/config.js` points to the actual Worker URL.
7. Create the first owner account using the one-time bootstrap instructions, then immediately delete the `SETUP_KEY` secret.
8. Test the owner dashboard at `/admin.html`; test a customer login is denied from admin data/routes.
9. Keep `STORE_READY=false` until actual inventory, contact, delivery and returns/exchange policies are verified.
