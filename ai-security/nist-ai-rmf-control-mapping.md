# NIST AI RMF — control mapping for an Azure OpenAI workload

Maps the four NIST AI RMF 1.0 core functions — Govern, Map, Measure, Manage — and the Generative AI Profile (NIST AI 600-1) suggested actions into concrete Azure platform and program controls for an Azure OpenAI workload running in a regulated environment.

Use this as the assessment scaffold when a client asks "are we ready to deploy GenAI under audit." It is not a substitute for the full AI RMF assessment — it is the technical-control overlay that sits underneath the program-level governance work.

## GOVERN — organizational policy, accountability, and oversight

| AI RMF Sub-category | Azure / program control |
|---|---|
| GOVERN-1.1 — legal and regulatory requirements understood and managed | EU AI Act risk classification documented; HIPAA / PCI / SOC 2 / regulator-specific controls mapped per AI use case |
| GOVERN-1.2 — characteristics of trustworthy AI integrated into policies | Responsible AI policy referencing Microsoft Responsible AI Standard v2 as baseline |
| GOVERN-1.3 — accountability roles and responsibilities assigned | Named AI risk owner, model owner, data steward; RACI documented per AI use case |
| GOVERN-2.1 — workforce roles and responsibilities for AI risk management documented | AI risk committee charter; quarterly AI risk review on the agenda |
| GOVERN-3.1 — decision-making related to AI risks throughout lifecycle is informed by diverse perspectives | AI use case intake form with mandatory ethics review for medium / high risk; documented dissent path |
| GOVERN-4.1 — organization documents AI policies and procedures | AI policy, AI standard, AI use-case approval procedure published; version control in policy repository |
| GOVERN-5.1 — engagement with relevant AI actors documented | Vendor AI risk assessment performed before procurement; output documented |
| GOVERN-6.1 — supply chain risks of third-party AI services managed | Microsoft Responsible AI Impact Assessment on file for Azure OpenAI; contractual AI-specific terms reviewed |

## MAP — context and risk identification

| AI RMF Sub-category | Azure / program control |
|---|---|
| MAP-1.1 — context of AI system established | AI use-case documentation: purpose, deployment context, end-users, decision impact |
| MAP-1.2 — interdisciplinary AI actors consulted in context establishment | Sign-off from business owner, security, privacy, legal, compliance before deployment |
| MAP-2.1 — categories of AI risks identified | EU AI Act risk classification (prohibited / high-risk / limited / minimal) documented per use case |
| MAP-2.2 — information about AI system capabilities and limitations documented | Model card on file — capabilities, training data, known limitations, evaluation results |
| MAP-3.1 — AI system benefits, costs, and impacts characterized | Cost-benefit and risk-impact analysis per use case |
| MAP-4.1 — approaches to identifying and assessing AI risks are documented | Threat-model artifacts include AI-specific threats (prompt injection, training data poisoning, model extraction, jailbreaking, data leakage via output) |
| MAP-5.1 — likelihood and magnitude of impact characterized | Quantified risk register entries per AI use case |

## MEASURE — quantitative and qualitative evaluation

| AI RMF Sub-category | Azure / program control |
|---|---|
| MEASURE-1.1 — approaches and metrics for measuring AI risks documented | Evaluation harness documented (e.g., red-team prompts, bias evaluation set, accuracy benchmarks) |
| MEASURE-2.1 — AI system evaluated against documented criteria | Pre-deployment evaluation results filed; post-deployment continuous evaluation cadence defined |
| MEASURE-2.3 — adversarial testing performed | Red-team exercise per OWASP Top 10 for LLM Applications; results documented and remediated |
| MEASURE-2.6 — AI system performance monitored in deployment | Diagnostic settings (RequestResponse + Audit) exporting to Log Analytics; weekly review of quality metrics |
| MEASURE-2.7 — security and resilience evaluated | Prompt-injection detection deployed (see `prompt-injection-detection.kql`); rate-limit and abuse-monitoring telemetry instrumented |
| MEASURE-2.9 — privacy risk evaluated | PII redaction at prompt and response layer; DLP integration for output handling |
| MEASURE-2.10 — fairness and bias evaluated | Bias evaluation set covering protected classes; results documented and mitigated where above threshold |
| MEASURE-3.1 — risks are tracked over time | Risk register updated quarterly per use case |

## MANAGE — prioritization, response, recovery

| AI RMF Sub-category | Azure / program control |
|---|---|
| MANAGE-1.1 — AI risks prioritized based on impact and likelihood | Risk register sorted by quantified loss exposure (FAIR or similar) |
| MANAGE-1.3 — responses to high-priority AI risks documented and approved | Risk treatment plan with named owner, target date, residual risk acceptance |
| MANAGE-2.1 — strategies to maximize AI benefits and minimize harms documented | Per use case: content filter configuration, system prompt baseline, output validation rules |
| MANAGE-2.2 — mechanisms to sustain AI system value over time documented | Drift monitoring on model behavior; retraining or model refresh cadence |
| MANAGE-2.3 — procedures to respond to and recover from AI incidents | AI-specific incident response playbook covering data leakage via output, prompt injection successful, model hallucination harm; tabletop exercised |
| MANAGE-4.1 — post-deployment monitoring plans documented and implemented | Sentinel analytics rules over AOAI RequestResponse logs; user-feedback channel monitored |
| MANAGE-4.3 — communicate AI risks and benefits to relevant AI actors | Board-level AI risk reporting quarterly; user-facing transparency notices |

## EU AI Act crosswalk (high-level)

| EU AI Act requirement | Where it lands |
|---|---|
| Article 9 — risk management system | NIST AI RMF GOVERN + MAP + MEASURE + MANAGE |
| Article 10 — data and data governance | MAP-2.2 (data quality / representativeness documented) + MEASURE-2.9 (privacy) |
| Article 11 — technical documentation | MAP-2.2 (model card) + AOAI deployment template + diagnostic settings |
| Article 12 — record-keeping | Diagnostic settings → Log Analytics → 365-day retention minimum |
| Article 13 — transparency and information to users | User-facing AI notice; system-prompt disclosure where applicable |
| Article 14 — human oversight | MANAGE-2.1 (output validation) + human-in-the-loop checkpoints |
| Article 15 — accuracy, robustness, cybersecurity | MEASURE-2.7 (security) + AOAI hardening baseline (Private Endpoint, CMK, Entra auth) |

## Closing note

NIST AI RMF is voluntary in the US, mandatory in posture for most federal-adjacent and regulated clients, and is the de facto baseline that boards and regulators are referring to when they ask "what is your AI governance program." The EU AI Act is enforceable in stages from 2025–2027 and applies extraterritorially to any organization whose AI output reaches EU users. Both are answered by the same underlying program — done once, mapped to both.
