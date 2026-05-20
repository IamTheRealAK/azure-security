# AI security — Azure OpenAI / AI Foundry baseline

AI workload security has two distinct sides — the platform side (securing the AI service itself, the keys, the data plane, the diagnostic surface) and the model-use side (governing prompt and response handling, detecting prompt injection, mapping to NIST AI RMF and the EU AI Act). This chapter covers both.

## Contents

| File | What it is |
|---|---|
| [`azure-openai-baseline.bicep`](./azure-openai-baseline.bicep) | Bicep template for a hardened Azure OpenAI deployment — private endpoint, Entra-only authentication, customer-managed key encryption, diagnostic settings to Sentinel |
| [`nist-ai-rmf-control-mapping.md`](./nist-ai-rmf-control-mapping.md) | Control mapping from the four NIST AI RMF functions (Govern, Map, Measure, Manage) into concrete Azure platform controls for an Azure OpenAI workload |
| [`prompt-injection-detection.kql`](./prompt-injection-detection.kql) | KQL hunting query against Azure OpenAI diagnostic logs surfacing prompt-injection-pattern requests |

## Operating principles

1. **Key-based auth is a smell.** Azure OpenAI supports Entra ID authentication for every operation, including data-plane (`/completions`, `/chat/completions`). Disable local keys (`disableLocalAuth: true`) and authenticate via managed identity wherever possible.
2. **Private endpoint, not service firewall.** The service firewall is allow-listed IPs. The Private Endpoint is a network-level connection over Azure backbone with no public surface. Production AOAI workloads should sit on a Private Endpoint with `publicNetworkAccess: 'Disabled'`.
3. **Customer-managed key is the audit requirement at most regulated clients.** Platform-managed key is fine for non-regulated workloads. CMK with a Key Vault in the same compliance boundary is the answer for HIPAA, PCI DSS, and most ISO 27001 audit-scope workloads.
4. **Log every prompt and response.** Diagnostic settings export `RequestResponse` and `Audit` to a Log Analytics workspace ingested by Sentinel. Without prompt-level telemetry, prompt-injection and data-exfiltration patterns are invisible.
5. **Model-use governance is policy, not platform.** NIST AI RMF lives at the program layer — model inventory, risk classification, evaluation criteria, incident response for AI-specific harms. The platform controls are necessary but not sufficient. See [`nist-ai-rmf-control-mapping.md`](./nist-ai-rmf-control-mapping.md).

## References

- NIST AI Risk Management Framework (AI RMF 1.0, January 2023) + Generative AI Profile (NIST AI 600-1, July 2024)
- EU AI Act (Regulation 2024/1689) — high-risk AI system requirements
- Microsoft Responsible AI Standard v2
- Azure OpenAI Service security baseline (Microsoft Cloud Security Benchmark)
- OWASP Top 10 for Large Language Model Applications (2025)
