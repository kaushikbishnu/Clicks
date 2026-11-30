#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 || ! $1 =~ ^sha256:[a-f0-9]{64}$ ]]; then
  echo "Usage: $0 sha256:<64 lowercase hexadecimal characters>" >&2
  exit 2
fi

: "${AZURE_SUBSCRIPTION_ID:?}" "${AZURE_RESOURCE_GROUP:?}" "${AZURE_LOCATION:?}" "${AZURE_ACR_NAME:?}"
image_digest=$1
arm_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/arm" && pwd)"
registry_server="$(az acr show --subscription "$AZURE_SUBSCRIPTION_ID" --resource-group "$AZURE_RESOURCE_GROUP" \
  --name "$AZURE_ACR_NAME" --query loginServer --output tsv)"
az acr repository show --subscription "$AZURE_SUBSCRIPTION_ID" --name "$AZURE_ACR_NAME" \
  --image "photos-api@$image_digest" --output none

deployment_args=(
  --subscription "$AZURE_SUBSCRIPTION_ID"
  --resource-group "$AZURE_RESOURCE_GROUP"
  --template-file "$arm_dir/api.json"
  --parameters location="$AZURE_LOCATION" registryServer="$registry_server" imageDigest="$image_digest"
  --mode Incremental
)
az deployment group validate "${deployment_args[@]}" --output none
az deployment group what-if "${deployment_args[@]}" --no-pretty-print --output json >&2
api_url="$(az deployment group create "${deployment_args[@]}" --name clicks-dev-api \
  --query properties.outputs.url.value --output tsv)"

response="$(curl --fail --silent --show-error --max-time 20 --retry 8 --retry-delay 5 \
  --retry-max-time 130 --retry-all-errors "$api_url/health/live")"
jq -e '. == {"status":"live"}' <<< "$response" >/dev/null
printf 'API URL: %s\nDeployed image: %s/photos-api@%s\n' "$api_url" "$registry_server" "$image_digest"
