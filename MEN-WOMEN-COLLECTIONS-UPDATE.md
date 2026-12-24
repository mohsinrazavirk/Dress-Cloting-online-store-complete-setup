# Men & Women Collections Update

## Added
- 4 additional men's products: embroidered kurta, black shalwar kameez, waistcoat occasion set, charcoal formal suit.
- 4 additional women's products: embroidered lawn suit, party maxi, embroidered kurti, occasion abaya.
- Catalogue now contains 86 sample products: 42 men, 42 women, 2 unisex.
- Added one-tap clothing-type chips which automatically adapt to Shop all / Men / Women.
- The existing product detail, size, colour, wishlist, cart, AI stylist and owner admin product workflows are reused.

## Important
These are sample catalogue entries and indicative prices/stock, not verified live inventory. Replace product photos, prices, sizes, colours and stock with actual store information before opening checkout.

## Existing D1 database
A safe additive migration is provided at `backend/sql/migrations/2026-12-19-add-men-women-collections.sql`. It inserts only IDs 79–86 using `INSERT OR IGNORE`; it does not delete or overwrite existing products or orders. Back up the D1 database first and check for ID conflicts before applying.

## Apply to existing Cloudflare D1
1. In the project `backend` folder, take a D1 backup first.
2. Confirm the configured D1 database name/ID in `wrangler.toml` is the store database.
3. Check that IDs 79–86 are not already used by real products.
4. Run: `npx wrangler d1 execute online-store-db --remote --file=sql/migrations/2026-12-19-add-men-women-collections.sql`
5. Deploy the updated Worker and Pages frontend, then verify `/api/products` reports 86 products.

Do not run this migration if the IDs conflict; update the migration IDs first. Do not enable checkout until sample prices, stock, images, shipping and returns are verified.
