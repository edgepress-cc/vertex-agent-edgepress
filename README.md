# vertex-agent-edgepress

Vertex AI Agent Builder tool definitions for EdgePress. Ten tools (one per domain — posts, pages, media, categories, tags, users, podcasts, daily-cartoons, settings, api-tokens), each hitting your tenant's `/api/v1`.

## Prereqs

- `gcloud` installed + authenticated (`gcloud auth login`)
- A Vertex AI Agent Builder project with an agent already created (get its ID from the console)
- Environment:
  - `EDGEPRESS_TENANT` — tenant hostname, e.g. `blog.edgepress.cc`
  - `EDGEPRESS_TOKEN` — personal access token starting with `epat_`
  - `GCP_PROJECT_ID` — your GCP project id
  - `GCP_LOCATION` — Vertex region (default `us-central1`)
  - `GCP_AGENT_ID` — target agent id

## Install

```
./install.sh
```

The script probes `/users/me` first (fails fast on bad auth), then publishes each of the 10 tool YAMLs to your project. Attach the published tools to your agent in the console.

## When the API changes

Re-fetch the OpenAPI spec, edit any tool YAMLs whose paths/schemas shifted, re-run `./install.sh`.

## Related

- [`edgepress-cc/gemini-sdk-edgepress`](https://github.com/edgepress-cc/gemini-sdk-edgepress) — for programmatic Gemini API use, not Vertex agents
- [EdgePress API reference](https://api-docs.edgepress.cc)
