# Entra ID Zero Trust — baseline policy set

Identity-layer guardrails for an Azure tenant operating under NIST SP 800-207 Zero Trust principles. Conditional Access (CA) policies are the enforcement point where Zero Trust principles "verify explicitly," "use least privilege access," and "assume breach" become real for every authentication.

## Sequencing

Order matters. Deploy in this sequence:

1. **Report-only first.** Every policy in this directory ships with `"state": "enabledForReportingButNotEnforced"`. Enable for 7–14 days, validate sign-in impact in the Entra sign-in logs, then flip to `"enabled"`.
2. **Break-glass exclusion accounts first.** Before enabling any CA policy in enforcement mode, confirm two break-glass accounts exist, are excluded from every policy, and are monitored via a high-severity Sentinel alert on sign-in. Sample alert: [`../sentinel/analytics-rules/break-glass-account-signin.yaml`](../sentinel/analytics-rules/break-glass-account-signin.yaml).
3. **Block legacy auth first.** Legacy authentication protocols (POP, IMAP, SMTP AUTH, older Office clients) bypass MFA. Block them before requiring MFA, or the MFA requirement is bypassable.
4. **MFA everywhere next.** Once legacy auth is blocked, require MFA for all users on all cloud apps.
5. **Risk-based controls third.** Layer Identity Protection sign-in risk and user risk policies on top.
6. **Device compliance for admins and sensitive apps fourth.** Require compliant or Hybrid AAD-joined device for privileged role sign-in and high-value resource access.

## Policies in this set

| File | Intent | NIST 800-207 tenet |
|---|---|---|
| [`01-block-legacy-authentication.json`](./conditional-access/01-block-legacy-authentication.json) | Block any client using legacy auth protocols | Verify explicitly |
| [`02-require-mfa-all-users.json`](./conditional-access/02-require-mfa-all-users.json) | Require MFA for all users on all cloud apps | Verify explicitly |
| [`03-require-compliant-device-admins.json`](./conditional-access/03-require-compliant-device-admins.json) | Require compliant or Hybrid AAD-joined device for admin role sign-in | Use least privilege access |
| [`04-block-high-risk-signins.json`](./conditional-access/04-block-high-risk-signins.json) | Block sign-ins where Identity Protection sign-in risk = High | Assume breach |

## Deployment

Conditional Access policies are managed via Microsoft Graph. Sample deployment via Graph PowerShell:

```powershell
Connect-MgGraph -Scopes "Policy.ReadWrite.ConditionalAccess","Policy.Read.All"

$policyJson = Get-Content -Path ./conditional-access/01-block-legacy-authentication.json -Raw
New-MgIdentityConditionalAccessPolicy -BodyParameter ($policyJson | ConvertFrom-Json -AsHashtable)
```

For production, deploy via Bicep using the `Microsoft.Graph/conditionalAccessPolicies@beta` resource type, or via Terraform with the `azuread_conditional_access_policy` resource.

## PIM baseline

Privileged Identity Management (PIM) sits alongside Conditional Access. See [`pim-baseline.md`](./pim-baseline.md) for the activation requirements baseline I deploy for Global Administrator, Privileged Role Administrator, and other tier-0 roles.

## References

- NIST SP 800-207 — Zero Trust Architecture
- Microsoft Zero Trust Deployment Guide for Identity
- Microsoft Cloud Security Benchmark (MCSB) — Identity Management family
- CIS Microsoft Azure Foundations Benchmark — Section 1 (Identity and Access Management)
