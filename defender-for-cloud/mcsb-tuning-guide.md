# MCSB tuning guide — high-leverage adjustments

The Microsoft Cloud Security Benchmark (MCSB) v1 is the default policy initiative assigned to every Azure subscription via Defender for Cloud. It maps to ~200 Azure Policy aliases across the control domains below. Default assignment ships every policy at its default effect — usually `AuditIfNotExists` — which is the right place to start but not the right place to stay.

## Control domains in MCSB v1

| Domain | What it covers |
|---|---|
| Network Security (NS) | NSG, Azure Firewall, DDoS, Private Endpoint, public exposure |
| Identity Management (IM) | Entra ID, MFA, conditional access, service principal hygiene |
| Privileged Access (PA) | PIM, just-in-time, managed identity preference |
| Data Protection (DP) | Encryption at rest / in transit, customer-managed keys, TLS minimum versions |
| Asset Management (AM) | Resource inventory, tagging, resource locks |
| Logging and Threat Detection (LT) | Diagnostic settings, Defender plan enablement, Sentinel integration |
| Incident Response (IR) | Defender alert review, response playbook readiness |
| Posture and Vulnerability Management (PV) | Recommendation lifecycle, patching, secure score trajectory |
| Endpoint Security (ES) | Defender for Endpoint, anti-malware, EDR |
| Backup and Recovery (BR) | Azure Backup, geo-replication, restore testing |
| DevOps Security (DS) | DevOps connector, IaC scanning, branch protection |
| Governance and Strategy (GS) | Naming, tagging policy, resource lifecycle |

## Tuning priorities, in order

### 1. Diagnostic settings everywhere (LT domain)

The single biggest gap in most tenants is missing diagnostic settings on resources DfC and Sentinel rely on for telemetry. Without diagnostic settings exporting to a Log Analytics workspace, Sentinel analytics rules have no data to query.

- Audit assignment: "Diagnostic settings should be enabled" series of policies, one per resource type
- Effect: promote critical resource types (Key Vault, Storage, SQL, App Service, AOAI) from Audit to DeployIfNotExists with a default workspace target
- Verification: query `Heartbeat` and `AzureDiagnostics` for the resource ID — if absent, diagnostic settings are missing

### 2. Public exposure denies (NS + DP domains)

Public-network exposure is the highest-impact preventive category. Move from audit to deny:

- "Storage accounts should disable public network access" → Deny
- "Storage account public access should be disallowed" → Deny
- "Azure Key Vaults should disable public network access" → Deny (for production scope)
- "App Service should disable public network access" → Audit then Deny per workload
- "Azure Cognitive Services accounts should disable public network access" → Deny (covers AOAI)

See [`../iac-guardrails/`](../iac-guardrails) for the Bicep authoring of these as custom policies in a single initiative.

### 3. Encryption defaults (DP domain)

- "Storage accounts should use customer-managed key for encryption" → Audit; require for regulated workloads via tag-scoped assignment
- "Transparent Data Encryption on SQL databases should be enabled" → DeployIfNotExists
- "OS and data disks should be encrypted with a customer-managed key" → Audit at Management Group; Deny in regulated subscriptions

### 4. Identity hygiene (IM + PA domains)

- "MFA should be enabled on accounts with owner permissions" → AuditIfNotExists
- "Service Fabric clusters should only use Azure Active Directory for client authentication" → Audit
- "Audit usage of custom RBAC rules" → Audit; reviewed monthly
- "A maximum of 3 owners should be designated for your subscription" → Audit

### 5. Defender plan coverage (LT domain)

Per-workload Defender plans:

- Defender for Servers Plan 2 (includes vulnerability assessment + Defender for Endpoint) — enable on all subscriptions with VMs
- Defender for Storage — enable on all subscriptions with storage accounts containing customer or PII data
- Defender for Key Vault — enable on all subscriptions
- Defender for Resource Manager — enable at tenant level for control-plane anomaly detection
- Defender for DNS — enable for DNS exfiltration / C2 detection
- Defender for Containers — enable on subscriptions with AKS or Azure Container Registry workloads

## Cadence

- Weekly: review new and reactivated recommendations
- Monthly: secure score trajectory review with workload owners; tag-scoped recommendation triage
- Quarterly: policy assignment review — promote audit to deny where mature; exception cleanup

## References

- Microsoft Cloud Security Benchmark v1 documentation
- Defender for Cloud — Security recommendations reference
