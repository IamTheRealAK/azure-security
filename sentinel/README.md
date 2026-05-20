# Microsoft Sentinel — analytics rules and hunting queries

Detection-as-code patterns for Microsoft Sentinel. Tuned for noise reduction and analyst-actionability — every rule maps to a MITRE ATT&CK technique, names a default response playbook, and ships with the queryFrequency / queryPeriod / threshold parameters I'd start with in a regulated-industry tenant.

## Layout

- [`analytics-rules/`](./analytics-rules) — scheduled analytics rules in YAML, compatible with the Azure-Sentinel community repo schema. Each file can be deployed via the Sentinel content hub, the `azurerm_sentinel_alert_rule_scheduled` Terraform resource, or the `Microsoft.SecurityInsights/alertRules` ARM resource.
- [`hunting-queries/`](./hunting-queries) — KQL hunting queries. Not for scheduled alerting — for analyst-driven investigation.

## Operating principles

1. **Every alert ends in an action.** If the alert closes as "noise" more than 30% of the time over two weeks, the rule is wrong — either the threshold, the entity scoping, or the data source. Tune, don't suppress.
2. **MITRE mapping is the schema, not the decoration.** Every rule cites the ATT&CK technique it detects. Coverage gaps are visible in the MITRE workbook.
3. **Entity mapping over text matching.** Every rule maps Account, IP, Host, URL, FileHash entities so downstream incident grouping and SOAR enrichment work correctly.
4. **Severity reflects business impact, not technical severity.** A high-severity alert pages someone. A medium-severity alert opens a ticket. Calibrate accordingly.

## Rules in this set

| File | What it detects | Severity | MITRE |
|---|---|---|---|
| [`entra-privileged-role-assignment.yaml`](./analytics-rules/entra-privileged-role-assignment.yaml) | Tier-0 Entra role activated or assigned outside business hours | High | T1078.004 (Cloud Accounts) |
| [`break-glass-account-signin.yaml`](./analytics-rules/break-glass-account-signin.yaml) | Any sign-in by a designated break-glass account | High | T1078 (Valid Accounts) |
| [`storage-public-blob-exposure.yaml`](./analytics-rules/storage-public-blob-exposure.yaml) | Azure Storage account or blob container set to public access | Medium | T1530 (Data from Cloud Storage Object) |
| [`impossible-travel-signin.yaml`](./analytics-rules/impossible-travel-signin.yaml) | Same user signing in from two geographic locations faster than feasible travel | Medium | T1078.004 (Cloud Accounts) |

## Hunting queries

| File | What it surfaces |
|---|---|
| [`credential-spray-detection.kql`](./hunting-queries/credential-spray-detection.kql) | Low-and-slow credential spray patterns — high failed-sign-in count distributed across many user accounts from a single source IP or ASN |

## Data sources required

- **AzureActiveDirectory** connector — for `SigninLogs` and `AuditLogs`
- **AzureActivity** connector — for `AzureActivity`
- **Storage account diagnostic settings** — sending to Log Analytics workspace for `StorageBlobLogs`
