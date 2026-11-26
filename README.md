# IID Automation Engineer - n8n + Python starter

A local prototype for the IID technical task:
1. Receive a new signup through an n8n webhook.
2. Send the signup to a Python API.
3. Classify interest as Leadership / Technical / Other.
4. Generate a WhatsApp message draft.
5. Skip duplicate contacts using `person_id`.
6. Persist processed contacts in SQLite.

This starter uses mock signup data. It does **not** connect to EXPA or send WhatsApp messages.
Map the fields to the real EXPA schema only after reviewing the official Developer Guide and obtaining authorized access.

## Architecture

`EXPA/mock producer -> n8n Webhook -> Python FastAPI -> AI/classification -> SQLite -> result`

n8n is the workflow orchestrator. Python owns validation, classification, draft generation, and idempotent storage.

## Requirements

- Docker Desktop / Docker Engine with Compose
- A browser
- Optional: Gemini API key for live AI classification

## Run locally

1. Copy `.env.example` to `.env`.
2. Set `N8N_ENCRYPTION_KEY` to a long random secret.
3. Keep `AI_PROVIDER=mock` for the first run.
4. Start:

   ```bash
   docker compose up --build -d
   ```

5. Open n8n at `http://localhost:5678`.
6. Import `n8n/expa-signup-workflow.json`.
7. Activate the workflow.
8. Test the webhook:

   ```bash
   curl -X POST http://localhost:5678/webhook/expa-signups \
     -H "Content-Type: application/json" \
     --data @samples/signup.json
   ```

Expected response for the first request: `status=processed` with a category and WhatsApp draft.
Send the same request again: `status=duplicate_skipped`.

Python health check: `http://localhost:8000/health`.

## Enable Gemini

In `.env`:

```env
AI_PROVIDER=gemini
GEMINI_API_KEY=your_key_here
GEMINI_MODEL=gemini-3.5-flash
```

Restart:

```bash
docker compose up -d --build
```

The Gemini key is read only by the Python container and is not returned to the browser or webhook response. Do not commit `.env`.

## Add Google Sheets logging in n8n

For the application task's contact log, add a Google Sheets node after `Process with Python`:
- Continue only when `status` is `processed`.
- Map `person_id`, `email`, `full_name`, `category`, `status`, and `created_at`.
- Store only fields necessary for the demo.
- Restrict sheet access to the relevant team.
- Avoid logging the full interest text or message draft unless there is a clear need.

The Python SQLite database already provides a local persistent log. Google Sheets is an optional visible reporting layer.

## Error handling

- Python validation errors return HTTP 422.
- AI/API processing errors return HTTP 502.
- n8n HTTP Request has `onError=continueRegularOutput` in this starter so the workflow can return an execution result instead of silently stopping.
- For a production-quality submission, add a dedicated n8n Error Trigger workflow that sends a Telegram/email alert to a human, and configure retry/backoff for transient API failures.
- Never interpret a failed AI request as a successful classification.

## Security and privacy

- Keep API keys in `.env` / n8n Credentials; never hard-code them.
- `.env` is excluded from Git.
- Use HTTPS and authentication before exposing the webhook publicly.
- Use a stable EXPA person ID as the idempotency key; do not rely on name alone.
- Limit access to contact logs and define a retention period.
- This prototype's `/contacts` endpoint is for local demonstration only. Add authentication or disable it before public deployment.
- Do not put real personal data into screenshots or demo recordings.

## Important limitations before submission

- `person_id`, `full_name`, `email`, and `interest_text` are sample fields, not confirmed EXPA field names.
- The mock classifier uses keyword matching. It is for testing the flow, not a substitute for AI. Set `AI_PROVIDER=gemini` to test the AI API.
- WhatsApp messages are drafted only; a human reviews and sends them.
- The n8n workflow currently returns the Python result. Add the Google Sheets and Error Trigger nodes described above for the complete task evidence.
