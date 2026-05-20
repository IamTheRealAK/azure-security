# Zero Trust Azure Landing Zone — target-state architecture

## Scope, assumptions, in-and-out

**Scope.** A new or in-flight Azure landing zone for an enterprise migrating workloads to Azure under regulated-industry constraints (financial services, healthcare, life sciences, public-sector-adjacent).

**Named actors.**
- *Workload owner* — application team deploying into the landing zone
- *Platform team* — owns identity, network, governance, shared services
- *SecOps* — owns Sentinel, Defender for Cloud, incident response
- *Cloud governance* — owns Azure Policy initiative assignments, compliance dashboards
- *External users* — partner federations, B2B guests, customer identity
- *Threat actor* — initial access via credential compromise, supply-chain compromise, public-network exposure

**Named assets.**
- Production data zone — PII, PHI, PCI, regulated content
- Non-production data zone — synthetic data, masked extracts
- Shared services — Key Vault, Log Analytics, Sentinel, Entra ID
- Identity store — Entra ID tenant, identity governance objects, PIM-eligible role assignments

**Threat assumptions.**
- Credential compromise is the highest-frequency initial access vector (Verizon DBIR pattern)
- Public network exposure of storage / DB / Key Vault is the highest-impact data-exfiltration vector
- Lateral movement post-compromise depends on flat identity privilege and flat network segmentation
- Supply chain compromise of CI/CD pipelines is rising-frequency, low-detection

**Out of scope** for this architecture: endpoint-side controls beyond Defender for Endpoint enrollment, application-layer security testing (SAST/DAST), data classification tooling (Microsoft Purview is a peer architecture).

## Architecture layers

### Identity layer — the control plane

- Single Entra ID tenant. No fragmented sub-tenants.
- All human users authenticate via Entra ID. No local accounts in any subscription except break-glass.
- All workload identities authenticate via managed identity. No service principal keys in code.
- Conditional Access policy set (see [`../entra-zero-trust/`](../entra-zero-trust/)) enforces — block legacy auth, require MFA all users, require compliant device for admins, block high sign-in risk.
- PIM-eligible assignments only for tier-0 roles. Active assignments limited to break-glass.
- Identity Protection enabled. Risk-based policies operating in enforcement mode.

**Verification:** sign-in volume from legacy auth protocols should be zero within 7 days of CA001 enforcement. Identity Protection sign-in risk events of severity High should produce a Sentinel incident within 5 minutes via the analytics rule set in [`../sentinel/analytics-rules/`](../sentinel/analytics-rules/).

### Network layer — segmentation and exposure control

- Hub-and-spoke topology. Hub contains shared services (Azure Firewall, ExpressRoute / VPN gateway, DNS), spokes contain workloads.
- No public IP on workload subnets except via Azure Front Door / Application Gateway with WAF.
- Private Endpoint required for Storage, Key Vault, SQL, Cosmos DB, Azure OpenAI in production scope. Public network access disabled.
- Network Security Groups deny-by-default. Allow rules scoped to specific source service tags or subnets.
- Azure Firewall Premium for egress filtering on workload spokes. TLS inspection enabled for non-encrypted-payload destinations.

**Verification:** "Storage accounts should disable public network access" should report 100% compliant in the Defender for Cloud Regulatory compliance dashboard. Any deviation generates a Sentinel incident via the analytics rule in [`../sentinel/analytics-rules/storage-public-blob-exposure.yaml`](../sentinel/analytics-rules/storage-public-blob-exposure.yaml).

### Workload layer — secure deployment

- All deployment via IaC. Manual portal changes disabled via Azure Policy for production scope.
- IaC pipelines run in dedicated DevOps subscriptions with managed identity scoped to specific RGs.
- Pipeline secrets in Key Vault, not in pipeline variables.
- IaC guardrail initiative (see [`../iac-guardrails/initiative-zerotrust-baseline.bicep`](../iac-guardrails/initiative-zerotrust-baseline.bicep)) assigned at Management Group scope.
- Defender for Cloud Defender plans enabled per workload type (Servers Plan 2, Storage, Key Vault, Resource Manager, DNS, Containers where applicable).

**Verification:** secure score trajectory monitored monthly; >80% MCSB compliance required before workload promotion to production. Any new Azure Policy initiative assignment generates an audit-log event surfaced in Sentinel.

### Data layer — classification and protection

- Data classification labels on storage accounts and databases (Microsoft Purview integration).
- Customer-managed keys for storage and SQL in production scope. Key Vault HSM-backed in regulated subscriptions.
- TLS 1.2 minimum on all data services. TLS 1.3 where supported.
- Diagnostic settings on every data resource exporting to Log Analytics for Sentinel detection coverage.
- Data exfiltration controls — Defender for Storage with malware scanning enabled; Defender for SQL with vulnerability assessment enabled.

**Verification:** Defender for Storage and Defender for SQL plans report enabled status across 100% of in-scope resources. Encryption-at-rest assessments report 100% compliant.

### Detection and response layer

- Microsoft Sentinel as the SIEM. Data connectors: Entra ID, Azure Activity, Defender for Cloud, Defender for Endpoint, Azure DDoS, Azure Firewall, Microsoft Threat Intelligence.
- Analytics rules — the set in [`../sentinel/analytics-rules/`](../sentinel/analytics-rules/) plus the Microsoft-Sentinel community gallery curated for the workload mix.
- Automation rules and SOAR playbooks for the top 5 incident types: credential compromise, public storage exposure, tier-0 role activation, ransomware indicator, impossible travel.
- Threat hunting on a quarterly cadence using the hunting queries set.
- Incident response playbook tabletop-exercised twice yearly.

**Verification:** Sentinel MTTD < 10 minutes for high-severity incidents; MTTR < 4 hours for credential-compromise patterns. Quarterly purple-team exercise confirms detection coverage.

## Residual risk and compensating controls

What this architecture does not cover, and how the program layer addresses it:

- **Endpoint compromise beyond Defender for Endpoint.** Compensating control: managed EDR with 24x7 monitoring, threat-hunting bench.
- **Insider threat.** Compensating control: UEBA via Sentinel Identity Protection signals; access reviews quarterly; privileged session recording for tier-0 actions.
- **Application-layer vulnerabilities.** Compensating control: SAST/DAST in pipelines, dependency scanning, runtime application self-protection where applicable.
- **Cyber supply chain (third-party SaaS, OSS dependencies).** Compensating control: third-party risk management program, SBOM for OSS, vendor security review process.
- **AI-specific risks (prompt injection, data leakage via model output, model extraction).** Compensating control: see [`../ai-security/`](../ai-security/) chapter for the AI workload baseline.

## References

- Microsoft Cloud Adoption Framework — Enterprise-scale landing zone
- Microsoft Zero Trust Deployment Guides — Identity / Endpoint / Application / Network / Infrastructure / Data
- NIST SP 800-207 — Zero Trust Architecture
- CISA Zero Trust Maturity Model v2.0
