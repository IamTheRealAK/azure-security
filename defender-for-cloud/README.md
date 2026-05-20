# Microsoft Defender for Cloud — CSPM and CWPP patterns

Defender for Cloud (DfC) is the native Azure CSPM and workload-protection platform. Most regulated-industry tenants deploy DfC and then never tune it past the defaults — the result is a posture-score dashboard with limited operational value. This chapter is the tuning layer.

## Contents

- [`mcsb-tuning-guide.md`](./mcsb-tuning-guide.md) — high-leverage tuning notes for the Microsoft Cloud Security Benchmark default initiative
- [`regulatory-compliance-onboarding.md`](./regulatory-compliance-onboarding.md) — how to add the regulatory frameworks (NIST 800-53, FedRAMP Moderate, PCI DSS 4.0, HIPAA / HITRUST, ISO 27001) that ship as built-in initiatives, and how to interpret the compliance dashboard correctly

## Operating principles

1. **MCSB is the floor, not the ceiling.** The built-in MCSB initiative gives you a starting posture score in under an hour. Real coverage requires layering the regulatory framework relevant to the workload (PCI for payment, HIPAA for PHI, FedRAMP for federal-adjacent) plus custom initiatives for organization-specific controls — see [`../iac-guardrails/`](../iac-guardrails).
2. **Posture score is a process metric, not a risk metric.** A 87% compliance score means 87% of the framework's prescriptive controls are met. It does not mean 87% of breach exposure is mitigated. Treat the score as movement-over-time data, not a board-level number.
3. **Defender plans are workload-specific.** Defender for Servers, Defender for Containers, Defender for Storage, Defender for App Service, Defender for SQL — each is a separate plan with separate pricing and separate detection coverage. Enable selectively against the actual workload mix.
4. **Recommendations are inputs to remediation tickets, not the remediation itself.** A recommendation closure without evidence of the underlying change is theater. Ticket the recommendation, remediate via IaC, close the ticket with the IaC commit reference.

## Regulatory frameworks in DfC

DfC ships compliance dashboards for these frameworks out of the box. Onboard the ones that apply:

- Microsoft Cloud Security Benchmark v1 (enabled by default)
- CIS Microsoft Azure Foundations Benchmark v1.4.0 / v2.0.0
- NIST SP 800-53 Rev 5 (Low, Moderate, High baselines)
- FedRAMP Moderate / High
- PCI DSS v4
- HIPAA HITRUST
- ISO 27001:2013 / ISO 27002:2022
- SWIFT CSCF v2024
- SOC 2 Type 2

Adding a framework is one click in the DfC portal but the resulting score is meaningless until you act on the failed assessments and dispute the unmappable ones.

## References

- Microsoft Cloud Security Benchmark (MCSB) v1 documentation
- Defender for Cloud documentation — Regulatory compliance dashboard
- CIS Microsoft Azure Foundations Benchmark
