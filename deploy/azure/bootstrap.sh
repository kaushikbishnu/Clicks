#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 4 || ! $4 =~ ^[a-z0-9]{5,50}$ ]]; then
  echo "Usage: $0 SUBSCRIPTION_ID DEV_RESOURCE_GROUP LOCATION ACR_NAME" >&2
  exit 2
fi

subscription_id=$1
resource_group=$2
location=$3
registry_name=$4
arm_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/arm" && pwd)"

az account show --subscription "$subscription_id" --only-show-errors --output none
for provider in Microsoft.App Microsoft.ContainerRegistry Microsoft.ManagedIdentity; do
  az provider register --subscription "$subscription_id" --namespace "$provider" --wait --output none
done

az group create --subscription "$subscription_id" --name "$resource_group" \
  --location "$location" --output none
az deployment group what-if --subscription "$subscription_id" --resource-group "$resource_group" \
  --template-file "$arm_dir/foundation.json" --parameters location="$location" registryName="$registry_name" \
  --mode Incremental
az deployment group create --subscription "$subscription_id" --resource-group "$resource_group" \
  --name clicks-dev-foundation --template-file "$arm_dir/foundation.json" \
  --parameters location="$location" registryName="$registry_name" --mode Incremental --output none

group_id="$(az group show --subscription "$subscription_id" -n "$resource_group" --query id -o tsv)"
registry_id="$(az acr show --subscription "$subscription_id" -g "$resource_group" -n "$registry_name" --query id -o tsv)"
pull_principal="$(az identity show --subscription "$subscription_id" -g "$resource_group" -n clicks-api-pull --query principalId -o tsv)"
deploy_principal="$(az identity show --subscription "$subscription_id" -g "$resource_group" -n clicks-github-deploy --query principalId -o tsv)"

assign_role() {
  local assignment
  assignment="$(az role assignment list --subscription "$subscription_id" --assignee-object-id "$1" \
    --role "$2" --scope "$3" --fill-principal-name false --query "[?scope=='$3'].id | [0]" -o tsv)"
  if [[ -n "$assignment" ]]; then
    return
  fi
  az role assignment create --subscription "$subscription_id" --assignee-object-id "$1" \
    --assignee-principal-type ServicePrincipal --role "$2" --scope "$3" --output none
}

assign_role "$pull_principal" AcrPull "$registry_id"
assign_role "$deploy_principal" AcrPush "$registry_id"
assign_role "$deploy_principal" Contributor "$group_id"

client_id="$(az identity show --subscription "$subscription_id" -g "$resource_group" -n clicks-github-deploy --query clientId -o tsv)"
tenant_id="$(az account show --subscription "$subscription_id" --query tenantId -o tsv)"
printf '%s\n' "Set these variables on the GitHub environment azure-dev:" \
  "AZURE_CLIENT_ID=$client_id" "AZURE_TENANT_ID=$tenant_id" "AZURE_SUBSCRIPTION_ID=$subscription_id" \
  "AZURE_RESOURCE_GROUP=$resource_group" "AZURE_LOCATION=$location" "AZURE_ACR_NAME=$registry_name"
