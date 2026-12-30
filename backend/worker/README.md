# STUDIA AI Gateway

Cloudflare Worker that keeps the model API key on the server and exposes a streaming endpoint to Flutter.

## Endpoints

- GET /health — readiness and configuration status (never returns secrets).
- POST /v1/solve — accepts question, subject, and mode; streams Server-Sent Events.
- POST /v1/recognize-image — accepts a base64 JPEG, PNG or WebP image and returns extracted text as JSON.

The gateway uses an OpenAI-compatible Chat Completions API.

## Deploy

1. Create a Cloudflare API token with permission to deploy Workers and copy the account ID.
2. Add GitHub repository Actions secrets CLOUDFLARE_API_TOKEN and CLOUDFLARE_ACCOUNT_ID.
3. Run the GitHub Actions workflow Deploy STUDIA AI Gateway, or install Wrangler locally and run wrangler deploy from this directory.
4. In the deployed Worker settings, add OPENAI_API_KEY as a Secret. Never add it as a plain variable.
5. Configure ALLOWED_ORIGINS with the exact GitHub Pages origin (for example https://nndiz.github.io) and any other web origins you control.
6. Optionally set OPENAI_BASE_URL and STUDIA_MODEL to use another OpenAI-compatible provider/model.
7. Copy the Worker URL and add it as the GitHub repository Actions variable STUDIA_API_BASE_URL. The Pages build workflow injects this URL into Flutter.

Never commit API keys, .dev.vars, or production secrets. The public Flutter bundle must contain only the gateway URL.

## Flutter

Build with the deployed Worker URL:

    flutter build web --release --dart-define=STUDIA_API_BASE_URL=https://YOUR-WORKER.workers.dev

For local development, create .dev.vars in this directory (ignored by Git) and add OPENAI_API_KEY=your-key, then run wrangler dev.

## Production hardening

The Worker includes a per-IP limit of 10 solve requests per 60 seconds through a Cloudflare Rate Limiting binding. Monitor provider usage and set a provider spending limit. CORS is not authentication and does not prevent non-browser clients from calling the endpoint. Add authenticated user sessions and additional abuse controls before a public launch. CORS is not authentication and does not prevent non-browser clients from calling the endpoint. Add authenticated user sessions and abuse controls before a public launch.


## Image recognition

`POST /v1/recognize-image` accepts `{ "image": "<base64>", "mimeType": "image/jpeg" }`. The Worker validates the MIME type and payload size, applies the same per-IP rate limit as solving, and forwards the image to the configured vision-capable OpenAI-compatible model. Set `STUDIA_VISION_MODEL` if the default `STUDIA_MODEL` does not support image input. The provider key remains a Worker Secret. The endpoint returns extracted text only; it does not solve the task.
