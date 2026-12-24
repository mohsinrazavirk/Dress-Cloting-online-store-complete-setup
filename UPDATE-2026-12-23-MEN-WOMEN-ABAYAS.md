# Men's & Women's Pages + Abaya Edit — 23 December 2026

This round upgrades the storefront UI/UX, adds dedicated **Women** and **Men** shopping pages, adds **10 new abaya dresses**, makes every AI card open its tool from anywhere on the card, and hardens the 3D Fit Studio. The Cloudflare **Pages + Worker + D1** architecture, owner-only admin, customer-only account page, COD checkout and AI fallback chain are unchanged.

> **24 Dec 2026 follow-up (live):** the side-copy cleanup, new Our Story photo S-1 (`story.webp` 88,620 bytes) and compact AI tool cards are now deployed — see `UPDATE-2026-12-24-FINAL-CLEANUP.md`. Section 0.3 below is the 23 December record; the current Pages deployment is `dc81b7f5`.

## 0.3 "The Luxury Edit" homepage redesign - 23 December 2026 (live 23 Dec; refined 24 Dec — see UPDATE-2026-12-24-FINAL-CLEANUP.md)

The whole first page (`frontend/index.html`) was rebuilt in a **Luxury Editorial** direction — deep forest green, cream paper and antique gold, with a magazine-style serif display face — while every existing feature, ID and script hook stayed intact. Women's (`women.html`) and Men's (`men.html`) collection pages are unchanged because the new styles are scoped to `body.home-luxury`.

