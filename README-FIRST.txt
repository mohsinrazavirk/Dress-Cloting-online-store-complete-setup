ONLINE STORE - COMPLETE FRONTEND + BACKEND PACKAGE
=================================================

CURRENT STATUS (24 December 2026) - LIVE & VERIFIED
1. Live storefront: https://online-store-mohsin-2026.pages.dev
   Current Pages deployment: https://dc81b7f5.online-store-mohsin-2026.pages.dev
   Live API (Worker): https://online-store-api.loveyourshopping.workers.dev
2. This package is already deployed: 100 live products (50 men / 40 women incl.
   13 abayas / 10 unisex), COD checkout live, customer account page, owner-only
   admin panel, AI stylist (Workers AI + built-in smart fallback) and on-device
   3D Fit Studio / Style Board fallback. Cards are OFF (COD only).
3. Latest round (24 Dec 2026): side-English cleanup (clean hero cards + section
   side paragraphs removed), new Our Story photo S-1 (story.webp 960x1200,
   88,620 bytes, Pexels 34933692) and compact AI tool cards
   (upgrade.css - cards ~224px instead of 304px). Tests 7/7 PASS.
   Full detail: UPDATE-2026-12-24-FINAL-CLEANUP.md
4. No private API keys, no live admin password and no .dev.vars are included in
   this ZIP. The live admin password is shared in chat only - change it after
   signing in. The local-only testing password is in SETUP-GUIDE.md.

WHAT IS INCLUDED
- frontend/  - Cloudflare Pages storefront (index, women, men, account, admin)
               + bundled WebP photos, CSS, JS, config.js, offline catalog.json
- backend/   - Cloudflare Worker API (worker.mjs), wrangler.toml, D1 SQL
               schema/seed/migrations, package.json (check / test / deploy)
- scripts/   - build-editorial-assets.mjs, generate-abaya-images.mjs,
               pbkdf2.mjs, serve-frontend.mjs
- tests/     - 7 automated suites (run from backend: npm.cmd run check && npm.cmd test)
- SETUP-GUIDE.md, README.md, UPDATE-2026-12-24-FINAL-CLEANUP.md and earlier
  update notes - full setup, usage, deploy steps and changelog.
- START-SERVER.bat / START-LOCAL-SERVER.ps1 / STOP-LOCAL-SERVER.ps1 - local
  one-click launcher (API on :8787, storefront on http://127.0.0.1:8000).

STILL PENDING
- Hero / Collections replacement photos: waiting for the owner's 4 option codes
  (H-W*, H-M*, C-W*, C-M*) - option sheets in Downloads\ONLINE_STORE_PHOTO_OPTIONS.
- AI Try-On face cut-out & mix feature (approved, not started yet).
- Separate owner-permissions admin page (later step).

LEGACY NOTES BELOW ARE KEPT ONLY FOR HISTORY - see SETUP-GUIDE.md and
UPDATE-2026-12-24-FINAL-CLEANUP.md for the current, deployed state.
