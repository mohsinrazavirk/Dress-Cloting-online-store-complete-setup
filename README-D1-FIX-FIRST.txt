ONLINE STORE — D1 BINDING FIX

Your error is caused by the deployed Worker not receiving the D1 binding named DB.

1) Open PowerShell in this extracted project folder.
2) Run: npm install -g wrangler
3) Run: wrangler login
4) Run: wrangler whoami
5) Run: cd backend
6) Run: wrangler d1 list
7) Confirm the database named online-store-db exists and copy its database_id UUID.
8) Run: cd ..
9) Run: powershell -ExecutionPolicy Bypass -File .\FIX-D1-BINDING.ps1
10) Paste the database UUID when asked. The script updates wrangler.toml, deploys the Worker, and checks /api/health.

The binding variable must be exactly DB (uppercase), because the backend code uses env.DB.

Do not share passwords, AUTH_SECRET, SETUP_KEY, or API tokens.
See D1-BINDING-ERROR-FIX.md for the dashboard alternative and next checks.