### What changed
- **Editorial design system (`frontend/upgrade.css`, appended layer scoped to `body.home-luxury`).** Added **Cormorant Garamond** (400–700, italic) alongside DM Sans and Manrope. Palette tokens: forest `#14372b` / deep `#0b241c`, cream `#f4ede1` / paper `#fbf8f1`, antique gold `#b78a4c` / soft gold `#e2c592`. Eyebrows are tracked uppercase sans with a short gold rule; headings are serif with italic gold emphasis; corners are squared with hairline gold rules and inset frames. Breakpoints at 1180 / 1020 / 900 / 760 / 600 / 560 / 420 px, plus `prefers-reduced-motion` handling for the marquee and hero rise animation.
- **Header + hero.** The announcement bar is now `THE LUXURY EDIT — 2026 / 27 · WOMEN · MEN · ABAYAS · AI STYLIST · 3D FIT STUDIO · CASH ON DELIVERY` (on phones it trims to the edition line so it never clips). Sticky cream header with a serif `online store.` wordmark, uppercase tracked nav with gold underline hover and gold hairline. The hero is a two-column editorial spread: left — `THE FESTIVE ISSUE ✦ VOL. 01 — 2026 / 27` masthead, `YOUR PERSONAL AI FASHION STYLIST`, the serif headline **“Not sure what to wear?”**, the AI stylist prompt form (`#hero-stylist-form`, `#hero-style-prompt`), five suggestion chips and live counters (`#hero-count-men/women/unisex`); right — the paired women/men editorial cards (`.hero-duo`) with gold inset frames, italic index numerals `01` / `02`, serif captions (“The bridal & festive edit” / “Kurtas, suits & easy staples”), the `Does it suit me?` 3D Fit Studio chip and the `Meet your AI stylist` floating note.
- **Gold marquee + dark benefits bar.** A gold gradient marquee ribbon (`THE WOMEN'S EDIT ✦ THE MEN'S EDIT ✦ THE ABAYA EDIT ✦ AI PERSONAL STYLIST ✦ 3D FIT STUDIO ✦ CASH ON DELIVERY ✦ MADE FOR PAKISTAN`) pauses for reduced-motion users, followed by a deep-forest service bar with four gold-ringed benefits (`AI stylist on call`, `3D & photo fit check`, `Cash on Delivery`, `Free delivery over Rs. 7,000`).
- **Occasions lookbook (`#occasions`).** “Dressed for every chapter.” — six editorial cards (`.occasion-grid`, still 6 `data-occasion-open` buttons for women/men) with numbered gold badges `01–06`, deep gradient shades, serif titles and short captions.
- **Collections spread (`#collections`).** “Made for every side of you.” — large full-bleed Women/Men tiles (`edit-women.webp`, `edit-men.webp`) with serif labels, gold arrow buttons and the count/min-price line kept (`#tile-count-women`, `#tile-count-men`). The Abaya Edit promo (`.abaya-promo` → `women.html?type=abayas`) is now a dark forest panel with a gold inset border and three framed abaya photos.
- **Style Studio AI tools (`#ai-tools`).** “Five AI tools. One signature you.” — dark forest section with a 3 + 2 card grid (three across, two wide below) and gold-accented circular icons; the fifth card (`AI Virtual Try-On & 3D Fit Check`) is a champagne-gold highlight. All five cards keep `data-ai-open` and remain clickable anywhere on the card, with the five required titles unchanged.
- **3D Fit Studio band (`#fit-studio`).** “Does this dress suit me?” — light studio backdrop with faint *Fit Studio* watermark, gold-numbered 3-step list, two CTAs and the framed rotated preview cards with the `Excellent match · 92` verdict chip and `3D drag-to-rotate` badge.
- **Outfits ready to wear (`#looks`).** Serif heading with italic gold accent, underline-style tab filters (`#looks-tabs`), and boutique look cards (square frames, deep-forest tags, cream “pieces · On a model” chips, serif look titles and prices) rendered by the existing `#looks-gallery` script.
- **Shop (`#shop`).** Cream boutique background, serif heading “Find your next favourite.”, hairline toolbar, squared-off selects, uppercase filter pills (`#collection-chips`), and 4-column product cards with squared photos, deep-forest `FEATURED` badges, serif product names, and outlined `3D FIT CHECK` / `QUICK VIEW` actions. On phones the grid is a clean 2-column layout with compact quick-shop bars.
- **How it works (`#how-it-works`).** “Dressed in three taps.” — dark forest panel with gold-gradient numbered step cards, gold bullet points and outline trust chips.
- **Our Story + newsletter + footer.** New split `Our Story` spread (“Good clothes. Great days.”) with the statistics `100 curated pieces / 13 abayas / 5 AI tools` and the new bundled editorial photo `story.webp`. Newsletter band: “New drops. Zero styling stress.” with an `Ask the stylist for a look` button (`data-open-help="stylist"`). Footer: deep forest couture sign-off with cream serif `online store.` wordmark, the required tagline `Boys' & girls' style for real life. Designed for your everyday.`, `✦ AI stylist · ◇ Outfit builder · ◎ 3D Fit Studio` and **Designed & developed by Mohsin Raza** — all unchanged.
- **New editorial asset.** `frontend/assets/editorial/story.webp` (960×1200, 83,224 bytes, Pexels photo 40672914; superseded 24 Dec 2026 by S-1, 88,620 bytes, Pexels 34933692 — woman in a golden-yellow traditional outfit, street style) is generated by `scripts/build-editorial-assets.mjs`, which now documents and builds all **five** bundled editorial WebPs locally (no runtime hotlinks).
- **Meta refresh.** Title is now `ONLINE STORE — What to wear? The Luxury Edit for Women & Men`; the description, theme colour and hero image alt text were rewritten to match the new design and photos.

### Live deployment
- **Pages:** the 23 Dec final deployment is `https://e8c07972.online-store-mohsin-2026.pages.dev` (now superseded by the 24 Dec deployment `https://dc81b7f5.online-store-mohsin-2026.pages.dev`); the stable alias `https://online-store-mohsin-2026.pages.dev` serves the redesigned homepage. `index.html` (48,089 bytes) and `upgrade.css` (108,128 bytes) on both the alias and the deployment are byte-identical to the local project, as are `script.js`, `fit-studio.js`, `women.html`, `men.html`, `admin.html`, `hero-women.webp`, `hero-men.webp` and `story.webp`.
- **Worker:** unchanged (`online-store-api`, version `e215614d-4901-412b-b8d8-cab5f6b81c95`); `/api/health` reports `ok: true`, `storeOpen: true`, `checkout: "available"`, `aiTextAvailable: true`, `aiImageAvailable: true`; `/api/products` serves the 100 live styles.

