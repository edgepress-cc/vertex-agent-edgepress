#!/usr/bin/env bash
# Publish EdgePress tool definitions to a Vertex AI Agent Builder project.
# Requires: gcloud, env vars EDGEPRESS_TENANT, EDGEPRESS_TOKEN, GCP_PROJECT_ID, GCP_LOCATION (default us-central1), GCP_AGENT_ID.
set -euo pipefail

: "${EDGEPRESS_TENANT:?EDGEPRESS_TENANT env var required (e.g. blog.edgepress.cc)}"
: "${EDGEPRESS_TOKEN:?EDGEPRESS_TOKEN env var required (starts with epat_)}"
: "${GCP_PROJECT_ID:?GCP_PROJECT_ID env var required}"
: "${GCP_AGENT_ID:?GCP_AGENT_ID env var required (Vertex Agent Builder agent id)}"
GCP_LOCATION="${GCP_LOCATION:-us-central1}"

# 1. Probe: does the token work against the tenant?
echo "Probing tenant auth..."
curl -fsS -o /dev/null "https://${EDGEPRESS_TENANT}/api/v1/users/me" \
  -H "Authorization: Bearer ${EDGEPRESS_TOKEN}" \
  || { echo "FAIL: /users/me returned non-2xx. Check EDGEPRESS_TENANT + EDGEPRESS_TOKEN."; exit 1; }
echo "OK: auth works."

# 2. Substitute placeholders + publish each tool.
TMP=$(mktemp -d); trap "rm -rf $TMP" EXIT
for yaml in tool-definitions/ep_*.yaml; do
  out="$TMP/$(basename "$yaml")"
  sed "s|{{EDGEPRESS_TENANT}}|${EDGEPRESS_TENANT}|g; s|{{EDGEPRESS_TOKEN}}|${EDGEPRESS_TOKEN}|g" "$yaml" > "$out"
  echo "Publishing $(basename "$yaml")..."
  gcloud ai reasoning-engines create \
    --project "$GCP_PROJECT_ID" --region "$GCP_LOCATION" \
    --display-name "$(basename "$yaml" .yaml)" \
    --spec-file "$out" \
    || { echo "FAIL: $(basename "$yaml") did not publish. Continuing."; continue; }
done

echo "Done. Attach the published tools to Vertex agent '${GCP_AGENT_ID}' in the console:"
echo "  https://console.cloud.google.com/vertex-ai/agents/${GCP_AGENT_ID}?project=${GCP_PROJECT_ID}"
