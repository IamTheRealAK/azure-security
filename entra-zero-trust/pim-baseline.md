# PIM activation baseline — tier-0 roles

Privileged Identity Management (PIM) settings I apply to Entra ID tier-0 roles in regulated-industry tenants. These work alongside the Conditional Access policy set in [`conditional-access/`](./conditional-access).

## Tier-0 roles in scope

| Role | Template ID |
|---|---|
| Global Administrator | `62e90394-69f5-4237-9190-012177145e10` |
| Privileged Role Administrator | `e8611ab8-c189-46e8-94e1-60213ab1f814` |
| Security Administrator | `194ae4cb-b126-40b2-bd5b-6091b380977d` |
| Conditional Access Administrator | `b1be1c3e-b65d-4f19-8427-f6fa0d97feb9` |
| Exchange Administrator | `29232cdf-9323-42fd-ade2-1d097af3e4de` |
| SharePoint Administrator | `f28a1f50-f6e7-4571-818b-6a12f2af6b6c` |
| User Administrator | `fe930be7-5e62-47db-91af-98c3a49a38b1` |
| Application Administrator | `9b895d92-2cd3-44c7-9d02-a6ac2d5ea5c3` |
| Cloud Application Administrator | `158c047a-c907-4556-b7ef-446551a6b5f7` |

## Assignment settings

- **Eligible assignments only.** No active assignments except break-glass.
- **Maximum eligible assignment duration:** 6 months. Recertify at renewal.
- **Allow permanent eligible assignment:** disabled.

## Activation settings

- **Maximum activation duration:** 4 hours.
- **Require justification on activation:** yes.
- **Require ticket on activation:** yes (ServiceNow / Jira ticket ID).
- **Require MFA on activation:** yes (enforced via separate auth context).
- **Require approval to activate:** yes for Global Administrator, Privileged Role Administrator, and Security Administrator. Approver = a different tier-0 admin from a separate identity governance group.
- **Notifications:** activation event sent to security operations distribution list and to the Sentinel ingestion connector.

## Sign-in conditions during active role

Active role-holders must satisfy [`CA003`](./conditional-access/03-require-compliant-device-admins.json) — compliant or Hybrid-joined device + MFA — for any sign-in while the role is active.

## Auditing

- PIM role activation events flow into the Entra audit log and into Microsoft Sentinel via the AzureActiveDirectory data connector.
- See [`../sentinel/analytics-rules/entra-privileged-role-assignment.yaml`](../sentinel/analytics-rules/entra-privileged-role-assignment.yaml) for the analytics rule that fires on tier-0 role activation outside business hours.
- Monthly access review on all eligible assignments. Reviewer = role owner peer + security operations lead. Removal threshold = 90 days inactive.

## References

- Microsoft Entra Privileged Identity Management documentation
- NIST SP 800-207 — Zero Trust Architecture (least privilege access tenet)
- CIS Microsoft Azure Foundations Benchmark — Section 1.20–1.23 (PIM controls)
