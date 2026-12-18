### Governance Interview 

As an organization, we would like to restrict new resources from being created in non-approved regions. Create an Azure policy definition that can ensure new resources will not be placed in any region except:
* East US
* West US

We would like the finished definition and assignment to be created in terraform using:      
[azurerm_policy_definition](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/policy_definition.html)     
[azurerm_subscription_policy_assignment](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/subscription_policy_assignment)


#### Steps:
1. Open https://vscode.dev/github/jakebair-delinea/governance-interview
2. Create Codespace -or- clone locally and open devcontainer
3. Login to Azure CLI `az login --use-device-code`
4. Initialize Terraform
5. Create Policy Definition
6. Assign Policy

#### Dev container

Codespaces pull a prebuilt image from GHCR instead of installing tools at startup. `.github/workflows/devcontainer.yml` rebuilds and pushes it whenever `.devcontainer/` or the workflow changes on `main`. The image is defined in `.devcontainer/devcontainer-build.json`; `.devcontainer/devcontainer.json` only consumes it.

After changing the build configuration, trigger a rebuild with the **Build devcontainer image** workflow (or push to `main`). If the package is private, make sure it is linked to this repository so Codespaces can pull it.