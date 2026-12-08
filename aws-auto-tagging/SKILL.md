---
name: aws-auto-tagging
description: Apply agreed tags when preparing or executing AWS resource creation commands. Use when creating AWS resources through commands or creation scripts; do not use for tagging existing resources alone.
---

# AWS resource creation tagging

## Personalization and missing values

Before preparing or creating resources, establish the project, operator, creation date format and time zone, and any additional required tag keys and values. Use only the user’s instructions or confirmed applicable configuration. If any required value is missing, ask for the missing items together before creating the affected resources. Never use a placeholder as an actual tag value. Do not ask again for values already established.


When preparing or executing a command or script that creates AWS resources, determine the exact tags from the user's instructions and applicable local tagging policies or established configuration. Preserve tag keys, values, capitalization, punctuation, and user-provided command arguments exactly. Do not invent tag values. If required tags or values cannot be determined, ask the user before creating the affected resources.

For AWS resources created through Codex, include the exact tag keys `project`, `creator`, `operator`, and `date`. Set `creator` to `codex` and determine `operator` from the user or established policy; never use a placeholder as a real tag value. Determine `project` from the user’s instructions or applicable established configuration; do not infer it without evidence. Use the actual creation date, respecting an explicitly specified date format and time zone or an established policy. If any value, its meaning, or the date format or time zone cannot be established, ask the user before creation. Apply any other agreed tags as well.

Identify each resource the operation will create and use the relevant AWS service's supported creation-time tagging parameters and resource types. Check the installed CLI help or current official AWS documentation when the syntax or support is uncertain. Include tags in the creation request wherever supported, including separately created or specified child resources when applicable. Preserve existing tags and detect conflicting values; ask the user to resolve conflicts instead of silently overwriting them.

If the user supplied an exact command, adding or changing its options requires the user's confirmation before execution. Present the proposed command and exact tags for confirmation. Otherwise, include the confirmed tags when constructing the command. Respect other applicable approval and scope requirements.

If creation-time tagging is unavailable for a resource, explain the limitation and obtain authorization before a separate tagging operation. Do not claim the resource was tagged when tagging cannot be applied or verified. After creation, verify the tags for the created resources using the service's appropriate read operation when permitted, and report any failures or resources whose tags could not be verified. Do not blindly repeat a creation command after an uncertain result.
