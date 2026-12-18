#!/usr/bin/env bash
# Prints the Anthropic API key from Key Vault. Claude Code calls this through
# "apiKeyHelper" in .claude/settings.json, so the key is never written to disk
# or committed. Requires `az login` as the interview account first.
set -euo pipefail

vault="${CLAUDE_KEYVAULT_NAME:-kv-govinterview-claude}"
secret="${CLAUDE_KEYVAULT_SECRET:-claude-api-key}"

if ! az account show >/dev/null 2>&1; then
  echo "Not signed in to Azure. Run: az login --use-device-code" >&2
  exit 1
fi

az keyvault secret show --vault-name "$vault" --name "$secret" --query value -o tsv