### Verification
- **Automated:** `cd backend && npm.cmd run check && npm.cmd test` → **7/7 suites PASS** (all checks unchanged: 60 API/D1 checks, UI/catalogue smoke, 11 try-on checks, 63 platform checks, upgrade UI static checks, 37 account/AI checks, 209 collection checks).
- **Visual:** headless Chrome screenshots at 1440 px and 390 px of every section (desktop + mobile) reviewed locally and on the live alias; no horizontal overflow, no broken content images (the only empty `<img>` nodes are the Fit Studio upload/AI preview placeholders before a photo is chosen), Cormorant Garamond loads, and the mobile header, announce bar and 2-column product grid render cleanly.
- **Functional smoke (headless Chrome):** all five AI cards open their tool (`AI Smart Search` mode confirmed), Looks tabs filter correctly (Women 3 / All 6), 23 collection chips render, the product `3D FIT CHECK` button opens the Fit Studio modal (product 111), clicking a hero suggestion chip and submitting the hero form both work with the built-in offline fallback reply when the local API is not running.
- **Live admin:** owner login (`mohsinraza88764@gmail.com`) was verified against the live Worker; the live temporary password is shared in chat only and is deliberately **not** written into this ZIP or any doc. Sign in at `https://online-store-mohsin-2026.pages.dev/admin.html` (change the password after signing in).

### Still to come (awaiting owner approval, not included in this ZIP)
- AI Try-On: cutting out the face from the shopper's uploaded photo and mixing/blending it onto the selected dress in the generated result.
- A separate admin page with owner permissions to change everything (content, homepage, catalogue, settings).

## 0.2 Homepage hero photo swap — 23 December 2026 (live, now part of "The Luxury Edit")

The homepage hero photos were replaced with the owner's chosen shots:
- **Women → W1:** bride in a royal blue and gold dupatta with traditional gold jewellery (Pexels photo 8701886) → `frontend/assets/editorial/hero-women.webp`, 680×1020, **82,392 bytes**.
- **Men → M2:** man in a crisp white kurta outdoors (Pexels photo 37045884) → `frontend/assets/editorial/hero-men.webp`, 680×1020, **52,954 bytes**.
- Both are cropped and encoded locally by `scripts/build-editorial-assets.mjs` (sources documented at the top of the script; Pexels license — free to use, bundled so the storefront never hotlinks remote images). The hero `alt` text was rewritten to describe the new photos.
- First deployed to `https://a3f5632a.online-store-mohsin-2026.pages.dev` and then carried into the final Luxury Editorial deployment `https://e8c07972.online-store-mohsin-2026.pages.dev` (alias `https://online-store-mohsin-2026.pages.dev`); live files byte-match the local project.

## 0.1 Homepage Women + Men paired hero layout — 23 December 2026 (earlier round; layout kept, photos and styling superseded by 0.2 / 0.3)

The homepage hero now shows **both collections side by side** with new editorial photography, and the collections section uses richer editorial images.

### What changed
- **Paired hero (`frontend/index.html`, `frontend/upgrade.css`).** The right side of the hero is now `.hero-duo` with two tall, clickable editorial cards: **For Her · The Women's Edit** (`assets/editorial/hero-women.webp`) linking to `women.html`, and **For Him · The Men's Edit** (`assets/editorial/hero-men.webp`) linking to `men.html`. The AI stylist form, suggestion chips, counters, Fit Studio chip (`data-fit-open="11"`) and floating AI note all stay on the hero. Copy now leads with "women's and men's collections".
- **New local editorial photos (`frontend/assets/editorial/`).** `hero-women.webp` (680×1020), `hero-men.webp` (680×1020), `edit-women.webp` (1200×705) and `edit-men.webp` (1200×705) are optimized WebP files built by `scripts/build-editorial-assets.mjs` from free-to-use Pexels source photos (sources documented in the script). Nothing is hotlinked at runtime and no existing catalogue image was removed or renamed.
- **Richer collection tiles.** The Women's and Men's `#collections` tiles now use `edit-women.webp` (teal traditional outfit with lantern) and `edit-men.webp` (pale green kurta in a garden), keeping the existing labels, counts and links. On phones the tiles stack full-width instead of squeezing two small cards side by side.
- **Mobile polish.** The hero labels sit above the bottom edge, and the AI Style Finder button becomes a compact round bubble on phones so it no longer covers card labels or tile text.

