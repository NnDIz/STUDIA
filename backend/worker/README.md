# STUDIA AI Gateway

Cloudflare Worker that keeps the model API key on the server and exposes a streaming endpoint to Flutter.

## Endpoints

- GET /health — readiness and configuration status (never returns secrets).
- POST /v1/solve — accepts question, subject, and mode; streams Server-Sent Events.

The gateway uses an OpenAI-compatible Chat Completions API.

## Deploy

1. Install Node.js and Wrangler: npm install --global wrangler.
2. From this directory run wrangler login.
3. Set the provider key as a secret: wrangler secret put OPENAI_API_KEY.
4. Deploy: wrangler deploy.
5. In Cloudflare Worker settings, configure ALLOWED_ORIGINS with the exact web origin(s) that may call the API.
6. Optionally set OPENAI_BASE_URL and STUDIA_MODEL to use another OpenAI-compatible provider/model.

Never commit API keys, .dev.vars, or production secrets. The public Flutter bundle must contain only the gateway URL.

## Flutter

Build with the deployed Worker URL:

    flutter build web --release --dart-define=STUDIA_API_BASE_URL=https://YOUR-WORKER.workers.dev

For local development, create .dev.vars in this directory (ignored by Git) and add OPENAI_API_KEY=your-key, then run wrangler dev.

## Production hardening

The Worker includes a per-IP limit of 10 solve requests per 60 seconds through a Cloudflare Rate Limiting binding. Monitor provider usage and set a provider spending limit. CORS is not authentication and does not prevent non-browser clients from calling the endpoint. Add authenticated user sessions and additional abuse controls before a public launch. CORS is not authentication and does not prevent non-browser clients from calling the endpoint. Add authenticated user sessions and abuse controls before a public launch.
