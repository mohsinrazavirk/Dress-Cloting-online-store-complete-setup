# ONLINE STORE — FRONTEND/BACKEND FREE DEPLOY (Windows)

## Current state

The project code has been separated and locally tested. **The owner has supplied a live Cloudflare Pages frontend URL.** The Worker and D1 state still require verification in the owner’s Cloudflare account; actual deployment URLs must be copied from Cloudflare, never guessed.

| Folder | Host | Purpose |
| --- | --- | --- |
| `frontend/` | **Cloudflare Pages** | Storefront HTML, CSS, JS and 32 bundled images. Public URL ends in `.pages.dev`. |
| `backend/` | **Cloudflare Workers** | API, customer authentication, order creation and owner admin. Public URL ends in `.workers.dev`. |
| `backend/sql/` | **Cloudflare D1** | Persistent SQL tables: products, users, carts, orders and order_items. Not a public web URL. |

This setup uses Cloudflare's free tiers within their usage limits. No custom `.com` or `.pk` domain is included. The 86 product records and garment photos are samples and **cannot be treated as real inventory without your verification**. Cash on Delivery checkout is implemented but production orders start OFF. Card payments are not active.

## Step 0 — Cloudflare login (one account, both hosting paths)

1. Register or login at <https://dash.cloudflare.com/sign-up> with your own email.
2. On Windows, install Node.js 22+ from <https://nodejs.org/> if needed.
3. Open **PowerShell in the extracted root folder** and run:

```powershell
npm install -g wrangler
wrangler login
wrangler whoami
```

The browser approval is required. Never post passwords, API tokens, authentication setup keys or full private screenshots to anyone.

## Step 1 — Verify the existing D1 database (do not overwrite live data)

The project ZIP already contains a `database_id` in `backend/wrangler.toml`. First confirm that this is the database in the Cloudflare account that owns the live store:

```powershell
cd backend
wrangler d1 list
```

- If `online-store-db` appears and its ID matches `database_id`, keep it. Do not create another database.
- If it does not appear, stop and check that `wrangler whoami` is logged into the correct Cloudflare account. Do not replace the ID until the account owner confirms which database holds the live store data.
- Only if this is definitely a brand-new store with no customer/order data, create a database with `wrangler d1 create online-store-db`, then copy the returned ID into `backend/wrangler.toml`.

Apply the idempotent schema to the confirmed existing database to add any missing tables (including owner-managed store settings). Do not run this against a different account/database. For a brand-new empty database only, also seed the sample catalogue:

```powershell
wrangler d1 execute online-store-db --remote --file=sql/schema.sql --yes
wrangler d1 execute online-store-db --remote --file=sql/seed.sql --yes
```

The seed contains 86 SAMPLE products and uses INSERT OR IGNORE. If this database already contains products or orders, do not run the seed unless you have confirmed the sample IDs are not in use. Do not present sample stock/prices as real inventory. Never delete or recreate a database that may contain real orders.

## Step 2 — Backend deployment (Cloudflare Workers)

While inside `backend/`, set a **fresh random password-signing key** using `wrangler secret put AUTH_SECRET`. It must be at least 32 characters and must NEVER appear in frontend code or on GitHub. One example method to generate a fresh key in PowerShell:

```powershell
$bytes = New-Object byte[] 48
$rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
$rng.GetBytes($bytes)
$rng.Dispose()
[Convert]::ToBase64String($bytes)
```

Copy the generated secret securely. Then run and paste it at the prompt:

```powershell
wrangler secret put AUTH_SECRET
wrangler deploy
```

**COPY THE ACTUAL URL** reported by Wrangler (usually `https://online-store-api.<your-subdomain>.workers.dev`). Check:

```powershell
# Replace with your REAL Worker URL:
Invoke-RestMethod "https://REPLACE-WITH-YOUR-WORKER.workers.dev/api/health"
```

The Worker config now allows the currently supplied Pages deployment hostname and the stable Pages project hostname. If you later change the Pages project domain, update `FRONTEND_ORIGINS` to include the exact production origin and redeploy the Worker.

## Step 3 — Frontend deployment (Cloudflare Pages)

Open a NEW PowerShell window in the project **root folder**, not `backend/`. Run:

```powershell
powershell -ExecutionPolicy Bypass -File .\SET-FRONTEND-API-WINDOWS.ps1
```

It asks for the **actual Worker URL**, then updates `frontend/config.js` automatically. Check `frontend/config.js` does NOT contain `REPLACE-WITH` or `127.0.0.1`.

Choose a unique project name. The example below may already be taken—change it if Cloudflare says so:

```powershell
wrangler pages project create online-store-your-unique-name
wrangler pages deploy ./frontend --project-name online-store-your-unique-name
```

**COPY THE REAL PAGES URL** Wrangler reports. The store is now publicly viewable, though checkout remains OFF until you supply verified products, stock and store policies.

## Step 4 — Connect Pages to Worker (CORS setting)

If you change your Pages domain, update `FRONTEND_ORIGIN` and the comma-separated `FRONTEND_ORIGINS` list in `backend/wrangler.toml` with exact HTTPS origins (scheme + hostname only; no trailing `/` or path). Keep the currently supplied deployment origin until the new domain is live. Redeploy backend:

```powershell
cd backend
wrangler deploy
```

Test backend and storefront in an ordinary browser (not only from localhost). From project root you can then run:

```powershell
powershell -ExecutionPolicy Bypass -File .\VERIFY-LIVE-WINDOWS.ps1
```

Enter the **real** frontend and backend URLs when prompted; the script checks HTTP status and product catalog.

## Step 5 — Owner-only admin setup

Inside `backend/` run `wrangler secret put SETUP_KEY`. Generate a **different strong random key** of 32+ characters using the PowerShell commands above. Do not share it. Then create the ONE owner account:

```powershell
$worker = Read-Host 'Enter your actual Worker URL (https://...workers.dev)'
$setupKey = Read-Host 'Your one-time SETUP_KEY'
$ownerEmail = Read-Host 'Your private owner email'
$ownerName = Read-Host 'Owner name'
$ownerPasswordSecure = Read-Host 'New owner password (12+ characters)' -AsSecureString
$ownerPassword = [System.Net.NetworkCredential]::new('', $ownerPasswordSecure).Password
$payload = @{name=$ownerName;email=$ownerEmail;password=$ownerPassword} | ConvertTo-Json
Invoke-RestMethod -Method Post -Uri "$($worker.TrimEnd('/'))/api/admin/bootstrap" -Headers @{'X-Setup-Key'=$setupKey} -ContentType 'application/json' -Body $payload
Remove-Variable ownerPassword, ownerPasswordSecure, setupKey, payload
```

**Immediately remove the temporary setup key** from the deployed Worker (while in `backend/`):

```powershell
wrangler secret delete SETUP_KEY
```

Owner dashboard is at YOUR PAGES URL + `/admin.html`. Visitors can see the login page, but the API only returns orders to the authorized admin account. Registered customers cannot be admins. Protect the account with a strong, unique password and keep CSV order exports private.

## Step 6 — Owner-managed store settings and real checkout, customer orders

The owner dashboard now has a **Store settings** tab for the flat delivery charge, free-delivery threshold, and the store-open switch. These settings are protected by the same owner-only backend authorization as product and order management. The store-open switch alone cannot open checkout: `STORE_READY` must also be explicitly changed to `true` in the Worker configuration after the owner verifies real inventory, stock, merchant contact, delivery and return/exchange policies. Card payments remain unavailable until a supported payment provider is integrated and tested.



Do NOT switch production checkout on while products are samples. Add real clothing inventory/photos/prices, verified merchant contact, delivery and returns/exchange policies and suitable shipping capability first. Only then change `STORE_READY = "true"` in `backend/wrangler.toml`, redeploy Worker, and perform a controlled real test. Customer orders are stored in D1 (`orders` and `order_items`) and are visible to owner in `/admin.html`.

**Payment security:** only COD is wired on this free-worker version. Do not claim or try real card collection until a properly approved, tested payment provider is integrated. `GEMINI_API_KEY` is optional, set using `wrangler secret put GEMINI_API_KEY`, and must remain server-side.

## Important URLs after deployment

- Frontend: URL printed by `wrangler pages deploy` (**real**, do not guess).
- Backend: URL printed by `wrangler deploy` (**real**, do not guess).
- Admin: `<actual frontend URL>/admin.html`.
- API health: `<actual backend URL>/api/health`.
- SQL D1: no public web URL, managed in Cloudflare dashboard.

Official docs: https://developers.cloudflare.com/pages/get-started/direct-upload/ and https://developers.cloudflare.com/d1/get-started/


## Step 7 — AI Personal Stylist (optional Gemini activation)

The Smart Style Finder works without a Gemini key. It understands English/Roman Urdu requests and matches the D1 catalogue by category, item type, budget, occasion, colour, size and available stock. It returns clickable product recommendations. The last few chat turns are kept in browser memory only.

To enable generative Gemini replies as well:

1. Open [Google AI Studio API keys](https://aistudio.google.com/api-keys) and create/copy a key.
2. In PowerShell, from `backend/`, run `wrangler secret put GEMINI_API_KEY` and paste the key at the prompt.
3. Run `wrangler deploy`.
4. Open the public store, open **AI Style Finder**, and confirm the status says `Gemini AI active · catalogue matching`.

The key is stored as a Cloudflare Worker secret and is never included in frontend JavaScript. The default model is set in `backend/wrangler.toml` as `GEMINI_MODEL = "gemini-3.8-flash"`; change it if your Google AI Studio project does not have access to that model. Gemini API limits/charges depend on your Google account and selected plan.


## Step 7 — AI Personal Stylist (optional Gemini activation)

The Smart Style Finder works without a Gemini key. It understands English/Roman Urdu requests and matches the D1 catalogue by category, item type, budget, occasion, colour, size and available stock. It returns clickable product recommendations. The last few chat turns are kept in browser memory only.

To enable generative Gemini replies as well:

1. Open [Google AI Studio API keys](https://aistudio.google.com/api-keys) and create/copy a key.
2. In PowerShell, from `backend/`, run `wrangler secret put GEMINI_API_KEY` and paste the key at the prompt.
3. Run `wrangler deploy`.
4. Open the public store, open **AI Style Finder**, and confirm the source label after a reply says `Gemini AI · catalogue-grounded`.

The key is stored as a Cloudflare Worker secret and is never included in frontend JavaScript. The default model is set in `backend/wrangler.toml` as `GEMINI_MODEL = "gemini-3.8-flash"`; change it if your Google AI Studio project does not have access to that model. Gemini API limits/charges depend on your Google account and selected plan.