### Deployment (live)
- **Pages:** deployed 6 updated files — new deployment `https://67d407c1.online-store-mohsin-2026.pages.dev`; the stable alias `https://online-store-mohsin-2026.pages.dev` serves the new homepage.
- **Worker:** unchanged this round (`online-store-api`, version `e215614d-4901-412b-b8d8-cab5f6b81c95`).

### Verification
- **Automated:** `cd backend && npm.cmd run check && npm.cmd test` → **7/7 suites PASS**.
- **Visual:** headless Chrome screenshots at 1440px and 390px confirm the paired hero cards, full labels, stacked mobile tiles and the compact mobile AI button; no broken images. Screenshots saved under `%TEMP%\opencode\shots` (`final-home-top.png`, `final-hero-visual.png`, `final-collections.png`, `final-m-hero-visual.png`, `final-m-collections.png`).
- **Live admin:** owner login (`mohsinraza88764@gmail.com`) verified against the live Worker with a freshly generated temporary password; the temporary password was shared directly with the owner in chat and is deliberately **not** stored in this ZIP or docs.

## 0. AI photo preview hotfix — 23 December 2026 (live)

The 3D Fit Studio AI tab and the product photo-preview modal failed with **“Preview not created — The AI could not create this preview right now…”** for some photos. This hotfix removes that dead-end:

### Why it happened
- **Unreadable / mislabeled photos were uploaded.** Phone photos renamed to `.jpg` (for example HEIC bytes) or damaged JPEGs were passed to the model, which rejected them with `3030: Invalid input image[1]: unable to decode image file`. If the browser could not decode the image, `osDownscaleImage` in `frontend/script.js` returned the **raw original** instead of stopping.
- **The production `FASHN_API_KEY` secret was invalid** (`401 Unauthorized: Invalid token`), so every request first made a failing FASHN call and logged an error before falling back.
- **No retry or cheap fallback model.** A transient Workers AI capacity error immediately became a generic `502`, shown in Fit Studio as “Preview not created”. The default FLUX.2 [klein] **9B** model was also expensive.
- **Workers AI free daily quota.** The 10,000-neuron/day free allocation was used up during live testing (`4006: daily free allocation`); without handling, that also surfaced as the generic error.

### What changed
- **Strict photo preparation (`frontend/script.js`).** `osDownscaleImage` now rejects unreadable/degenerate images (wrong format, decode error, zero size, canvas failure) by resolving `''` — the raw original is **never** sent. `runTryOnRequest` stops with *“That photo could not be read as a clear JPG, PNG or WebP image…”*, and the file picker shows an immediate clear message and keeps the start button disabled. FASHN is no longer called for decode/validation failures, and `ai_decode`/400 responses are shown as clear messages instead of being hidden.
- **Friendly resilience + honest on-device fallback.** When the AI service is unavailable (daily free limit reached, provider busy, network error), both the Fit Studio AI tab and the photo-preview modal now build an **on-device style board** (shopper photo + selected piece) and label it clearly as *“Style board preview (on-device)… not an AI try-on”*. The error box is hidden, the image is shown, and the button becomes *“Try AI photo preview again”*. Fit Studio copy/caption/alt text were updated (`frontend/fit-studio.js`, `frontend/index.html`).
- **Try-on picker uses the real capability.** `renderTryonPicker` treats `aiImageAvailable` / `tryOnEngine === 'workers-ai'` as ready, so removing the FASHN secret does not downgrade the picker message.
- **Worker photo validation + resilience (`backend/worker.mjs`).**
  - Real magic-byte sniffing (JPEG `FF D8 FF`, PNG signature, `RIFF…WEBP`) for the shopper photo (min 128 bytes); unreadable/mislabeled photos return **400** *“That photo could not be read clearly. Please choose a different, well-lit JPG, PNG or WebP photo.”* before any AI call.
  - A corrupt optional client `productImage` is ignored and the Worker fetches the product's own bundled image instead.
  - Workers AI requests use matching filenames/content types and **retry once** after 450 ms on the requested model; if it still fails, the cheaper **`@cf/black-forest-labs/flux-2-klein-4b`** fallback is tried.
  - Clear JSON errors with `code`: decode → `400 ai_decode`; free daily limit → `503 ai_quota`; provider busy → `503 ai_busy` (both mention the on-device style board).
