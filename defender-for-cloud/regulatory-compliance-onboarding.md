# Regulatory compliance dashboards — onboarding and operating playbook

Defender for Cloud ships compliance dashboards for major regulatory frameworks. Onboarding is one click. Operating the dashboard correctly is the work.

## Onboarding sequence

1. Identify the regulatory frameworks in scope for the workload: PCI DSS for payment, HIPAA HITRUST for PHI, FedRAMP Moderate / High for federal-adjacent, NIST 800-53 for general regulated, ISO 27001 for international, SWIFT CSCF for financial messaging, SOC 2 Type 2 for SaaS service organizations.
2. In Defender for Cloud → Regulatory compliance → Manage compliance policies, assign the built-in initiative for each in-scope framework to the relevant scope (Management Group preferred over Subscription).
3. Set assignment parameters where required (e.g., FedRAMP Moderate requires the workspace region and a tag-based scoping for in-scope vs. out-of-scope resources).
4. Allow 24 hours for the first compliance evaluation to complete.

## How to read the compliance score correctly

The compliance dashboard shows percentage of *automatable* controls passing assessment, not percentage of total framework controls.

Frameworks contain controls that cannot be automatically evaluated by Azure — policy documents, organizational processes, training records, physical security. These show as "Manual" or "Customer responsibility" assessments and are not counted in the percentage.

A 90% compliance score means 90% of the *automatable* controls are passing. It does not mean 90% of the framework is satisfied. The manual controls require a documented evidence-collection process separate from the dashboard.

## Operating cadence

| Cadence | Activity |
|---|---|
| Weekly | Triage new failed assessments. Open remediation tickets with named owners. |
| Monthly | Compliance score trajectory review. Workload-owner remediation status. |
| Quarterly | Manual control evidence collection refresh. Map any new framework version changes. |
| Annually | Full compliance audit cycle. Re-baseline the manual control inventory. |

## Common pitfalls

- **Treating the dashboard as the audit.** It is not. It is one of many inputs to the audit.
- **Disputing failures without evidence.** A failed assessment can be marked as exempt only with a documented compensating control or accepted risk. Exemptions expire on a review date.
- **Onboarding frameworks not in scope.** Each onboarded framework adds dashboard noise. Onboard only what the workload actually has to demonstrate.
- **Ignoring manual controls.** Manual controls are typically where audit findings cluster. Evidence collection for these is a separate program from the technical-control dashboard.

## Framework-specific notes

- **PCI DSS 4.0** — applies to the cardholder data environment (CDE). Scope-segmentation diagrams must be on file. Quarterly internal scans, annual external ASV scan, annual penetration test.
- **HIPAA HITRUST** — HITRUST CSF v11 maps to HIPAA Security Rule. Pursue HITRUST r2 or i1 assessment via an external assessor; the DfC dashboard is preparatory, not certifying.
- **FedRAMP Moderate / High** — requires 3PAO assessment for ATO. DfC compliance dashboard supports continuous monitoring (ConMon) phase post-ATO. Inheritance from Azure Government and Azure Commercial PAOs is documented in the Azure FedRAMP package.
- **NIST 800-53 Rev 5** — Low, Moderate, High baselines available as separate initiatives. Tailor based on system categorization (FIPS 199).
- **ISO 27001:2013 / 27002:2022** — the 27002:2022 update reorganized Annex A controls. Both initiatives are available; deploy 27002:2022 for new programs.
- **SOC 2 Type 2** — Trust Services Criteria. The DfC initiative maps technical controls but the service auditor opinion requires evidence beyond the dashboard.

## References

- Defender for Cloud — Regulatory compliance documentation
- NIST SP 800-37 Rev 2 — Risk Management Framework (RMF) for FedRAMP
- PCI Security Standards Council — PCI DSS v4.0 standard
- HITRUST CSF v11 — Common Security Framework
