# Kareem Original Ringtones — Live Store

Public storefront for original ringtone collections by Kareem Abu Ayyash. It lists 299 tracks across French Pop, J-Pop3, Jazz5, Latin3, and Turkish. The full track streams through the Cloudflare Worker with the native download control hidden; a completed Paddle Live payment unlocks a 24-hour MP3 download. The MP3 contains the matching cover artwork.

## Live pricing

One-time purchase, buyer-selected amount in USD, minimum $0.70 per ringtone. Paddle checkout displays the final amount and any applicable tax before payment.

## Public pages

- `index.html` — storefront
- `terms.html` — Terms of Service
- `privacy.html` — Privacy Policy
- `refund.html` — Refund Policy
- `store-config.js` — public Paddle client token and delivery Worker URL (never put a Paddle API key here)

## Protected media and deployment

Original WAV/JPG masters are stored in the numbered collection folders locally and are excluded from Git. Run `cloudflare-worker/prepare-private-media.ps1` to encode full-length MP3s with their cover art into `cloudflare-worker/public/private-media/`. Those full MP3s are Git-ignored. Deploy the Worker from `cloudflare-worker/`; set `PADDLE_API_KEY` and `DOWNLOAD_TOKEN_SECRET` as Cloudflare Worker secrets. Direct requests for `/private-media/*` are blocked; `/download` requires a signed, unexpired token issued only after Paddle confirms a completed transaction.

Set up GitHub Pages from the `main` branch root to publish the storefront and policy pages. Add the exact public site URL to Paddle Website approval.
