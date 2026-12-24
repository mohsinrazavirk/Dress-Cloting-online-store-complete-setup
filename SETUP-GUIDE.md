# ONLINE STORE — Complete Setup & Use Guide
### (Roman Urdu + English · Step by step) · Updated 24 Dec 2026

Yeh guide aap ko batati hai ke project ko **local computer par kaise chalana hai**, **admin panel kaise use karna hai**, aur **live Cloudflare site par naye changes kaise deploy karne hain**.

> **Is update ka ZIP:** `ONLINE_STORE_FINAL_UPDATED_2026-12-24.zip` (`C:\Users\Mohsin\Downloads\` mein). Isme yeh guide, updated backend, frontend, migrations, tests aur launcher — sab kuch shamil hai.
>
> **24 Dec 2026 ka latest update (live):** side-English cleanup (clean hero cards + section side paragraphs removed), nayi Our Story photo S-1 (`story.webp` 88,620 bytes) aur compact AI tool cards — sab live deploy ho chuke hain (Pages deployment `dc81b7f5`). Tafseel: `UPDATE-2026-12-24-FINAL-CLEANUP.md`. Preview local ke liye: `START-SERVER.bat`.

---

## 0. Aap ke paas kya hai (What you have)

| Cheez | Value |
|---|---|
| Live website (storefront) | https://online-store-mohsin-2026.pages.dev |
| Live API (backend Worker) | https://online-store-api.loveyourshopping.workers.dev |
| Admin panel (live) | https://online-store-mohsin-2026.pages.dev/admin.html (ya `/admin`) |
| Customer account page (live) | https://online-store-mohsin-2026.pages.dev/account.html (ya `/account`) |
| **Admin email (owner)** | `mohsinraza88764@gmail.com` |
| **Admin password (live)** | Aap ka set kiya hua password — security ke liye is ZIP/docs mein **nahi** likha. Agar pehli baar wala temporary password abhi tak change nahi kiya to abhi change karein (section 4). |
| **Admin password (local only)** | `DressMe@Local2026` (sirf local testing ke liye) |
| Cloudflare account | mohsinraza88764@gmail.com |
| Cloudflare Account ID | 11307bd1f8cb0b3df6ad0d3fa631e2cf |
| D1 database | online-store-db (id: 005a900a-066b-4c56-9881-2e348c2ddec1) |
| Pages project | online-store-mohsin-2026 |
| Live catalogue | **100 products** — 50 Men's, 40 Women's (incl. 13 abayas), 10 Unisex (+12 hidden duplicates = 112 DB rows) |
| Payments | Cash on Delivery (COD) only · Cards OFF |

> **Zaroori:** Pehli baar login karke password turant change kar lein (neeche section 4). Live password docs mein nahi likha jata.
>
> **Admin permission sirf owner ki hai:** Worker `OWNER_EMAILS` allowlist check karta hai. Sirf `mohsinraza88764@gmail.com` admin ban sakta hai / admin panel khol sakta hai. Koi doosra customer admin nahi ban sakta, aur koi doosra "admin" account bhi login nahi kar sakta.

---

## 1. Local server chalana (One click)

### Aasan tareeqa (recommended)

1. Folder `ONLINE_STORE_AI_PERSONAL_STYLIST_COMPLETE` kholein.
2. **`START-SERVER.bat`** par double-click karein.
   - Yeh `START-LOCAL-SERVER.ps1` chala deta hai.
   - Pehli baar `npm install` khud kar leta hai (backend folder mein).
   - Backend (port **8787**) aur frontend (port **8000**) dono start ho jate hain.
   - Browser khud khul jata hai: **http://127.0.0.1:8000**
   - Admin: **http://127.0.0.1:8000/admin.html**
   - Customer account (login/register + apne orders): **http://127.0.0.1:8000/account.html**
3. Band karne ke liye **`STOP-LOCAL-SERVER.ps1`** chalayein (ya dono black windows close kar dein).
   - Stop script `node`, `wrangler` aur `workerd` sab properly band karta hai taake port 8787/8000 free ho jayein.

### PowerShell se chalana (agar .bat block ho)

```powershell
cd "C:\Users\Mohsin\Downloads\DRESSME_COMPLETE_REVIEWED_TESTED\ONLINE_STORE_AI_PERSONAL_STYLIST_COMPLETE"
powershell -ExecutionPolicy Bypass -File .\START-LOCAL-SERVER.ps1
```

### Useful switches

```powershell
# Browser khud na khule
.\START-LOCAL-SERVER.ps1 -NoBrowser

# Store band rakhna (checkout closed) — testing ke liye
.\START-LOCAL-SERVER.ps1 -KeepStoreClosed

# Apna local admin email/password
.\START-LOCAL-SERVER.ps1 -LocalOwnerEmail "me@example.com" -LocalOwnerPassword "MyPass@123"
```

### Launcher kya karta hai (technical)

- `backend\.dev.vars` ko check/repair karta hai:
  - `AUTH_SECRET`, `SETUP_KEY`, `FRONTEND_ORIGIN=http://localhost:8000`, `ENVIRONMENT=development`, `STORE_READY=true`, `OWNER_EMAILS=mohsinraza88764@gmail.com`
- Local D1 database banata/migrate karta hai:
  - `sql/schema.sql`, `sql/seed.sql` (112 rows: 100 live + 12 archived)
  - `sql/migrations/2026-12-20-platform-upgrade.sql` (store settings + AI counters)
  - `sql/migrations/2026-12-21-catalogue-v2.sql` (50 men / 30 women / 10 unisex)
|  sql/migrations/2026-12-23-abaya-collection.sql   # 10 new abayas (IDs 103-112)
  - `sql/migrations/2026-12-23-abaya-collection.sql` (10 new abayas, IDs 103–112 → 50 men / 40 women incl. 13 abayas / 10 unisex)
- Local admin account check karta hai; agar nahi hai to existing customer ko promote karta hai ya naya admin insert karta hai.
- Dono servers alag windows mein chalata hai:
  - `ONLINE STORE API (port 8787)` — `wrangler dev`
  - `ONLINE STORE WEB (port 8000)` — Node static server (`scripts/serve-frontend.mjs`)
- Health check `http://127.0.0.1:8787/api/health` se confirm karta hai, phir browser kholta hai.

> Note: `localhost` ki jagah **127.0.0.1** use karein. Kuch Windows PCs par `localhost` IPv6 par jata hai aur timeout ho jata hai.

---

## 2. Storefront kaise use karein (Customer side)

Homepage par 5 AI features + 3D Fit Studio hain, aur catalogue **50 Men's / 40 Women's (13 abayas) / 10 Unisex = 100 styles** hai. Dedicated **Women** (`women.html`) aur **Men** (`men.html`) pages par editorial hero, search, sort, type pills, quick view, wishlist aur bag drawer kaam karte hain; homepage category tabs aur footer bhi in pages par le jaate hain.

| Feature | Kaise |
|---|---|
| **AI Personal Stylist** | Hero mein "Ask the stylist" ya chat bubble. Occasion/budget likhein: *"Eid outfit under Rs. 10,000"*. |
| **Outfit Builder (looks)** | "Outfits ready to wear" gallery → *View look* → pieces dekhein → *Add look to bag*. |
| **Occasion cards** | Eid / Office / Party / Everyday — women & men dono. Click par ready look. |
| **AI Smart Search** | Header search. Natural language chalta hai: *"men black kurta under 8000"*, *"women eid under 10000"*, *"gift under 3000"*, *"unisex hoodie"*. |
| **3D Fit Studio** | *Does this dress suit me?* — product, colour, size, occasion chunein → 3D mannequin par garment dekhein → apni photo upload karein → **FIT VERDICT** (score /100, reasons, tips, 3 alternatives). |
| **AI Photo Try-On** | Fit Studio ya product detail se *AI photo preview*. 18+ consent + photo permission zaroori hai. |

### 3D Fit Studio — step by step

1. Homepage par **Fit Studio** band ya kisi product par *Check the fit* dabayein.
2. Product / colour / size / occasion select karein — 3D preview turant update hota hai.
   - Mouse drag = rotate, wheel = zoom, auto-rotate / reset buttons bhi hain.
3. Apni photo upload karein (optional).
   - Photo **sirf aap ke browser mein** process hoti hai (skin undertone/depth/contrast). Server par upload **nahi** hoti.
4. **FIT VERDICT** dekhein: score /100, label (e.g. *Excellent match*), reasons, styling tips, aur 3 alternatives.
5. *Add to bag* ya *View product*.

> **AI Photo Try-On (23 Dec 2026 hotfix):** Live par ab **FASHN key nahi hai** (invalid key delete kar di gayi), is liye try-on seedha **Cloudflare Workers AI (FLUX.2 [klein] 4B)** se chalta hai — koi API key nahi chahiye, `wrangler.toml` ka `[ai]` binding kaafi hai. Photo pehle browser mein decode/resize hoti hai; unreadable ya HEIC-named-as-JPG photo par saaf message aata hai aur AI ko bheji **nahi** jati. Agar AI service busy ho ya Workers AI ki free daily limit (10,000 neurons, reset 00:00 UTC / 05:00 PKT) khatam ho to Fit Studio aur preview modal foran ek **on-device style board** (aap ki photo + selected piece, saaf label ke sath) dikhate hain aur *Try AI photo preview again* button dete hain — purani “Preview not created” dead-end nahi aati. 3D Fit Studio hamesha kaam karta hai.

### Unisex collection

- **10 unisex products** hain, jin mein **Unisex Oversized Shirt Dress** (shirt-style dress jo koi bhi pehen sakta hai), Linen Kurta, Relaxed Joggers, Boxy Graphic Tee, Varsity Bomber Jacket, Lounge Co-ord Set, Canvas High-Top Sneakers aur Oversized Denim Jacket shamil hain.
- Men's / Women's filters par har product apni category mein dikhta hai; unisex sirf **Unisex** tab aur **Shop all** mein aata hai (taake men/women counts 50/40 hi rahein; 13 abayas women's mein shamil hain).

### Checkout

- **Cash on Delivery (COD) only.** Card payments deliberately off hain ("Requires merchant activation").
- Guest checkout ya login dono chalte hain.
- Order place hone par order number milta hai (e.g. `OS-XXXXXXXXXXXX`).
- **Track order:** footer → *Track order* → order ID + wohi email jo checkout mein diya tha.
- Har order ka apna **Tracking ID** hota hai: `TRK-` + order number ka aakhri hissa (e.g. order `OS-XXXXXXXXXXXX` → `TRK-XXXXXXXXXXXX`). Order card par status timeline (Placed → Confirmed → Shipped → Delivered), items, payment aur total bhi dikhta hai.

### Customer account page (nyaya — 23 Dec 2026)

- **URL:** `/account.html` (live: https://online-store-mohsin-2026.pages.dev/account.html). Storefront par header/footer ke **Account / Your account** buttons se bhi khulta hai.
- **Register:** *Create account* tab → full name, email, password (kam az kam 8 characters), phone optional.
- **Login:** email + password. Login ke baad customer ko sirf **apne** orders dikhte hain: order number, tracking ID, status, payment, total, items aur delivery timeline.
- **Privacy:** `GET /api/orders` sirf logged-in customer ke orders return karta hai. Doosra customer ya guest kisi aur ke orders nahi dekh sakta. Customer page `/api/admin/*` ko kabhi call nahi karta.
- **Admin account yahan login kare:** admin ko `/account.html` login karne par khud `/admin.html` (private dashboard) par bhej diya jata hai.
- **Logout:** dashboard par *Log out* button.
- Guest orders track karne ke liye storefront footer → *Track an order* use karein.

---

## 3. Admin dashboard (Owner only)

URL: **/admin.html**
Login: `mohsinraza88764@gmail.com` + password.

| Tab | Kya karein |
|---|---|
| **Overview** | Revenue, orders, AOV, COD to collect, last 7 days, customers, live products — sab numeric. Sales chart (14 din), status chart, category chart. **Recent orders — who ordered what** (customer + items list), AI briefing, top products + low stock. |
| **AI Insights** | Poora store analysis. Suggested questions: *How are sales this week?*, *What should I restock?*, *Which products are best sellers?*, *How many orders need action?*, *How is the AI being used?* Apna sawal bhi likh sakte hain (English ya Roman Urdu). Gemini key ho to Gemini polished jawab deta hai; warna **Cloudflare Workers AI** (keyless) jawab deta hai, aur us se bhi na ho to built-in analyst. |
| **Orders** | **Items ordered column** — har order mein customer ka naam, email, phone, city aur har product ka naam × quantity + size/colour. Search/filter, order detail (ab **Tracking ID + delivery timeline** ke saath), **status update** (placed → confirmed → shipped → delivered → cancelled), **Mark COD payment collected**. Cancel karne par stock wapas restore hota hai. CSV export mein bhi items ki poori list aati hai. |
| **Customers** | Registered customers, order count, last order date. |
| **Products & stock** | **100 live products** (12 archived bhi list mein edit ke liye milte hain). Search, edit (price, stock, sizes, colours, description, featured, archived), naya product, **AI describe** button (auto description writer — Gemini / Workers AI / built-in). |
| **AI Studio** | AI provider status: **Gemini Personal Stylist** aur **AI Photo Try-On** — ab kabhi "Not configured" nahi dikhata; live statuses *Online · Gemini / Workers AI / FASHN / Built-in / 3D Fit Studio*. Sath **Live AI test** panel (✦ Test AI stylist) jo asli `/api/assistant` call karke batata hai kaun sa engine jawab de raha hai, aur AI usage counters. |
| **Store settings** | Shipping flat, free shipping threshold, **Store open/closed** switch, **Change password**. |

### Naye order ka pata kaise chale (Who ordered what)

- **Sidebar Orders badge:** jitne orders par abhi action chahiye (placed/confirmed/shipped), unki count badge par dikhti hai. Dashboard har 30 second refresh hota hai.
- **New order alert:** jab naya order aata hai to dashboard par toast message aata hai: *"New order received! … open Orders to see who ordered what."*
- **Orders tab:** har row mein customer + **Items ordered** (naam × quantity · size / colour) saaf likha hota hai.
- **View order →** button: poori detail — items, address, phone, totals, payment status aur status update buttons.
- **CSV Download:** sab orders + items Excel ke liye.

### Order process karna (daily routine)

1. **Orders** tab (ya Overview) → naya order *placed* dikhega, badge par count aayegi.
2. Order ke saamne **View order →** kholein → customer address/phone verify karein.
3. Status: **confirmed** → phir **shipped** → delivery par **delivered**.
4. COD cash milne par **Mark COD payment collected**.
5. Cancel karna ho to status **cancelled** (stock khud wapas aa jata hai).

### AI description writer

Products & stock → koi product edit karein → **AI describe** dabayein. Description auto likh jati hai (Gemini key ho to Gemini; warna Cloudflare Workers AI; dono na chalein to built-in writer). Save se pehle edit kar sakte hain.

### Owner-only permission (security)

- Har `/api/admin/*` request par Worker check karta hai: account `role='admin'` ho **aur** us ka email `OWNER_EMAILS` allowlist mein ho.
- Public `/api/auth/register` sirf `customer` role banata hai — koi customer khud ko admin nahi bana sakta.
- Live `backend/wrangler.toml` mein: `OWNER_EMAILS = "mohsinraza88764@gmail.com"`. Sirf jaan-boojh kar doosra email add karein.
- Agar aap admin email badalna chahein: `wrangler.toml` mein `OWNER_EMAILS` update karein, remote D1 mein us email ka admin user banayein (section 5.5), phir Worker deploy karein.

---

## 4. Password change (zaroori — pehli baar)

1. Admin → **Store settings**.
2. *Change password* form:
   - Current password
   - New password (kam az kam 8 characters)
   - Confirm new password
3. **Update password** → "Password updated."

> Local aur live passwords alag hain. Dono jagah change karein agar dono use karte hain.
> Password change hone ke baad purane sessions invalid ho jate hain — dobara login karein.

---

## 5. Naye changes live deploy karna (Cloudflare)

Sab kuch `backend` folder se chalta hai. Pehle login confirm karein:

```powershell
cd backend
npx.cmd wrangler whoami
```

### 5.1 Database migrations (safe + idempotent)

```powershell
# Store settings + AI usage tables
npx.cmd wrangler d1 execute online-store-db --remote --file sql/migrations/2026-12-20-platform-upgrade.sql

# Catalogue v2: 50 men / 30 women / 10 unisex (12 purani duplicate women's rows archive hoti hain, delete nahi)
npx.cmd wrangler d1 execute online-store-db --remote --file sql/migrations/2026-12-21-catalogue-v2.sql

# Abaya Edit: 10 nayi abayas (IDs 103–112) → 50 men / 40 women (13 abayas) / 10 unisex = 100 live
npx.cmd wrangler d1 execute online-store-db --remote --file sql/migrations/2026-12-23-abaya-collection.sql
```

Ya ek saath: `npm.cmd run db:migrate:remote`. Sirf catalogue ke liye: `npm.cmd run db:catalogue:remote`. Sirf abayas ke liye: `npm.cmd run db:abayas:remote`.

> Migration dobara chalane par duplicate products nahi bante aur aap ki archived/unarchived settings preserve rehti hain (`schema_migrations` marker).

### 5.2 Backend (Worker) deploy

```powershell
npm.cmd run deploy
```

### 5.3 Frontend (Pages) deploy

```powershell
npx.cmd wrangler pages deploy ..\frontend --project-name online-store-mohsin-2026 --commit-dirty=true
```

### 5.4 Verify

```powershell
# Health
curl.exe -s https://online-store-api.loveyourshopping.workers.dev/api/health
# Storefront
curl.exe -s -o NUL -w "%{http_code}" https://online-store-mohsin-2026.pages.dev/
# Admin page
curl.exe -s -o NUL -w "%{http_code}" https://online-store-mohsin-2026.pages.dev/admin.html
```

`storeOpen:true` aur HTTP `200` aana chahiye. Product counts check karne ke liye live storefront par **Women = 40 (13 abayas), Men = 50, Unisex = 10, Shop all = 100** dikhna chahiye.

### 5.5 Owner account remote D1 mein (agar dobara banana ho)

```powershell
cd backend
$hash = (node ..\scripts\pbkdf2.mjs "NayaPassword@2026").Trim()
|  build-editorial-assets.mjs   # builds the 5 editorial WebPs (hero, collections, story S-1)
|  generate-abaya-images.mjs    # builds the bundled abaya WebPs
npx.cmd wrangler d1 execute online-store-db --remote --command "INSERT INTO users(id,name,email,phone,password_hash,role,created_at) SELECT 'owner-live','Store Owner','mohsinraza88764@gmail.com','','$hash','admin',CURRENT_TIMESTAMP WHERE NOT EXISTS (SELECT 1 FROM users WHERE role='admin');"
```

> Password hash **PBKDF2 100,000 iterations** use karta hai (Cloudflare Workers production limit). `scripts/pbkdf2.mjs` isi ke mutabiq update hai. Agar kisi purane account ka password kaam na kare to us ka hash dobara set karein.

### 5.6 AI providers — Gemini / FASHN optional, Workers AI keyless (23 Dec 2026)

Live Worker par ab `AUTH_SECRET` aur `SETUP_KEY` secrets hain (invalid `FASHN_API_KEY` 23 Dec 2026 ko delete kar di gayi) aur `wrangler.toml` mein **`[ai] binding = "AI"`** deployed hai. Is liye:

- **AI Personal Stylist / AI Insights / AI description writer:** pehle Gemini (agar `GEMINI_API_KEY` secret ho), warna **Cloudflare Workers AI** (`@cf/meta/llama-3.3-70b-instruct-fp8-fast`), warna built-in guide. Koi API key zaroori nahi.
- **AI Photo Try-On:** pehle FASHN (sirf agar valid `FASHN_API_KEY` ho aur credits hon), warna **Cloudflare Workers AI** (`@cf/black-forest-labs/flux-2-klein-4b` — default, 9B se ~10× kam Neurons; paid plan par `AI_IMAGE_MODEL` se `flux-2-klein-9b` set kar sakte hain). Koi API key zaroori nahi.
- **Limits / fallback:** Workers AI Free plan mein **10,000 neurons/day** hain jo **00:00 UTC (05:00 PKT)** par reset hote hain. Limit khatam ya provider busy ho to `/api/try-on` saaf `503` (`ai_quota` / `ai_busy`) deta hai aur frontend foran **on-device style board** dikhata hai (AI preview nahi, saaf label ke sath). Unreadable/galat-extension photo par `400` + clear message aata hai.

```powershell
cd backend

# Optional: Gemini (agar chahein to — warna Workers AI khud chal raha hai)
npx.cmd wrangler secret put GEMINI_API_KEY

# Optional: FASHN (sirf valid key ho to; warna Workers AI khud chal raha hai)
npx.cmd wrangler secret put FASHN_API_KEY

# Invalid FASHN key hatani ho to:
npx.cmd wrangler secret delete FASHN_API_KEY

# Binding ya secret change karne ke baad Worker dobara deploy karein
npx.cmd wrangler deploy
```

Deploy ke baad verify karein:

```powershell
curl.exe -s https://online-store-api.loveyourshopping.workers.dev/api/health
# Expected (24 Dec 2026): "aiTextAvailable":true,"aiTextEngine":"workers-ai","assistantMode":"workers-ai", ... "aiImageAvailable":true
```

Admin → AI Studio mein status **Online · Workers AI** (ya Online · Gemini) aur *Live AI test* se real jawab check karein.

> **Security:** koi bhi API key frontend mein **kabhi** na rakhein. Sab secrets Worker par rehte hain.
>
> **Local note:** `START-LOCAL-SERVER.ps1` `wrangler dev --local` chalata hai, jo remote Workers AI binding use nahi kar sakta — local par built-in stylist/fit fallback chalta hai. Live AI ko local se test karna ho to `backend` mein `npx.cmd wrangler dev --port 8787` (bina `--local`, Wrangler login ke saath, internet on) chalayein.

---

## 6. Tests chalana (quality check)

```powershell
cd backend
npm.cmd run check     # syntax check (worker + storefront + admin + fit studio + account + scripts)
npm.cmd test          # 7 suites
```

Suites:
- `tests/smoke.mjs` — 60 API/D1 integration checks (100 live products: 50 men / 40 women incl. 13 abayas / 10 unisex)
- `tests/ui-smoke.mjs` — catalogue + 5 AI cards + no mojibake
- `tests/tryon-smoke.mjs` — 11 try-on API scenarios (includes corrupt/mislabeled photo rejection)
- `tests/platform-smoke.mjs` — 63 checks: migrations (platform + catalogue v2 + abaya edit), owner allowlist, 3D fit-check engine, COD flow, admin summary, AI insights/Q&A, description writer, password change, cancel stock restore
- `tests/upgrade-ui-smoke.mjs` — redesigned homepage + Fit Studio + admin dashboard wiring
- `tests/account-ai-smoke.mjs` — **37 checks** (23 Dec 2026): Workers AI online text + FLUX.2 4B try-on, decode → `400`, transient retry, 4B fallback, quota → `503`, corrupt product-image fallback, on-device style-board fallback, fail-closed downscale, customer-only order visibility, tracking ID + timeline, account page wiring, admin AI Studio statuses + live AI test
- `tests/collections-smoke.mjs` — 209 checks (23 Dec 2026): Women's + Men's editorial pages, 10 new abayas (IDs 103–112, bundled images, additive migration), shared bag/wishlist/checkout handoff, clickable AI cards, 3D loading/fallback + modal guard, footer credit

Sab suites **PASS** hain (exit code 0).

---

## 7. Data reset (local testing)

Local database saaf karna ho:

```powershell
# Servers band karein
.\STOP-LOCAL-SERVER.ps1
# Local D1 state delete
Remove-Item -Recurse -Force backend\.wrangler\state
# Dobara start — fresh seed + admin
.\START-LOCAL-SERVER.ps1
```

> Live data reset **na** karein — usme real orders/customers ho sakte hain. Live par sirf migrations chalayein (jo delete nahi karti).

---

## 8. Troubleshooting

| Masla | Hal |
|---|---|
| Browser "site can't be reached" | `127.0.0.1:8000` use karein, `localhost` nahi. `START-LOCAL-SERVER.ps1` dobara chalayein. |
| Port already in use | `STOP-LOCAL-SERVER.ps1` chalayein (ab `workerd` bhi stop karta hai). |
| Admin login "Invalid email or password" | Local default password `DressMe@Local2026` hai. Live password docs mein nahi likha (security); agar bhool gaye hon to Worker owner ke liye password change/reset flow use karein ya `AUTH_SECRET`/DB wale account ko reset karein. |
| "Admin access is restricted to the authorized store owner" | Us account ka email `OWNER_EMAILS` allowlist mein nahi. Live `wrangler.toml` mein `OWNER_EMAILS` check karein. |
| Admin login par 500 error | Purana password hash 110,000 iterations ka ho sakta hai (Workers limit 100,000). Section 5.5 se hash dobara set karein. |
| AI preview “Preview not created” / preview nahi ban raha | 23 Dec 2026 hotfix ke baad: unreadable photo par saaf message (*“could not be read clearly…”*); AI busy ya Workers AI daily free limit (10,000 neurons, reset **00:00 UTC / 05:00 PKT**) par foran **on-device style board** (saaf label ke sath) + *Try AI photo preview again* button. Real AI preview ke liye `npm.cmd run deploy` se latest Worker deploy ho aur limit reset ka intezar karein (ya Workers Paid plan). Live FASHN key ab set nahi hai. 3D Fit Studio hamesha kaam karta hai. |
| AI Studio "Not configured" dikhaye | 23 Dec 2026 ke baad aisa nahi hota; Worker deploy update karein aur browser hard-refresh (Ctrl+F5) karein. Health endpoint `/api/health` mein `assistantMode` check karein. |
| Customer ke paas doosron ke orders dikhein | Aisa nahi ho sakta — `/api/orders` token wale customer ke apne orders hi return karta hai. Customer ka role admin nahi hota aur `/api/admin/*` us ke liye 403 hai. |
| Live site purani lag rahi hai | Browser cache (Ctrl+F5) ya section 5 deploy dobara. |
| Wrangler "fetch failed" | Internet/Cloudflare issue — 2–3 second baad dobara try karein. |
| Store band hai (checkout closed) | Admin → Store settings → *Store open* on karein, ya `STORE_READY="true"` deploy karein. |

---

## 9. File map (developer ke liye)

```
ONLINE_STORE_AI_PERSONAL_STYLIST_COMPLETE/
├─ START-SERVER.bat              # one-click launcher
├─ START-LOCAL-SERVER.ps1        # local servers + admin setup + migrations
├─ STOP-LOCAL-SERVER.ps1         # stop API (wrangler/workerd) + website
├─ SETUP-GUIDE.md                # yeh file
├─ UPDATE-2026-12-23-AI-ACCOUNTS.md   # 23 Dec 2026 update: online AI, customer accounts, tracking, new How it Works + footer
|  UPDATE-2026-12-23-MEN-WOMEN-ABAYAS.md  # 23 Dec: Women/Men pages, Abaya Edit, Luxury Edit redesign
|  UPDATE-2026-12-24-FINAL-CLEANUP.md     # 24 Dec: side-copy cleanup, S-1 Story photo, compact AI cards
├─ frontend/
│  ├─ index.html                 # redesigned storefront (50 men / 40 women incl. 13 abayas / 10 unisex) + How it Works + footer
  women.html / men.html      # dedicated editorial collection pages (collection.css + collection.js)
│  ├─ styles.css                 # base styles
│  ├─ upgrade.css                # homepage + Fit Studio + dark How-it-Works/footer + tracking styles + clean hero cards + compact AI cards (24 Dec)
│  ├─ script.js                  # storefront logic, smart search, cart, checkout, tracking card, AI try-on
│  ├─ fit-studio.js              # 3D Fit Studio (Three.js mannequin + verdict)
│  ├─ account.html / account.js / account.css   # customer login/register + own orders & tracking dashboard
│  ├─ admin.html / admin.js / admin.css   # owner dashboard (AI Studio live test + statuses)
│  ├─ config.js                  # API base URL (local vs live)
│  ├─ catalog.json               # offline preview catalogue (100 live)
│  └─ assets/vendor/three.module.min.js
|  assets/editorial/             # 5 bundled editorial WebPs (hero-women, hero-men, edit-women, edit-men, story S-1 88,620 B)
├─ backend/
│  ├─ worker.mjs                 # API Worker (auth + OWNER_EMAILS allowlist, catalogue, orders, fit-check, AI)
│  ├─ wrangler.toml              # Worker config (STORE_READY=true, OWNER_EMAILS)
│  ├─ sql/schema.sql
│  ├─ sql/seed.sql               # 112 product rows (100 live + 12 archived duplicates)
│  ├─ sql/migrations/2026-12-20-platform-upgrade.sql
│  ├─ sql/migrations/2026-12-21-catalogue-v2.sql
│  └─ package.json               # check / test / deploy / db:migrate scripts
├─ scripts/
│  ├─ serve-frontend.mjs         # zero-dependency static server
│  └─ pbkdf2.mjs                 # PBKDF2 100,000 password hash generator
└─ tests/                        # 7 smoke suites (includes account-ai-smoke.mjs)
```

---

## 10. Safety & rules (already enforced)

- **Owner-only admin:** har `/api/admin/*` call role + `OWNER_EMAILS` allowlist check karti hai. Customer account admin panel nahi khol sakta; doosra admin email bhi reject hota hai.
- **Card payments off:** COD only, jab tak merchant activation na ho.
- **AI try-on safeguards:** 18+ consent + photo permission checkbox ke bina request nahi jati.
- **Fit-check photo privacy:** photo server par upload nahi hoti — sirf browser mein process hoti hai.
- **Secrets:** sab keys Cloudflare Worker secrets mein; frontend mein kuch nahi.
- **Customer privacy (23 Dec 2026):** `GET /api/orders` sirf logged-in customer ke apne orders deta hai; customer account ka role `customer` hota hai aur admin endpoints us ke liye 403 hain. Har order ka tracking ID (`TRK-...`) aur delivery timeline server se aata hai.
- **Cancel = stock restore:** order cancel karne par inventory wapas.
- **Database:** customers, orders, order items, products, store settings aur AI counters sab D1 SQL mein save hote hain (local: `.wrangler` SQLite; live: Cloudflare D1).

---

## Quick start (cheat sheet)

```
LOCAL:
  START-SERVER.bat
  → http://127.0.0.1:8000
  → http://127.0.0.1:8000/account.html   (customer login/register)
  → http://127.0.0.1:8000/admin.html     (owner only)
  Login: mohsinraza88764@gmail.com / DressMe@Local2026
  Stop : STOP-LOCAL-SERVER.ps1

LIVE:
  https://online-store-mohsin-2026.pages.dev
  https://online-store-mohsin-2026.pages.dev/account.html   (customer apne orders)
  https://online-store-mohsin-2026.pages.dev/admin.html     (owner dashboard)
  Login: mohsinraza88764@gmail.com / <aap ka live admin password — ZIP mein nahi likha>   ← change karein!

CATALOGUE:
  50 Men's · 40 Women's (incl. 13 abayas) · 10 Unisex = 100 live styles (12 hidden duplicates)

DEPLOY (backend folder):
  npm.cmd run db:migrate:remote
  npm.cmd run deploy
  npx.cmd wrangler pages deploy ..\frontend --project-name online-store-mohsin-2026 --commit-dirty=true
```
