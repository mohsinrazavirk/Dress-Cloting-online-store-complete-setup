# ONLINE STORE — AI Personal Stylist

## Features added

1. Smart Style Finder button and dedicated chat panel.
2. Natural-language shopping prompts in English and Roman Urdu.
3. Budget parsing such as `under Rs 5000`, `PKR 7,000`, and `7000 tak`.
4. Men/Women/Unisex matching.
5. Product-type matching (shirts, dresses, jeans, kurtas, abayas, co-ords, shoes, bags, etc.).
6. Occasion suggestions (office, formal, wedding/Eid, casual, gift).
7. Colour and size availability matching against the product record.
8. In-stock filtering and reason labels for each recommendation.
9. Clickable recommended products open the product detail modal.
10. Multi-turn conversation context for the last few turns, held in browser memory only.
11. Built-in smart catalogue fallback works without any AI API key.
12. Optional Gemini generative replies via a Cloudflare Worker secret.
13. Common email, phone, OTP and card-number patterns are redacted from the text/history sent to Gemini.

## Enable Gemini

- Create a key at https://aistudio.google.com/api-keys
- In PowerShell, open the `backend` directory.
- Run `wrangler secret put GEMINI_API_KEY` and paste the key only into the secure prompt.
- Run `wrangler deploy`.
- Check the storefront assistant.

Never put the Gemini key in `frontend/config.js`, HTML, JavaScript, a public Git repository, or a customer-facing page. The key is not included in this ZIP.

## Test locally

From the project root run:

```powershell
node tests/smoke.mjs
node --check backend/worker.mjs
node --check frontend/script.js
```

The local smoke suite uses an in-memory SQLite shim to simulate the D1 API; it does not prove a live Cloudflare deployment or Gemini key works.

## Update an existing Cloudflare deployment

1. Keep the real `database_id` already assigned to your D1 database in `backend/wrangler.toml`. The placeholder in a clean archive is not a real database ID.
2. Do not run `wrangler d1 create`, `schema.sql`, or `seed.sql` again if your existing live D1 database already contains products or orders.
3. In PowerShell from the project root:

```powershell
cd backend
wrangler deploy
cd ..
wrangler pages deploy ./frontend --project-name YOUR-EXISTING-PAGES-PROJECT
```

4. Keep the existing `FRONTEND_ORIGIN` and `frontend/config.js` values pointing to the actual deployed URLs. Do not replace them with sample domains.
5. To enable Gemini, run `./ENABLE-GEMINI-AI.ps1` from the project root after setting your actual D1 database ID and confirming Wrangler is linked to the correct Cloudflare account.
6. Run `./TEST-AI-ASSISTANT.ps1` to check the deployed Worker AI endpoint.

The local test suite uses in-memory SQLite and a mocked Gemini HTTP response. It does not verify a real Cloudflare deployment or a real Gemini API key.
