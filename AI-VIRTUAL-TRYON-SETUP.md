# AI Virtual Try-On setup

The storefront now includes a photo-based AI virtual try-on flow. It is **not a true rotatable 3D body/avatar** and does not calculate real measurements or guarantee fit. It sends the selected catalogue garment image and shopper photo to FASHN Agent Images, then shows the generated preview.

## Provider setup
1. Create a FASHN API account and purchase credits (the provider is paid; the 1k agent image typically costs one credit per current provider docs).
2. Create an API key in the provider dashboard. Never put it in frontend files or commit it.
3. From the `backend` directory run: `npx.cmd wrangler secret put FASHN_API_KEY` and paste the key into the secure terminal prompt.
4. Deploy the Worker: `npm.cmd run deploy`.
5. Deploy the `frontend` folder to the existing Cloudflare Pages project.
6. Test with a non-sensitive test photo and a catalogue item.

## Shopper flow
Open a product -> Try it on with AI -> choose a JPG/PNG/WebP photo under 5 MB -> confirm permission/processing -> Generate AI preview. The store does not write the uploaded photo into D1 or R2. It is sent to FASHN by the Worker as a base64 data URI; review the provider's current privacy/retention terms before enabling this for customers. Close the modal to clear the browser-side photo.

## Important limitations
- This is an AI-generated 2D image preview, not a live 3D viewer. A true 3D try-on needs rigged avatar/garment assets and a separate 3D rendering pipeline.
- A generated image is illustrative only; it cannot promise exact colour, size, measurements, drape or fit. Keep size charts and return policy available.
- FASHN API calls consume paid credits. Set account spend limits and monitor usage.
- The storefront requires users to confirm they are 18 or older before using personal-photo try-on. Only upload photos you have permission to use. Do not upload other people's photos without their permission.
- The API key stays in the Cloudflare Worker secret `FASHN_API_KEY`.

## Local development
Run `START-LOCAL-SERVER.ps1` from the project root. To enable the provider locally, add `FASHN_API_KEY=your_private_key` to `backend/.dev.vars` (never commit or share this file), then restart the Worker window.
