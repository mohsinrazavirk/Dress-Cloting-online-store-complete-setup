# ONLINE STORE — Fix: `D1 database binding missing`

## What the error means

The deployed Cloudflare Worker is running, but it cannot see a D1 database binding named `DB`. The API source reads `env.DB`; the binding variable name is case-sensitive and must be exactly `DB`.

The supplied `backend/wrangler.toml` declares:

```toml
[[d1_databases]]
binding = "DB"
database_name = "online-store-db"
database_id = "REPLACE_WITH_D1_DATABASE_ID"
```

The placeholder must be replaced with the real UUID of the D1 database in the same Cloudflare account that owns the Worker.

## Recommended fix (Wrangler CLI)

1. Extract this ZIP to a new folder.
2. Open PowerShell in that extracted folder.
3. Run:

```powershell
npm install -g wrangler
wrangler login
wrangler whoami
cd backend
wrangler d1 list
```

4. Find the row named `online-store-db`. Copy its `database_id` UUID.
5. Go back to the project root and run:

```powershell
cd ..
powershell -ExecutionPolicy Bypass -File .\FIX-D1-BINDING.ps1
```

6. Paste the UUID when prompted. The script backs up `backend/wrangler.toml`, sets the exact `DB` binding, deploys `online-store-api`, and asks for the real Worker URL to test `/api/health`.

If `online-store-db` is not listed, create it from `backend/`:

```powershell
cd backend
wrangler d1 create online-store-db
```

Copy the UUID printed by Wrangler, then run the fix script from the project root.

## Alternative: Cloudflare Dashboard

1. Open Cloudflare Dashboard → **Workers & Pages**.
2. Select the Worker named **online-store-api** (not the Pages project).
3. Open **Settings** or **Bindings** → **Add binding**.
4. Choose **D1 database**.
5. Set **Variable name** to exactly `DB` (uppercase).
6. Select the existing database **online-store-db**.
7. Save/add the binding and deploy/redeploy the Worker.

Do not name the variable `D1`, `DATABASE`, or `online-store-db`; the code requires `env.DB`.

## Verify before owner bootstrap

Open or run:

```powershell
$worker = 'https://YOUR-REAL-WORKER.workers.dev'
Invoke-RestMethod "$worker/api/health" | ConvertTo-Json -Depth 5
```

Expected response shape:

```json
{
  "ok": true,
  "service": "Online Store Store API",
  "database": "D1 SQL",
  "checkout": "closed"
}
```

If it now says `Backend AUTH_SECRET must be configured`, the D1 binding check passed and the next missing item is the `AUTH_SECRET` Worker secret. Set it from `backend/` using:

```powershell
wrangler secret put AUTH_SECRET
```

Use a new random value of at least 32 characters, then redeploy.

Only after `/api/health` succeeds should you call `/api/admin/bootstrap`. If the bootstrap request previously failed with the D1 binding error, it did not create the owner account. Retry it after health passes. If it returns `Owner already exists`, sign in rather than creating another owner.

## Check database schema without destroying data

After the binding works, inspect the existing database:

```powershell
cd backend
wrangler d1 execute online-store-db --remote --command="SELECT name FROM sqlite_master WHERE type='table' ORDER BY name"
wrangler d1 execute online-store-db --remote --command="SELECT COUNT(*) AS products FROM products"
```

Do not rerun `schema.sql` or `seed.sql` blindly against a live store. `seed.sql` uses `INSERT OR IGNORE`, but check the tables and product count first. Never delete the D1 database if it may contain orders.

## Important

This fixes the D1 binding configuration only. It does not publish the Pages frontend, configure the frontend API URL, enable real checkout, or configure card payments. Keep `STORE_READY = "false"` until the product inventory, owner contact details, delivery and returns policies are verified.
