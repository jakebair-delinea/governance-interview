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

Codespaces pull a prebuilt image from GHCR instead of installing tools at startup. `.github/workflows/devcontainer.yml` rebuilds and pushes it whenever `.devcontainer/` or the workflow changes on `main`. The image is defined in `.devcontainer/build/devcontainer.json`; `.devcontainer/devcontainer.json` only consumes it.

After changing the build configuration, trigger a rebuild with the **Build devcontainer image** workflow (or push to `main`). If the package is private, make sure it is linked to this repository so Codespaces can pull it.

#### Claude Code for candidates (interviewer setup)

Candidates use Claude Code with an Anthropic API key from Key Vault. `.devcontainer/claude-api-key.sh` fetches it with `az keyvault secret show` as whoever ran `az login`, so nothing secret is in the repo or image.

One-time setup:
1. In the Anthropic Console, create a dedicated workspace and API key with a monthly spend limit.
2. `cd admin/claude-keyvault && terraform init && terraform apply` creates the vault and grants the interview account **Key Vault Secrets User**.
3. `az keyvault secret set --vault-name kv-govinterview-claude --name claude-api-key --value <api-key>`
4. On `main`, rename `.claude/setup-later` to `.claude/settings.json` to turn on the `apiKeyHelper`.

Candidates can read the key, so rotate it (step 3 with a new key) after interviews. If you rename the vault, update `CLAUDE_KEYVAULT_NAME` in `.devcontainer/devcontainer.json` on `main`.
