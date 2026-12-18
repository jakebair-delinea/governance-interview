# Interviewer-only setup: a Key Vault holding the Anthropic API key that
# Claude Code in the devcontainer reads at startup (see .claude/settings.json).
#
# This is a separate root module from the interview exercise in the repo root,
# so candidates running `terraform init/apply` there never touch it.
#
# Usage (as an interviewer with rights to create resources and role assignments):
#   cd admin/claude-keyvault
#   terraform init && terraform apply
#   az keyvault secret set --vault-name <vault> --name claude-api-key --value <sk-ant-...>
#
# The secret value is set with the CLI on purpose so it never lands in Terraform state.

terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 5.0.0"
    }
    azuread = {
      source  = "hashicorp/azuread"
      version = ">= 3.0.0"
    }
  }
}

provider "azurerm" {
  features {}
}

variable "location" {
  type    = string
  default = "eastus"
}

variable "resource_group_name" {
  type    = string
  default = "rg-governance-interview-claude"
}

variable "key_vault_name" {
  description = "Globally unique, 3-24 chars. If you change it, set CLAUDE_KEYVAULT_NAME in .devcontainer/devcontainer.json to match."
  type        = string
  default     = "kv-govinterview-claude"
}

variable "interview_user_upn" {
  description = "Account candidates sign in with; it gets read-only access to secrets."
  type        = string
  default     = "governance-interview@DelineaCESandbox.onmicrosoft.com"
}

variable "tags" {
  description = "Required by the subscription's tagging policy."
  type        = map(string)
  default = {
    env           = "sandbox"
    productRegion = "us"
    productName   = "other"
    createdBy     = "jake.bair@delinea.com"
    owner         = "jake.bair@delinea.com"
    createdFor    = "jake.bair@delinea.com"
  }
}

data "azurerm_client_config" "current" {}

data "azuread_user" "interview" {
  user_principal_name = var.interview_user_upn
}

resource "azurerm_resource_group" "claude" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

resource "azurerm_key_vault" "claude" {
  name                       = var.key_vault_name
  location                   = azurerm_resource_group.claude.location
  resource_group_name        = azurerm_resource_group.claude.name
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  sku_name                   = "standard"
  rbac_authorization_enabled = true
  tags                       = var.tags
}

# Lets the interviewer running this module write/rotate the secret.
resource "azurerm_role_assignment" "admin_secrets_officer" {
  scope                = azurerm_key_vault.claude.id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id         = data.azurerm_client_config.current.object_id
}

# Candidates can read the secret, nothing else.
resource "azurerm_role_assignment" "interview_secrets_user" {
  scope                = azurerm_key_vault.claude.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = data.azuread_user.interview.object_id
}

output "key_vault_name" {
  value = azurerm_key_vault.claude.name
}

output "set_secret_command" {
  value = "az keyvault secret set --vault-name ${azurerm_key_vault.claude.name} --name claude-api-key --value <your-api-key>"
}
