# IaC guardrails — Azure Policy authored in Bicep

Policy-as-code is prevention. Runtime detection is recovery. This chapter is the preventive layer — deny / audit / deployIfNotExists policies that catch the most common control gaps at deploy-time, before the resource ever exists in the runtime estate.

Every policy maps to a recognized control standard. The mapping table below cites CIS Microsoft Azure Foundations Benchmark v2, the Microsoft Cloud Security Benchmark (MCSB), and NIST CSF v2 subcategory for each.

## Layout

- [`policies/`](./policies) — individual policy definitions in Bicep, one per file.
- [`initiative-zerotrust-baseline.bicep`](./initiative-zerotrust-baseline.bicep) — policy set definition (initiative) bundling the policies into a single assignable baseline.

## Policies in this set

| File | Effect | What it prevents | CIS v2 | MCSB | NIST CSF v2 |
|---|---|---|---|---|---|
| [`policies/deny-public-storage.bicep`](./policies/deny-public-storage.bicep) | Deny | Storage account with public blob access or public network access enabled | 3.7, 3.8 | DP-2 | PR.DS-05 |
| [`policies/require-storage-https-only.bicep`](./policies/require-storage-https-only.bicep) | Deny | Storage account without `supportsHttpsTrafficOnly = true` | 3.1 | DP-3 | PR.DS-02 |
| [`policies/require-storage-min-tls12.bicep`](./policies/require-storage-min-tls12.bicep) | Deny | Storage account permitting TLS below 1.2 | 3.15 | DP-3 | PR.DS-02 |
| [`policies/deny-unencrypted-disks.bicep`](./policies/deny-unencrypted-disks.bicep) | Deny | Managed disks without encryption at rest (PMK or CMK) | 7.3 | DP-4 | PR.DS-01 |
| [`policies/require-private-endpoint-keyvault.bicep`](./policies/require-private-endpoint-keyvault.bicep) | Audit | Key Vault with public network access enabled | 8.5 | NS-2 | PR.AC-05 |
| [`policies/require-keyvault-soft-delete.bicep`](./policies/require-keyvault-soft-delete.bicep) | Deny | Key Vault without soft-delete enabled | 8.1 | BR-2 | PR.DS-11 |
| [`policies/require-keyvault-purge-protection.bicep`](./policies/require-keyvault-purge-protection.bicep) | Deny | Key Vault without purge protection enabled | 8.2 | BR-2 | PR.DS-11 |
| [`policies/require-keyvault-diagnostic-settings.bicep`](./policies/require-keyvault-diagnostic-settings.bicep) | DeployIfNotExists | Key Vault without diagnostic settings exporting to Log Analytics | 5.1.5 | LT-4 | DE.CM-01 |
| [`policies/deny-nsg-internet-mgmt-ports.bicep`](./policies/deny-nsg-internet-mgmt-ports.bicep) | Deny | NSG inbound rule allowing 0.0.0.0/0 → SSH/22 or RDP/3389 | 6.1, 6.2 | NS-1, PA-2 | PR.AC-05, PR.IR-01 |
| [`policies/require-nsg-flow-logs.bicep`](./policies/require-nsg-flow-logs.bicep) | AuditIfNotExists | NSG without flow logs enabled | 6.5 | LT-4 | DE.CM-01 |
| [`policies/require-sql-tde.bicep`](./policies/require-sql-tde.bicep) | DeployIfNotExists | Azure SQL Database without Transparent Data Encryption | 4.2.1 | DP-3 | PR.DS-01 |
| [`policies/require-sql-auditing.bicep`](./policies/require-sql-auditing.bicep) | AuditIfNotExists | Azure SQL Server without server-level auditing enabled | 4.1.1 | LT-3 | DE.CM-01 |
| [`policies/require-appservice-https-only.bicep`](./policies/require-appservice-https-only.bicep) | Deny | App Service / Function App without HTTPS-only enforcement | 9.1 | DP-3 | PR.DS-02 |
| [`policies/require-appservice-min-tls12.bicep`](./policies/require-appservice-min-tls12.bicep) | Audit | App Service config permitting TLS below 1.2 | 9.2 | DP-3 | PR.DS-02 |

## NIST CSF v2 subcategory coverage matrix

| Function | Category | Subcategory | Policies that contribute |
|---|---|---|---|
| Protect | Data Security (PR.DS) | PR.DS-01 — data-at-rest protected | deny-unencrypted-disks, require-sql-tde |
| Protect | Data Security (PR.DS) | PR.DS-02 — data-in-transit protected | require-storage-https-only, require-storage-min-tls12, require-appservice-https-only, require-appservice-min-tls12 |
| Protect | Data Security (PR.DS) | PR.DS-05 — confidentiality maintained (incl. against unauthorized data disclosure) | deny-public-storage |
| Protect | Data Security (PR.DS) | PR.DS-11 — backups created / maintained | require-keyvault-soft-delete, require-keyvault-purge-protection |
| Protect | Identity, Auth & Access Control (PR.AC) | PR.AC-05 — network integrity protected via segmentation | require-private-endpoint-keyvault, deny-nsg-internet-mgmt-ports |
| Protect | Identity, Auth & Access Control (PR.AC) | PR.IR-01 — networks and environments protected from unauthorized logical access | deny-nsg-internet-mgmt-ports |
| Detect | Continuous Monitoring (DE.CM) | DE.CM-01 — networks monitored for cybersecurity events | require-keyvault-diagnostic-settings, require-nsg-flow-logs, require-sql-auditing |
| Detect | Adverse Event Analysis (DE.AE) | DE.AE-03 — events correlated across multiple sources | require-nsg-flow-logs |

## Deployment

Policies and the initiative are scoped to a Management Group in production. Sample deployment:

```bash
az deployment mg create \
  --management-group-id <mg-id> \
  --location eastus \
  --template-file initiative-zerotrust-baseline.bicep \
  --parameters managementGroupId=<mg-id> logAnalyticsWorkspaceId=<workspace-resource-id>
```

After definition, assign the initiative to the target scope (Management Group or Subscription) and trigger a compliance scan. For `DeployIfNotExists` policies, create a remediation task to bring existing non-compliant resources into compliance.

## Operating principles

1. **Deny at deploy-time, not runtime.** A Deny policy catches drift before the resource exists. A runtime remediation rewrites the resource after exposure has already started.
2. **Audit before deny.** Roll new policies out as `Audit` for 7–14 days, review the non-compliance report, fix exceptions, then promote to `Deny`.
3. **DeployIfNotExists for telemetry-gap fixes.** Diagnostic settings and auditing posture aren't blocked by Deny — missing telemetry can't trigger Deny. Use DeployIfNotExists with a managed identity and a remediation task to backfill.
4. **Exceptions via policy exemptions, not policy deletion.** Document the exemption rationale and set an expiration review date.
5. **Initiative > individual assignments.** Bundle related policies into an initiative so an entire control family promotes together. Easier to assign, easier to exempt, easier to audit.

## References

- CIS Microsoft Azure Foundations Benchmark v2.0.0 (PDF available via CIS Workbench)
- Microsoft Cloud Security Benchmark (MCSB) v1 — Microsoft Learn
- NIST Cybersecurity Framework v2.0 (NIST CSWP 29, February 2024)
- Azure Policy built-in policy reference — Microsoft Learn
- Azure Policy aliases reference — `az provider show --namespace <namespace> --expand "resourceTypes/aliases"`