- **Cheaper default model.** `AI_IMAGE_MODEL` in `backend/wrangler.toml` and `AI_IMAGE_DEFAULT` in the Worker are now **`@cf/black-forest-labs/flux-2-klein-4b`** (~10× fewer Neurons than 9B, same multi-reference editing API). Owners on a Workers Paid plan can set `AI_IMAGE_MODEL` back to `flux-2-klein-9b`.
- **Invalid FASHN secret removed.** `FASHN_API_KEY` was deleted from the production Worker (`wrangler secret delete FASHN_API_KEY`). Remaining production secrets: `AUTH_SECRET`, `SETUP_KEY`. FASHN remains optional: if a valid key is added later, it is tried first and Workers AI is still the automatic fallback.

### Deployment (live)
- **Worker:** deployed `online-store-api` version `e215614d-4901-412b-b8d8-cab5f6b81c95` at `https://online-store-api.loveyourshopping.workers.dev`; `/api/health` reports `assistantMode: "workers-ai"`, `tryOnEngine: "workers-ai"`, `aiImageAvailable: true`.
- **Pages:** deployed 3 updated files (`index.html`, `script.js`, `fit-studio.js`) — new deployment `https://d324ee4b.online-store-mohsin-2026.pages.dev`; the stable alias `https://online-store-mohsin-2026.pages.dev` serves the same files (byte-identical to the local project).

### Verification
- **Automated:** `cd backend && npm.cmd run check && npm.cmd test` → **7/7 suites PASS** (`tests/tryon-smoke.mjs` now 11 scenarios including mislabeled/corrupt photo rejection; `tests/account-ai-smoke.mjs` now 37 checks including decode → 400, transient retry, 4B fallback, quota → 503, corrupt product image fallback, style-board fallback + fail-closed downscale assertions).
- **Live API checks (8/8):** served `script.js` / `fit-studio.js` / `index.html` on alias + new deployment match the local files; `/api/config` shows Workers AI image capability; a corrupt/mislabeled JPG returns `400` with the clear “could not be read clearly” message in ~70 ms; a valid photo returns a handled `503 ai_quota` (no unhandled 5xx) with the on-device style-board message; CORS allows the Pages alias.
- **Live browser checks (headless Chrome, 8/8):** Fit Studio AI tab with a valid photo shows a 960×600 preview (currently the labelled on-device style board) with the error box hidden, zero page exceptions; Fit Studio rejects a corrupt `.jpg` with *“That image could not be read…”*; the photo-preview modal rejects a corrupt `#tryon-photo` before any upload and shows the style board for a valid photo; no unexpected API errors.
- **Current quota note (23 Dec 2026, ~09:20 PKT):** the Workers AI free daily allocation (10,000 neurons) is exhausted until **00:00 UTC (05:00 PKT)**. Until then valid photos get the instant on-device style board instead of a live AI preview; after the reset the 4B model creates real AI previews again. For constant heavy use, add a Workers Paid plan or set `AI_IMAGE_MODEL` as desired.

## 1. What is new on the storefront

| Page | What you get |
|---|---|
| **`/women` (`women.html`)** | Editorial hero *“Grace in every thread.”* with a 3-frame collage of new abayas, live counters (`13 Abayas`, `40 Styles`), benefit strip, **Abayas first** filter pills, search + sort, 12-per-page load more, quick-view modal, wishlist, bag drawer and an AI band. |
| **`/men` (`men.html`)** | Deep-forest editorial hero *“Sharp. Easy. Always you.”*, festive/tailoring/denim collage, `50 Styles`, 11 category pills (Kurtas, Shalwar kameez, Suits, Waistcoats, Shirts …), same search/sort/quick-view/wishlist/bag flow. |
| **Homepage links** | Nav **Women / Men / Abayas**, the Women & Men category tiles, the footer Shop column and a new **Abaya Edit** spotlight all open the new pages. Tile counts now read `40 pieces · from Rs. 2,490` for Women and `50 pieces · from Rs. 2,290` for Men. |
| **Footer & How it works** | Unchanged from the previous round: `Boys' & girls' style for real life. Designed for your everyday.`, `✦ AI stylist · ◇ Outfit builder · ◎ 3D Fit Studio`, and **Designed & developed by Mohsin Raza**. The removed “I have nothing to wear…” line stays absent. |

