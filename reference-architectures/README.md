# Reference architectures

Target-state architecture sketches for common Azure security scenarios. These are operating models, not pretty diagrams — identity, network, workload, data layers each with the design decisions and threat assumptions written down.

## Contents

- [`zero-trust-azure-landing-zone.md`](./zero-trust-azure-landing-zone.md) — Zero Trust target-state for an Azure landing zone aligned to Microsoft's Cloud Adoption Framework and NIST SP 800-207

## What makes a reference architecture useful

1. **Scope and assumptions on page one.** Named actors, named assets, threat assumptions, in-scope and out-of-scope. Without this the design choices that follow are unanchored.
2. **Trust boundaries on every diagram.** Network, VPC, identity, data classification per zone. The boundary is the design.
3. **IAM examples with scoped resources, condition keys, explicit deny.** Not just role names — actual access patterns with who-assumes-what under which conditions.
4. **Verification per control.** Every control names how you'll know it's working — "you'll see X in Y log within Z minutes."
5. **Residual risk explicit at the close.** What the architecture does not cover and what the program-layer compensating controls are.
