# azure-security

Practitioner-led reference patterns for securing Azure environments — Defender for Cloud, Microsoft Sentinel, Entra ID Zero Trust, AI platform security, IaC guardrails, and risk quantification.

Patterns are pulled from real client engagements (Fortune 500, financial services, healthcare, life sciences) and refactored for public reference. Each chapter is independently usable.

## Chapters

| Chapter | What it covers |
|---|---|
| [`defender-for-cloud/`](./defender-for-cloud) | CSPM custom policies, regulatory compliance baselines, MCSB tuning |
| [`sentinel/`](./sentinel) | Analytics rules, KQL hunting queries, detection-as-code patterns |
| [`entra-zero-trust/`](./entra-zero-trust) | Conditional Access policy set, PIM baseline, identity guardrails aligned to NIST SP 800-207 |
| [`ai-security/`](./ai-security) | Azure OpenAI / AI Foundry secure baseline, NIST AI RMF control mapping, prompt-injection detection |
| [`iac-guardrails/`](./iac-guardrails) | Azure Policy assignments authored in Bicep — deny / audit / modify patterns for storage, disks, Key Vault, networking |
| [`risk-quantification/`](./risk-quantification) | FAIR Loss Exceedance Curve generator — Monte Carlo simulation in Python for translating control gaps into dollarized loss exposure |
| [`reference-architectures/`](./reference-architectures) | Target-state architectures — Zero Trust Azure landing zone, secure analytics platform, AI workload reference |

## Operating principles

These are the rules I hold to in delivery. They show up in every artifact in this repo.

1. **Risk in dollars, not posture scores.** A maturity tier is a process metric. A loss exceedance curve is a risk metric. CISOs and CFOs allocate capital against the second.
2. **Identity is the control plane.** Network segmentation enforces; identity decides. Sequence identity work before segmentation work or the segmentation has nothing to enforce against.
3. **Detection is a product, not a tool deployment.** SIEM and SOAR are a foundation. Use-case engineering, playbook iteration, and analyst-tuning telemetry are the discipline that makes the foundation useful.
4. **AI as force multiplier, not replacement.** Three non-negotiable gates on any GenAI output reaching a client artifact — bias check on regulatory interpretation, hallucination check against source documents, and full source-traceability.
5. **IaC over runtime drift.** Every guardrail is policy-as-code. Runtime remediation is recovery, not prevention.

## Frameworks referenced

NIST CSF · NIST SP 800-53 · NIST SP 800-207 (Zero Trust) · NIST AI RMF · ISO/IEC 27001 · ISO/IEC 27002 · CSA Cloud Controls Matrix · CIS Microsoft Azure Foundations Benchmark · Microsoft Cloud Security Benchmark (MCSB) · Microsoft Zero Trust Maturity Model · HIPAA · HITRUST · PCI DSS · FedRAMP · CMMC · GDPR · EU AI Act

## License

MIT — see [`LICENSE`](./LICENSE). Use freely. Attribution appreciated but not required.

## Contact

AK | Cloud Security and Cybersecurity Advisory
GitHub: [@IamTheRealAK](https://github.com/IamTheRealAK)