### How the collection pages work
- `frontend/collection.css` — editorial heroes (cream/blush for Women, deep forest for Men), collage frames and floating badges, 4-item benefit strip, pills, card polish, AI band and mobile layouts.
- `frontend/collection.js` — one shared controller driven by `<body data-collection="women|men">`:
  - Loads the live catalogue from `/api/products` + `/api/config` (retries once, per-request timeout, keeps live products even if `/api/config` is slow) and falls back to `/catalog.json` preview only if the catalogue itself cannot be reached.
  - URL aware: `?type=abayas` (or any subcategory) and `?q=` preselect filters; filters/sort stay in sync with the address bar.
  - Shared bag and wishlist (`localStorage` keys `os-cart` / `os-wishlist`, same as the homepage).
  - Quick view: size + colour selection, add to bag, **3D Fit Studio** (saves `os-fit-open` and opens the homepage 3D studio on that exact product), **Ask the AI stylist** (saves `os-stylist-ask`, opens the stylist and sends the question).
  - Checkout hands off to `index.html#checkout`, which opens the real checkout modal with the shared bag.
  - Search overlay, mobile menu, scrim, `Esc` to close panels and toast feedback.
- The homepage script now consumes `os-fit-open`, `os-stylist-ask` and the `#checkout`, `#track`, `#wishlist`, `#account` deep links; `#account` redirects admins to `admin.html` and customers to `account.html`.

## 2. Ten new abaya dresses (IDs 103–112)

Catalogue totals are now **100 live products**: **50 men / 40 women / 10 unisex** (12 old duplicates remain archived). Abayas total **13 live** (3 original + 10 new).

| ID | Name | Price | Colours | Sizes | Image |
|---|---|---|---|---|---|
| 103 | Noor Emerald Gold-Embroidered Abaya | Rs. 7,490 (was Rs. 8,990) | Emerald, Gold, Deep Green | S–XXL | `/assets/catalog/abaya-01.webp` |
| 104 | Dusty Rose Pearl-Cuff Abaya | Rs. 6,990 (was Rs. 8,290) | Rose, Blush | XS–XL | `/assets/catalog/abaya-02.webp` |
| 105 | Ivory Grace Gold-Trim Abaya | Rs. 7,990 (was Rs. 9,490) | Ivory, Cream, Gold | S–XXL | `/assets/catalog/abaya-03.webp` |
| 106 | Midnight Navy Gold-Trim Abaya | Rs. 8,490 (was Rs. 9,990) | Navy, Midnight, Gold | S–XXL | `/assets/catalog/abaya-04.webp` |
| 107 | Sage Whisper Everyday Abaya | Rs. 5,990 (was Rs. 6,990) | Sage, Mint | S–XXL | `/assets/catalog/abaya-05.webp` |
| 108 | Mocha Taupe Embroidered Abaya | Rs. 6,490 (was Rs. 7,690) | Taupe, Cocoa | XS–XL | `/assets/catalog/abaya-06.webp` |
| 109 | Lilac Bloom Silver-Embroidered Abaya | Rs. 7,290 (was Rs. 8,590) | Lilac, Lavender | XS–XL | `/assets/catalog/abaya-07.webp` |
| 110 | Jet Black Crystal-Trim Occasion Abaya | Rs. 8,990 (was Rs. 10,490) | Black | S–XXL | `/assets/catalog/abaya-08.webp` |
| 111 | Wine Velvet-Cuff Occasion Abaya | Rs. 9,490 (was Rs. 11,490) | Wine, Maroon, Gold | S–XL | `/assets/catalog/abaya-09.webp` |
| 112 | Sand Dune Everyday Abaya | Rs. 5,490 (was Rs. 6,490) | Sand, Beige, Stone | S–XXL | `/assets/catalog/abaya-10.webp` |

