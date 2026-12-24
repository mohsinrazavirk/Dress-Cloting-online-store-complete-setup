# ONLINE STORE — separated free-hosting website

- `frontend/` — publish this path on **Cloudflare Pages**. Contains website design, 42 outfit pictures, dedicated **Women** (`women.html`) and **Men** (`men.html`) collection pages, cart, checkout screens, customer account page (`account.html`) and private admin login page (`admin.html`). Public link will end in `.pages.dev` after deployment.
- `backend/` — publish this path on **Cloudflare Workers**. Has backend API in `worker.mjs`, `wrangler.toml` (D1 + Workers AI binding), D1 SQL schema+seed. Public API link will end in `.workers.dev` after deployment.
- `backend/sql/schema.sql` — users, products, orders, order_items and cart SQL tables.
- `tests/smoke.mjs` — locally run: `node tests/smoke.mjs` (simulated D1; not real Cloudflare).
- From `backend/`, run `npm test` and `npm run check` for the automated integration and syntax checks.
- `DEPLOY-STEP-BY-STEP.md` — exact Windows Cloudflare login, database setup, deployment and owner-admin steps.
- `FIX-AND-TEST-REPORT.md` — changes, local test results and deployment items that still require the owner's Cloudflare account.
- `HOSTING-STATUS.txt` — confirms whether real public URLs exist in this package.

**Current status (24 December 2026):** The store is **live and verified** on Cloudflare Pages + Workers + D1 — storefront `https://online-store-mohsin-2026.pages.dev` (current deployment `dc81b7f5`), API `https://online-store-api.loveyourshopping.workers.dev`, 100 live products (50 men / 40 women incl. 13 abayas / 10 unisex), COD checkout live, customer account page and owner-only admin. The latest round shipped the side-copy cleanup, the new Our Story photo S-1 and compact AI tool cards (see the first section below and `UPDATE-2026-12-24-FINAL-CLEANUP.md`). Checkout stays COD-only; card payments are not integrated. No private API keys or live admin password are included in this package.

**New visible store name:** ONLINE STORE. Footer: MADE FOR PAKISTAN. 100 live products (50 men, 40 women including 13 abayas, 10 unisex; 12 duplicate rows archived) and 42 clothing image files.

## 24 December 2026 — Side-copy cleanup, new Our Story photo + compact AI tool cards (latest, live & verified)

