# Paddle Live delivery Worker

This Worker creates one-time Paddle Live transactions with a buyer-selected USD amount (minimum $0.70), verifies completed transactions, streams full tracks for listening, and issues signed 24-hour download URLs after payment. Download MP3s embed the matching cover artwork.

## Configure

1. From this folder, run `./prepare-private-media.ps1` locally to encode the full WAV masters and embed each matching JPG. The generated MP3s live under `public/private-media/`, which is excluded from Git.
2. Ensure the generated `src/catalog.js` matches the storefront, using `./generate-catalog.ps1` if needed.
3. Set `PADDLE_API_KEY` and a random `DOWNLOAD_TOKEN_SECRET` using `npx wrangler secret put`. Never put either in source, config, or Git.
4. Deploy with `npx wrangler deploy`.

The `/listen` route streams the complete song with `Content-Disposition: inline`; direct `/private-media/*` access is blocked. The storefront sets `controlsList="nodownload"`. Browser playback of a full recording cannot prevent a determined listener from capturing the audio; downloads are only offered through verified, expiring purchase links.
