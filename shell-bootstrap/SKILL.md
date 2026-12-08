---
name: shell-bootstrap
description: Create target-server Bash bootstrap scripts using the reusable logging, IPA client registration, and faillock template. Use when writing a new server bootstrap script; adapt or omit blocks that do not fit the environment or purpose.
---

# Shell bootstrap

When writing a new Bash script for a target server, inspect and adapt [the bootstrap template](assets/shell-bootstrap-template.sh). Use its logging, IPA client registration, and faillock configuration as starting blocks only where appropriate to the target environment and task. Do not automatically add unrelated blocks when editing an existing script.

The template contains environment-specific AWS Secrets Manager, IPA domain, server, realm, principal, logging paths, and authentication settings. Treat these as examples, not defaults for another environment; verify or parameterize them before use. IPA client removal affects existing registration: confirm that removal is appropriate for the script purpose and target environment before including it.

Never log passwords or tokens. Validate credential presence and expected format without exposing values. Consider configuration backups, repeat runs, and the state left by failures. Adapt credential handling to avoid unnecessary exposure, and check command prerequisites and distribution-specific authentication behavior. Validate the resulting script with syntax checks and suitable tests before use.