- Images: 10 bundled WebP files (420×470) in `frontend/assets/catalog/`, created with `scripts/generate-abaya-images.mjs` from the bundled studio photographs (flip + neutral-pixel recolour), so they work offline and on Pages.
- Catalogue: `frontend/catalog.json` (offline preview) now has 100 products.
- Database: `backend/sql/seed.sql` includes the 10 rows, and the additive, idempotent migration `backend/sql/migrations/2026-12-23-abaya-collection.sql` inserts IDs 103–112 with `INSERT OR IGNORE` and records the marker `2026-12-23-abaya-collection`. It contains no `DROP`, `DELETE`, `UPDATE` or `ALTER`.
- `START-LOCAL-SERVER.ps1` applies the new migration automatically; `backend/package.json` gained `db:abayas:remote`, and `db:migrate:local` / `db:migrate:remote` now include the abaya migration.

## 3. AI Studio + 3D Fit Studio fixes

- **Whole AI cards are clickable.** Every homepage `.ai-feature` card now has `data-ai-open="stylist|look|search|help|fit"`. Clicking anywhere on the card (not just the small underlined link) opens that tool: AI Personal Stylist panel, Outfit Builder modal, AI Smart Search, Shopping Assistant, or the 3D Fit Studio. Hover shows a ↗ affordance.
- **“Not configured” never appears.** Engine status still comes from the live Worker (Gemini → Workers AI → built-in stylist; FASHN → Workers AI FLUX.2 klein → 3D Fit Studio).
- **3D Fit Studio loading state.** `#fit-3d-loading` with a spinner overlays the stage while Three.js initialises and hides when the first render succeeds or when the image fallback is used. The WebGL fallback image remains.
- **Bug fixed — invisible closed modal was blocking clicks.** While closed, the Fit Studio's 3D canvas could still receive pointer events over the homepage, swallowing clicks on AI cards. `upgrade.css` now forces `pointer-events:none` on closed modals and all their children until `.is-open`; the 3D studio, card clicks and product interactions all work.
- **More resilient collection loading.** API requests retry once with a timeout; a failed config call no longer downgrades live products to preview mode.
- **Mobile polish.** Product badges are readable white-on-green pills, hero stats become a tidy 2×2 grid, and the announcement bar is a single-line ticker with ellipsis instead of wrapping awkwardly.

## 4. Verification

### Automated tests (`cd backend && npm.cmd run check && npm.cmd test`)
- `npm run check` — syntax check passes for `worker.mjs`, `script.js`, `admin.js`, `fit-studio.js`, `account.js`, `collection.js`, `serve-frontend.mjs`, `pbkdf2.mjs`.
- **7 suites pass:**
  - `tests/smoke.mjs` — 60 API/D1 checks; **100 live products (50 men, 40 women incl. 13 abayas, 10 unisex)**; 10 new abayas IDs 103–112; owner auth; COD; stock; outfit builder; tracking.
  - `tests/ui-smoke.mjs` — 100 catalogue entries, all images exist, 5 AI cards, no mojibake, owner-only admin checks.
  - `tests/tryon-smoke.mjs` — 11 try-on scenarios (includes corrupt/mislabeled photo rejection).
  - `tests/platform-smoke.mjs` — 63 checks including idempotent abaya migration (re-run 3×, no duplicates, 13 abayas, marker row).
  - `tests/upgrade-ui-smoke.mjs` and `tests/account-ai-smoke.mjs` (37 checks after the AI preview hotfix) — homepage/Fit Studio/admin dashboard; customer-only orders, tracking IDs, AI statuses; Workers AI retry/fallback/quota and on-device style-board fallback.
  - `tests/collections-smoke.mjs` — **209 new checks**: Men/Women pages, counts, all 10 abaya images, additive migration, launcher, `collection.js` handoffs, clickable AI cards, 3D loading/fallback, modal guard, footer credit, no forbidden wording.

