---
name: create-snapshot
description: Plan, create, and verify AWS EBS snapshots with per-volume Name tags and environment-specific approval. Use for EBS snapshot inventory, creation, or creation-script work; do not use for unrelated backups or non-AWS snapshots.
---

# 스냅샷 만들기

## Personalization and missing values

Before accessing AWS, establish the target environments and their approved profiles, region, instance or volume selection, purpose, and required tags from the user’s request or confirmed configuration. Ask for missing required items together when possible, and never use placeholders as real values. Do not ask for passwords, access keys, or tokens in the conversation. The scope confirmation and environment-specific approvals below still apply; do not repeat questions for values already established.


Safely prepare and execute EBS snapshot creation with AWS CLI. Loading this skill does not authorize AWS queries or changes.

## Confirm scope first

Before accessing AWS, summarize the requested purpose, target environments, profiles, region, instance/volume selection, tags, and whether the request includes creation or only preparation. Ask the user to confirm. Repeat this confirmation only if purpose or scope changes.

After confirmation, create a purpose-named task directory in the current AWS operations workspace. Maintain:

- `purpose.md`: confirmed intent, scope, environments, decisions, and unresolved questions.
- `instruct.md`: commands or scripts, arguments, required profiles and region, effects, execution examples, and verification steps.

Creating documents or scripts is not approval to create snapshots.

## Resolve AWS identity and targets

Prefer AWS CLI and list configured profiles with `aws configure list-profiles`. Never display credential files or secrets. Exclude `default`, `mfa`, and any user-specified excluded profiles from all candidate selection and AWS calls.

Determine environment-to-profile mappings from confirmed user instructions or established configuration. A mapping never substitutes for identity verification or approval.

Specify `--profile` on every AWS command and `--region` for regional services. If the region cannot be established from confirmed context, ask the user. Before any other call for a profile, run:

```sh
aws sts get-caller-identity --profile <profile>
```

Record the verified account and principal without exposing credentials. Do not infer them from profile names. Authentication expiry and permission errors must stop that profile's work; report the required user action rather than bypassing the failure.

Inventory only the confirmed scope. Unless the user specifies a narrower scope, select running EC2 instances and their attached EBS volumes. Instance-store devices are not snapshot targets. Resolve each volume ID back to exactly one EC2 `BlockDeviceMappings[]` entry and capture:

- profile, account, and region
- EC2 instance ID and exact `Name` tag value
- EBS volume ID
- exact `BlockDeviceMappings[].DeviceName`

Do not invent an instance Name or device name. Stop and ask when either is missing or the mapping is ambiguous.

## Build one request per volume

Set each new snapshot's `Name` tag to:

```text
{EC2 Name tag value}-{BlockDeviceMappings[].DeviceName}
```

Preserve the device name exactly, including `/` characters. Use the source volume ID to maintain the association. For example: `<instance-name>-/dev/xvda`.

Use `aws ec2 create-snapshot` once per volume so every snapshot receives its own Name. Do not use a shared `create-snapshots` TagSpecifications Name across all volumes. Include `Name` in the creation request, not as an unapproved later retagging step.

Apply any additional workflow-specific tags only after their exact keys and values have been confirmed.

Example request shape:

```sh
aws ec2 create-snapshot \
  --profile <profile> --region <region> \
  --volume-id <volume-id> \
  --description '<confirmed description>' \
  --tag-specifications '[{"ResourceType":"snapshot","Tags":[{"Key":"Name","Value":"<EC2 Name>-<device name>"},{"Key":"<confirmed-tag-key>","Value":"<confirmed-tag-value>"}]}]' \
  --output json --no-cli-pager
```

Prefer argument arrays and generated JSON in scripts instead of shell interpolation. Record the planned source mapping before creation and the returned snapshot ID afterward. Prevent blind duplicate reruns; after an uncertain response, query by recorded identifiers and description before deciding how to recover.

Do not perform a dry run unless the user explicitly asks for one. Do not make dry-run success a prerequisite in new or reused scripts.

## Apply with environment-specific approval

Apply changes only in `dev → tst → prd` order. Immediately before each environment, state:

- target profiles, verified accounts, and region
- exact instance and volume counts
- tags and other requested changes
- expected effects, including snapshot storage cost
- consistency limitations

Obtain explicit approval for that environment only. Approval of the overall task or an earlier environment does not approve later environments. After an environment is approved, do not ask again unless its target or impact changes.

Do not stop instances, quiesce applications, detach volumes, alter permissions, delete snapshots, or make other changes unless separately requested and approved. Online EBS snapshots do not by themselves guarantee application consistency or cross-instance point-in-time consistency.

## Verify before continuing

After creation, query only the returned snapshot IDs and verify:

- owner account and region
- source volume ID
- per-volume `Name`
- every other confirmed tag
- snapshot state, requiring `completed` for success

Treat `pending` as incomplete, not failed or successful. Polling may retry read-only status checks after transient network or throttling errors, but never automatically repeat a creation request. Stop on snapshot error, identity or permission failure, or source/tag mismatch.

Record commands, results, and validation in the task directory without secrets. Do not report success unless verified. Do not request approval for the next environment when the current environment failed or validation is incomplete.
