# Clicks Azure dev deployment

The GitHub Actions pipeline builds and tests the .NET API on pull requests and pushes to `main`. It also builds a Linux image and checks its HTTP liveness in Docker on the runner. Azure deployment runs only on manual dispatch from `main` and uses the exact container artifact checked in that run. The workflow uses GitHub OIDC to log in, pushes to ACR, validates and previews the ARM deployment, applies the template and checks public HTTPS liveness.

This increment deploys the API foundation. The health-only Container App routes traffic using `/health/live` while `/health/ready` reports HTTP 503. Switch the Container Apps readiness probe to `/health/ready` and require it in deployment smoke tests when the database and model checks are implemented. Worker jobs, the database, the web client and the Windows release are subsequent increments. The Basic registry has an ongoing charge even when the API scales to zero. The dev environment uses the Consumption profile and leaves log export disabled.

## One-time setup

1. In [the GitHub repository settings](https://github.com/kaushikbishnu/Clicks/settings/environments), create the `azure-dev` environment. Restrict deployment branches to `main`. GitHub plan and repository settings determine whether you can add required reviewers.
2. Sign in to Azure CLI as an operator who can register subscription providers, create resources in a dedicated development resource group and assign Azure roles. Confirm the intended subscription, region, and spend before running the bootstrap.

   ```bash
   az login
   az account list --query '[].{name:name,id:id}' --output table
   ./deploy/azure/bootstrap.sh <subscription-id> <dev-resource-group> <region> <globally-unique-acr-name>
   ```

3. Copy the six values printed by bootstrap into the `azure-dev` **environment variables**. They identify the target and the federated identity. The deploy identity has Contributor on the dedicated resource group and AcrPush on the registry. The API uses a separate AcrPull identity. Azure RBAC assignments may take several minutes to propagate.
4. From the GitHub Actions tab, select **Clicks CI and Azure dev**, choose **Run workflow** on `main`, and leave the rollback field blank. The deploy job publishes the API URL and its immutable image digest.

## Roll back dev

Keep the digest from each successful run. Dispatch the same workflow on `main` with the previous `sha256:...` digest in the rollback field. The script checks that the image still exists in ACR and redeploys it using the same ARM validation and HTTP smoke test. This rolls back the API image only.

Operator references: [OIDC setup](https://learn.microsoft.com/azure/developer/github/connect-from-azure-openid-connect), [managed identity pulls](https://learn.microsoft.com/azure/container-apps/managed-identity-image-pull), [ARM what-if](https://learn.microsoft.com/azure/azure-resource-manager/templates/deploy-what-if).