- **Side-English cleanup (live):** paired hero cards now show only the italic serif label **Women** / **Men** with a circular cream arrow button; long card captions, index numerals `01`/`02`, hero overlay sub-copy, the floating "Meet your AI stylist" note and the hero Fit Studio chip were removed from `index.html` (their CSS classes remain for tests/compatibility). Side paragraphs next to the Occasions, Collections, AI tools, Looks, Shop and How it Works section titles were removed. Titles, IDs, counters, hero AI form/chips, AI card handlers and Fit Studio entry points are unchanged. New clean-hero styles live at the end of `frontend/upgrade.css`; on >= 1360px the hero proof row stays on one line.
- **New Our Story photo — S-1 (live):** `frontend/assets/editorial/story.webp` is now a bright cream-studio shot of a woman in a maroon embroidered outfit (Pexels 34933692), 960×1200, **88,620 bytes**; `scripts/build-editorial-assets.mjs` and the `alt` text were updated. The earlier dark street photo (Pexels 40672914) is superseded.
- **Compact AI tool cards (live):** in `frontend/upgrade.css` the #ai-tools section now has tighter padding, gap and type — card min-height 304px removed (measured ~224px on 1440px, about 26% shorter), padding 18/20/16px, icon 34px, title clamp 20-24px (mobile 21px), description 12px, corner arrow 12px. Layout stays 3 + 2 on desktop and single-column on mobile; all five cards keep `data-ai-open`.
- **Preserved:** required footer tagline/credit, no "I have nothing to wear..." line, `women.html`/`men.html`, 10 abayas IDs 103-112, 100 live products (50 men / 40 women incl. 13 abayas / 10 unisex), 3D loading overlay/fallback, COD-only checkout and owner-only admin.
- **Verification:** `npm.cmd run check` exit 0 and **7/7 automated suites PASS**; headless Chrome desktop (1440px, 1280px) and mobile (390px) screenshots reviewed with 0 console errors; **15/15 live files byte-match** the local project on both the deployment and the alias (`index.html` 46,357 bytes, `upgrade.css` 110,756 bytes, `story.webp` 88,620 bytes); live `/api/health` OK and `/api/products` returns 100 live products.
- **Live:** Pages deployment `https://dc81b7f5.online-store-mohsin-2026.pages.dev` → alias `https://online-store-mohsin-2026.pages.dev`; Worker unchanged (`online-store-api`, `e215614d-4901-412b-b8d8-cab5f6b81c95`). Preview JPEGs: `Downloads\ONLINE_STORE_PHOTO_OPTIONS\ai-cards-compact-desktop.jpg` / `-mobile.jpg`.
- **Still pending:** hero & collections replacement photos (owner's 4 codes `H-W*`, `H-M*`, `C-W*`, `C-M*`), AI Try-On face cut-out & mix feature, owner-permissions admin page. See `UPDATE-2026-12-24-FINAL-CLEANUP.md`.

## 23 December 2026 — "The Luxury Edit" homepage redesign + hero photos (live & verified; Story photo later replaced - see 24 Dec section above)

- **New homepage hero photography:** Women's hero is now **W1** — a bride in a royal blue and gold dupatta (Pexels 8701886) → `frontend/assets/editorial/hero-women.webp` (680×1020, 82,392 bytes); Men's hero is **M2** — a man in a crisp white kurta outdoors (Pexels 37045884) → `frontend/assets/editorial/hero-men.webp` (680×1020, 52,954 bytes). Both are locally cropped/bundled by `scripts/build-editorial-assets.mjs`; hero alt text updated.
- **Whole first page rebuilt in the "Luxury Editorial" style:** deep forest green + cream + antique gold, magazine serif typography (**Cormorant Garamond** + DM Sans), scoped to `body.home-luxury` in `frontend/upgrade.css` so `women.html` / `men.html` keep their own layouts. Sections: edition masthead hero (“Not sure what to wear?”) with gold-framed Women/Men cards, gold marquee ribbon, dark forest benefits bar, numbered Occasions lookbook, large Collections spread + dark Abaya Edit promo, dark Style Studio AI tools (3 + 2 grid, gold-highlighted Virtual Try-On card), light Fit Studio band (“Does this dress suit me?”), editorial Looks cards, cream boutique Shop (2-column product grid on phones), dark How It Works, new split Our Story spread with bundled `story.webp`, dark newsletter band and couture footer.
- **New editorial asset:** `frontend/assets/editorial/story.webp` (960×1200, 83,224 bytes; Pexels 40672914; replaced 24 Dec by S-1, 88,620 bytes, see top section) — five bundled editorial WebPs in total, no runtime hotlinks.
- **Nothing functional changed:** every existing ID/class/hook is preserved — AI stylist form & chips, all 5 clickable `data-ai-open` cards, 6 `data-occasion-open` buttons, 3D Fit Studio, looks tabs/gallery, 100 live products, collection chips, cart, wishlist, account, tracking, COD checkout, footer tagline/credit and no “I have nothing to wear…”. Meta title/description refreshed.
- **Verification:** 7 automated suites PASS (`cd backend && npm.cmd run check && npm.cmd test`); live headless-Chrome desktop (1440 px) and mobile (390 px) screenshots reviewed; live files (`index.html` 48,089 bytes, `upgrade.css` 108,128 bytes, `story.webp`, hero WebPs, scripts, `women.html`, `men.html`, `admin.html`) byte-match the local project on both the alias and the deployment; live owner login verified with a temporary password shared in chat only (never stored in docs/ZIP).
- **Live (23 Dec; later superseded by 24 Dec `dc81b7f5`):** Pages deployment `https://e8c07972.online-store-mohsin-2026.pages.dev` → alias `https://online-store-mohsin-2026.pages.dev`; Worker unchanged (`e215614d-…`, `/api/health` ok, checkout available, `aiImageAvailable: true`).
- See `UPDATE-2026-12-23-MEN-WOMEN-ABAYAS.md` §0.3 (redesign) and §0.2 (hero photos) for full details.

## 23 December 2026 — Homepage Women + Men paired hero layout (earlier round; photos and styling refreshed above)

- **Both collections on the homepage hero:** the right side of the hero shows two tall, clickable editorial cards — **For Her · The Women's Edit** → `women.html` and **For Him · The Men's Edit** → `men.html` — while the AI stylist form, chips, counters, Fit Studio chip and floating AI note stay in place. (Layout kept; photos replaced by W1/M2 above.)
- **Bundled editorial photography:** `frontend/assets/editorial/hero-women.webp`, `hero-men.webp`, `edit-women.webp`, `edit-men.webp` (plus `story.webp` added with the redesign) are optimized local WebPs built by `scripts/build-editorial-assets.mjs` from free-to-use Pexels photos. The `#collections` Women/Men tiles use the wide editorial images.
- **Mobile polish:** collection tiles stack full-width on phones and the AI Style Finder button shrinks to a round bubble so it no longer covers labels.
- **First shipped:** Pages deployment `https://67d407c1.online-store-mohsin-2026.pages.dev` (alias `https://online-store-mohsin-2026.pages.dev`); Worker unchanged.
- See `UPDATE-2026-12-23-MEN-WOMEN-ABAYAS.md` §0.1 for the original round.

## 23 December 2026 — AI photo preview hotfix (live & verified)

- **Fixed the Fit Studio / photo-preview error (“Preview not created — The AI could not create this preview right now…”).** Unreadable or mislabeled photos (for example HEIC renamed to `.jpg`, corrupt JPEGs) are now rejected on the device with a clear message and are **never** sent to the AI. The Worker also checks real JPEG/PNG/WebP magic bytes and returns `400` with a clear message instead of a generic failure.
- **Resilient Workers AI try-on.** Transient failures are retried once; the cheaper **FLUX.2 [klein] 4B** (`@cf/black-forest-labs/flux-2-klein-4b`, ~10× fewer Neurons than 9B) is now the default and fallback model; decode errors map to `400 ai_decode`, daily free-limit exhaustion to `503 ai_quota`, and provider overload to `503 ai_busy`. The invalid production `FASHN_API_KEY` secret was deleted (FASHN remains optional; Workers AI needs no key).
- **No more dead-end: labelled on-device style board.** When the AI provider is unavailable (including the current Workers AI free daily limit), the Fit Studio AI tab and photo-preview modal instantly show a clean on-device style board (your photo + the selected piece) clearly labelled *“Style board preview (on-device)… not an AI try-on”*, with **Try AI photo preview again** to retry. Unreadable-photo errors still stay visible as errors.
- **Verification:** 7 automated suites PASS (`npm.cmd run check && npm.cmd test`; try-on suite 11 scenarios, account/AI suite 37 checks), live API checks 8/8 and live headless-Chrome checks 8/8 (Fit Studio AI tab + preview modal). Worker redeployed (`e215614d-…`) and Pages redeployed (`https://d324ee4b.online-store-mohsin-2026.pages.dev`; alias `https://online-store-mohsin-2026.pages.dev`).
- **Quota note:** the free Workers AI daily allocation was used up during live testing and resets at **00:00 UTC (05:00 PKT)**. Until then valid photos get the instant on-device style board; afterwards the 4B model generates real AI previews again.
- See `UPDATE-2026-12-23-MEN-WOMEN-ABAYAS.md` §0 for root cause, full changelog and verification details.

## 23 December 2026 — Men's & Women's pages + Abaya Edit (live & verified)

- **Dedicated collection pages:** `frontend/women.html` (*Grace in every thread.*, 40 styles, Abayas first) and `frontend/men.html` (*Sharp. Easy. Always you.*, 50 styles) share `collection.css` + `collection.js` with editorial heroes, search, sort, type pills, 12-per-page load more, quick view (sizes/colours), wishlist, bag drawer and handoffs to checkout / 3D Fit Studio / AI stylist. Homepage nav, category tiles, footer and a new **Abaya Edit** spotlight all link to them.
- **10 new abaya dresses** (IDs 103–112) with bundled WebP images: catalogue is now **100 live products** — 50 men / 40 women (13 abayas) / 10 unisex. Additive idempotent migration: `backend/sql/migrations/2026-12-23-abaya-collection.sql`; applied to local and production D1.
- **Whole AI cards clickable + 3D hardening:** every `.ai-feature` card opens its tool from anywhere on the card (`data-ai-open`), the 3D Fit Studio shows a loading overlay and keeps its image fallback, and closed modals can no longer intercept clicks on the 3D canvas. Mobile badge/stats/announcement polish included.
- **Verification:** 7 automated suites pass (`cd backend && npm.cmd check && npm.cmd test`, including the new 209-check `tests/collections-smoke.mjs`), local + live headless-Chrome E2E passed (Women/Men pages, 13 abayas, bag/wishlist/checkout, 3D handoff, AI card clicks, Workers AI stylist reply), and live Pages + D1 serve 100 products.
- See `UPDATE-2026-12-23-MEN-WOMEN-ABAYAS.md` for the full changelog, abaya table and live URLs.

## 23 December 2026 upgrade (live & verified)

- **Redesigned “HOW IT WORKS” + footer:** dark premium 3-step panel and a polished dark footer with `Boys' & girls' style for real life. Designed for your everyday.`, `✦ AI stylist · ◇ Outfit builder · ◎ 3D Fit Studio`, and **Designed & developed by Mohsin Raza**. The old phrase “From ‘I have nothing to wear’ to a complete outfit on its way — for girls, boys and everyone in between.” is removed everywhere.
- **AI Studio works online — no “Not configured”:** `backend/wrangler.toml` now declares the keyless Cloudflare Workers AI binding (`[ai] binding = "AI"`). AI Personal Stylist, AI Insights and the AI description writer use Gemini when `GEMINI_API_KEY` exists, otherwise **Workers AI** (`@cf/meta/llama-3.3-70b-instruct-fp8-fast`), otherwise the built-in guide. AI Photo Try-On uses FASHN when a valid key is available and automatically falls back to **Workers AI FLUX.2 [klein]** (now defaulting to `@cf/black-forest-labs/flux-2-klein-4b` — see the 23 Dec hotfix section above; this section originally shipped with `flux-2-klein-9b`); the 3D Fit Studio still works on-device. Admin → AI Studio now shows live statuses (*Online · Workers AI / Gemini / FASHN / Built-in / 3D Fit Studio*) and has a **Live AI test** button.
- **Separate customer account page:** `frontend/account.html` + `account.js` + `account.css` provide customer login/register and a private dashboard showing only that customer's own orders, items, totals, delivery timeline and **Tracking ID** (`TRK-…`). Admin accounts are redirected to `admin.html`. Customers can never call admin APIs.
- **Owner admin upgrades:** order details now include the tracking ID + delivery timeline; AI Studio shows online engines and a real assistant test; developer credit added.
- **Order tracking everywhere:** `POST /api/orders`, `/api/orders/lookup`, `GET /api/orders` and admin order APIs return `trackingNumber` and `timeline`; the storefront track modal shows a rich tracking card.
- **Verification:** all 6 automated suites pass (`cd backend && npm.cmd run check && npm.cmd test`); live Worker health reports `assistantMode: "workers-ai"`, a live assistant reply was generated by Workers AI, a live AI try-on returned a completed preview via Workers AI, and live Pages serves the updated storefront, `/account` and `/admin`.
- See `UPDATE-2026-12-23-AI-ACCOUNTS.md` for details and `SETUP-GUIDE.md` §5.6 for the AI setup/verification commands.

## D1 binding error quick fix

If the deployed API returns `D1 database binding missing`, read `D1-BINDING-ERROR-FIX.md` and run `FIX-D1-BINDING.ps1` from the project root. The binding variable must be exactly `DB`.


## AI Personal Stylist and shopping tools

- Natural-language product discovery in English and Roman Urdu.
- Recommendations matched against live D1 catalogue data: Men/Women/Unisex, product type, budget in PKR, occasion, colour, size and stock availability.
- Recommendation reasons and clickable product picks.
- Short multi-turn chat context is kept in the browser session only; it is not written to the SQL database.
- A built-in smart catalogue guide works without an AI key. Optional Gemini replies are generated server-side only; the key is never put in `frontend/config.js`.

### Enable optional Gemini AI

1. Create a Gemini API key in [Google AI Studio](https://aistudio.google.com/api-keys).
2. In PowerShell, enter `backend/` and run `wrangler secret put GEMINI_API_KEY`; paste the key only at the secure prompt.
3. Run `wrangler deploy`. The Worker uses `GEMINI_MODEL` from `wrangler.toml` by default (`gemini-3.8-flash`); change it only to a model available to your API key.
4. Open the storefront and check the assistant status. It should say `Gemini AI active · catalogue matching`.

Without a Gemini key, the Smart Style Finder still filters the actual catalogue and returns matching in-stock products. Gemini API usage is subject to Google's quotas, terms and any applicable billing. Never paste the key into frontend files or public chat.


## AI Personal Stylist and shopping tools

- Natural-language product discovery in English and Roman Urdu.
- Recommendations matched against live D1 catalogue data: Men/Women/Unisex, product type, budget in PKR, occasion, colour, size and stock availability.
- Recommendation reasons and clickable product picks.
- Short multi-turn chat context is kept in the browser session only; it is not written to the SQL database.
- A built-in smart catalogue guide works without an AI key. Optional Gemini replies are generated server-side only; the key is never put in `frontend/config.js`.

### Enable optional Gemini AI

1. Create a Gemini API key in [Google AI Studio](https://aistudio.google.com/api-keys).
2. In PowerShell, enter `backend/` and run `wrangler secret put GEMINI_API_KEY`; paste the key only at the secure prompt.
3. Run `wrangler deploy`. The Worker uses `GEMINI_MODEL` from `wrangler.toml` by default (`gemini-3.8-flash`); change it only to a model available to your API key.
4. Open the storefront and check the assistant status. It should say `Gemini key configured · smart fallback ready`; after a reply, the source label shows whether Gemini generated it or the built-in fallback answered.

Without a Gemini key, the Smart Style Finder still filters the actual catalogue and returns matching in-stock products. Gemini API usage is subject to Google's quotas, terms and any applicable billing. Never paste the key into frontend files or public chat.

### Redeploy the AI update to an existing Cloudflare site

Preserve your real `database_id`, the supplied `FRONTEND_ORIGINS` allowlist, and `frontend/config.js` Worker URL. Do not create a replacement database or change the Worker URL unless Cloudflare health checks show it is incorrect. Do not create or reseed a new D1 database if your current live one already holds orders. Deploy the Worker from `backend/` with `wrangler deploy`, then deploy `./frontend` to your existing Pages project with `wrangler pages deploy ./frontend --project-name YOUR_EXISTING_PAGES_PROJECT`. The exact existing project name is shown in Cloudflare Pages or `wrangler pages project list`.


## December 2026 storefront update (early milestone — see the top section for current live status)

- Added a dedicated four-card AI shopping feature section: AI Personal Stylist, Smart Outfit Recommendation, AI Smart Search, and Personalized Shopping Assistant. These connect to the existing `/api/assistant` catalogue-grounded endpoint; Gemini remains optional and server-side.
- The seeded sample catalogue already contains both `men` and `women` products, with garment subcategories and bundled catalog images. Product data remains sample inventory until the owner verifies actual stock, pricing, photos, and policies.
- Admin access is owner-only. The first owner is created using the one-time `SETUP_KEY` bootstrap flow in `DEPLOY-STEP-BY-STEP.md`; only accounts with role `admin` can access `/api/admin/*`. Customer accounts are denied. Do not share the setup key or owner password.
- The owner email is entered privately during the owner bootstrap step; no email address or password is hard-coded into this ZIP.
- `STORE_READY` remains `false`; checkout stays closed until real inventory and store policies are verified.


## Storefront resilience and AI feature buttons

- The Smart Outfit Recommendation card now opens the assistant panel before sending its starter prompt.
- The AI Smart Search card opens the natural-language assistant search field; the regular header search remains available for simple keyword search.
- AI Personal Stylist and Personalized Shopping Assistant both open the same catalogue-grounded assistant panel.
- If the backend product/config endpoint is unavailable or the product list is empty, the storefront loads `frontend/catalog.json`, a clearly labelled sample preview catalogue. This preview never enables checkout.
- If the assistant endpoint is unavailable, the browser uses a local deterministic catalogue matcher for preview recommendations. Gemini-generated replies still require the server-side Gemini secret and a live Worker.
- The preview catalogue uses the 32 bundled images and includes 42 men's, 42 women's and 2 unisex sample records. Replace sample data with verified inventory before accepting orders.

## Men & Women collection update

The sample catalogue now contains 86 entries (42 men, 42 women, 2 unisex), including additional men's kurtas, shalwar kameez, waistcoat/formal suit styles and women's lawn suits, maxi dresses, kurtis and abayas. The shop has quick clothing-type chips that adapt to the selected Men/Women collection. For an already populated Cloudflare D1 database, back it up and apply only `backend/sql/migrations/2026-12-19-add-men-women-collections.sql` after checking IDs 79–86 are unused; do not reseed a live database.


## Start the local website (Windows)
Run `START-LOCAL-SERVER.ps1` from PowerShell in the extracted project folder. It installs backend dependencies if needed, prepares local D1, starts the Worker and frontend servers in separate windows, and opens the website at `http://127.0.0.1:8000`. Use `npm.cmd`/`npx.cmd` in PowerShell if script execution policy blocks npm.ps1.

See `AI-VIRTUAL-TRYON-SETUP.md` for the paid AI Virtual Try-On provider setup.


## Admin AI Studio upgrade

The owner dashboard is available at `/admin.html` and remains protected by the existing owner-only authentication and server-side role checks. The **AI Studio** tab reports the live AI engines (Gemini / Cloudflare Workers AI / FASHN / built-in fallback), checks the Worker health endpoint, runs a real live AI assistant test, and links to each storefront AI feature. It never shows “Not configured”, never reveals secret values and never accepts API keys in browser forms. Customer accounts use the separate `/account.html` page and can only see their own orders.

The dashboard includes Overview, Orders, Customers, Products & Stock, AI Studio, and Store Settings. Do not weaken the owner role checks or place setup keys/passwords in frontend files.

## Double-click local startup (Windows)

1. Extract this folder.
2. Install Node.js LTS and Python if they are not already installed.
3. Double-click `START-SERVER.bat`.
4. The launcher opens separate backend and frontend server windows and opens `http://127.0.0.1:8000`.
5. Close both server windows to stop the local servers.

Local D1 is separate from the live Cloudflare database. Local `.dev.vars` is generated for local auth/session use; production Worker secrets do not automatically exist locally. Gemini uses the built-in catalogue fallback unless `GEMINI_API_KEY` is separately configured as a local secret. Never share `.dev.vars`.

## AI capability notes

- **Cloudflare Workers AI binding** (`[ai] binding = "AI"` in `wrangler.toml`) works online with no API key. It provides natural-language AI replies (Llama 3.3) and photo try-on (FLUX.2 [klein] 4B by default); usage is billed to the Cloudflare account and the Free plan has a 10,000-neuron daily allowance that resets at 00:00 UTC.
- Gemini-powered natural-language replies are used first when `GEMINI_API_KEY` exists and are subject to Google's quotas and billing; otherwise Workers AI, otherwise the built-in catalogue guide.
- FASHN photo try-on is used first when `FASHN_API_KEY` exists and has credits; otherwise Workers AI FLUX.2 [klein] 4B takes over. **Production has no FASHN key right now** (the invalid one was removed), so try-on goes straight to Workers AI. The feature is a photo-based generated clothing preview, not a live 3D avatar or a fit guarantee.
- **Unreadable photos:** the storefront decodes/downscales the photo before upload and stops with a clear message if it cannot be read (for example HEIC renamed to `.jpg`); the Worker also checks JPEG/PNG/WebP magic bytes and rejects bad photos with `400` before calling the AI.
- **If the AI preview service is unavailable** (daily free limit, provider busy, network), both the Fit Studio AI tab and the photo-preview modal show a clearly labelled **on-device style board** (your photo + the selected piece) and a retry button instead of dead-ending on an error. AI previews work again when the limit resets or the provider recovers.
- The try-on UI retains its age and photo-permission safeguards. Do not remove or bypass them.
- AI status in Admin Studio indicates secret presence and Worker reachability, not guaranteed successful provider generation.
- Cloudflare Pages + Workers + D1 remain the hosting stack. No new paid hosting platform or payment gateway is silently added.
