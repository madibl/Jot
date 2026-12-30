# Interpretation API

The local SAM server exposes `POST /v1/interpret`. A deployed API would prepend its stage, currently `/dev`. Use synthetic input for development. The template has no authorizer.

```sh
curl -i http://127.0.0.1:3000/v1/interpret \
  -H 'Content-Type: application/json' \
  -d '{"text":"Buy apples"}'
```

Send a JSON object with a required string field named `text`. The current handler accepts empty strings and ignores extra fields. The sample UI disables blank submissions.

HTTP 200 echoes the submitted text. The placeholder always returns an empty items array. AI interpretation and item schemas are planned for Phase 3.

```json
{"text":"Buy apples","items":[],"status":"success"}
```

HTTP 400 indicates malformed JSON, missing text, or a value of the wrong type.

```json
{"error":"Invalid request"}
```

The iOS client reads these bodies directly. Tests calling Lambda directly wrap the request JSON string in the event's `body` field and decode the returned `body` string.