### Real-browser E2E (headless Chrome via CDP, local site)
- `women.html?type=abayas` loads 40 women from the live local D1 Worker, preselects **Abayas (13)**, first 12 cards, load more → 13 abayas, correct names/images.
- Quick view opens, size/colour selectable, add to bag stores a line, cart drawer + count + subtotal update, qty + works, wishlist heart + drawer work, search “abaya” finds 13, price ascending/descending sort verified, all 40 women load.
- Men page loads 50 styles / 12 first cards, shared bag count carries over, Kurta pill filters 6 kurtas, add-to-bag creates a second line, checkout button navigates to `/index.html#checkout` and opens the checkout modal with 2 items.
- Clicking anywhere on each of the 5 AI cards opens the matching panel; 3D Fit Studio renders the garment; 3D pending-fit handoff from a collection card opens the studio on the clicked abaya; loading overlay hides; no JS exceptions, no console errors, no failed requests.
- Mobile 390px: no horizontal overflow on Women or Men, mobile menu opens, 2-column grid, readable badges.

### Live deployment
- **Production D1:** `2026-12-23-abaya-collection.sql` applied; verified `live=100, men=50, women=40, unisex=10, abayas=13, new_abayas=10, marker=1`.
- **Live API:** `https://online-store-api.loveyourshopping.workers.dev/api/products` → `total: 100`, 13 abayas, new IDs 103–112 present.
- **Live Pages:** deployed to `https://online-store-mohsin-2026.pages.dev` (latest deployment after the AI preview hotfix: `https://d324ee4b.online-store-mohsin-2026.pages.dev`; earlier 3D/abaya round deployment was `https://6bd26156.online-store-mohsin-2026.pages.dev`). `/`, `/women`, `/men`, `/account`, `/admin`, `/collection.css`, `/collection.js`, `/catalog.json` and `/assets/catalog/abaya-01.webp … abaya-10.webp` serve correctly (abaya images `200 image/webp`).
- **Live browser check:**
  - `/women?type=abayas` → live catalogue (not preview), 40 women, Abayas 13 preselected, 13 abaya cards rendered after load more with real images.
  - Quick view for *Noor Emerald Gold-Embroidered Abaya* (Rs. 7,490, sizes S–XXL, 3 colours), add to bag updates cart to 1 item / Rs. 7,490, wishlist saves.
  - 3D Fit Studio handoff from the abaya card opens the homepage studio with `fitProductId: 103`, `fit3d.ready: true`, garment key `103|Emerald`, canvas only visible when open.
  - All 5 whole-card AI clicks open the right tool; the AI stylist replies in Roman Urdu from **Cloudflare Workers AI** (`✦ Cloudflare Workers AI · catalogue-grounded`) with 4 grounded product picks.
  - `/men` → live 50 styles, 12 first cards. Homepage → 100 products and 100 cards, Women/Men tiles + Abaya Edit promo present.
  - Mobile home/women: no horizontal overflow.

## 5. Files touched this round

- New: `frontend/women.html`, `frontend/men.html`, `frontend/collection.css`, `frontend/collection.js`, `tests/collections-smoke.mjs`, `scripts/generate-abaya-images.mjs`, `frontend/assets/catalog/abaya-01.webp … abaya-10.webp`, `backend/sql/migrations/2026-12-23-abaya-collection.sql`, this document.
- Updated: `frontend/index.html`, `frontend/script.js`, `frontend/fit-studio.js`, `frontend/upgrade.css`, `frontend/catalog.json`, `backend/sql/seed.sql`, `backend/package.json`, `START-LOCAL-SERVER.ps1`, `tests/smoke.mjs`, `tests/ui-smoke.mjs`, `tests/platform-smoke.mjs`, `README.md`, `SETUP-GUIDE.md`.
- AI photo preview hotfix (section 0): `backend/worker.mjs`, `backend/wrangler.toml`, `frontend/script.js`, `frontend/fit-studio.js`, `frontend/index.html`, `tests/tryon-smoke.mjs`, `tests/account-ai-smoke.mjs`, `README.md`, `SETUP-GUIDE.md`, `UPDATE-2026-12-23-AI-ACCOUNTS.md` (note), this document.
