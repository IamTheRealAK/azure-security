# IaC guardrails — Azure Policy authored in Bicep

Policy-as-code is prevention. Runtime detection is recovery. This chapter is the preventive layer — deny / audit / modify policies that catch the most common control gaps at deploy-time, before the resource ever exists in the runtime estate.

## Layout

- [`policies/`](./policies) — individual policy definitions in Bicep.
- [`initiative-zerotrust-baseline.bicep`](./initiative-zerotrust-baseline.bicep) — policy set definition (initiative) bundling the policies below into a single assignable baseline.

## Policies in this set

| File | Effect | What it prevents |
|---|---|---|
| [`policies/deny-public-storage.bicep`](./policies/deny-public-storage.bicep) | Deny | Creating a Storage account with `allowBlobPublicAccess = true` or `publicNetworkAccess = Enabled` |
| [`policies/deny-unencrypted-disks.bicep`](./policies/deny-unencrypted-disks.bicep) | Deny | Creating a managed disk without encryption at rest (CMK or PMK) |
| [`policies/require-private-endpoint-keyvault.bicep`](./policies/require-private-endpoint-keyvault.bicep) | Audit | Key Vault deployed without private endpoint or with public network access enabled |

## Deployment

Policies and the initiative are scoped to a Management Group in production. Sample deployment:

```bash
az deployment mg create \
  --management-group-id <mg-id> \
  --location eastus \
  --template-file initiative-zerotrust-baseline.bicep \
  --parameters managementGroupId=<mg-id>
```

Assign the initiative to the target scope (Management Group or Subscription) after creation, then run a remediation task for resources flagged as non-compliant.

## Operating principles

1. **Deny at deploy-time, not runtime.** A Deny policy catches drift before the resource exists. A runtime remediation rewrites the resource after exposure has already started.
2. **Audit before deny.** Roll new policies out as `Audit` for 7–14 days, review the non-compliance report, fix exceptions, then promote to `Deny`.
3. **Exceptions via policy exemptions, not policy deletion.** Document the exemption rationale and review at expiry.

## References

- Microsoft Cloud Security Benchmark (MCSB) v1 — covers ≈ 200 Azure Policy aliases mapped to the benchmark controls
- CIS Microsoft Azure Foundations Benchmark v2 — built-in policy initiative in Defender for Cloud
- NIST SP 800-53 Rev 5 (Low / Moderate / High baselines) — built-in policy initiatives
- FedRAMP Moderate — built-in policy initiative
