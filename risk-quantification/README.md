# Risk quantification — FAIR Loss Exceedance Curve generator

Translating control gaps into dollarized loss exposure is the artifact that moves capital. CISO conversations open with maturity tiers. CFO conversations require a number. This chapter is the bridge.

## What's in here

- [`fair_loss_exceedance.py`](./fair_loss_exceedance.py) — Monte Carlo simulation generating an annualized loss exceedance curve from FAIR inputs (Threat Event Frequency, Vulnerability, Primary Loss Magnitude, Secondary Loss Magnitude). Outputs the curve as CSV and as a matplotlib PNG.
- [`sample-inputs.json`](./sample-inputs.json) — illustrative input set for a "ransomware against a Fortune 500 healthcare provider" scenario.

## Usage

```bash
# install dependencies
python3 -m venv .venv
source .venv/bin/activate
pip install numpy matplotlib

# generate a curve from the sample scenario
python3 fair_loss_exceedance.py --inputs sample-inputs.json --iterations 100000 --output curve.png --csv curve.csv
```

## What FAIR Is and Isn't

FAIR (Factor Analysis of Information Risk, Open Group standard) is not a control framework. It is a quantitative model that converts loss-event factors into a probability distribution of annualized loss. The output answers questions like:

- "What is the 95th percentile annualized loss for our top-10 risk scenarios?"
- "If we invest $X in this control, how much does the Loss Exceedance Curve shift?"
- "Should we transfer the residual risk via cyber insurance, and at what coverage limit?"

FAIR does not replace NIST CSF or ISO 27001. It complements them — NIST and ISO describe controls; FAIR quantifies the loss that the controls reduce.

## Inputs

Each scenario requires four distributions (typically PERT — minimum, most likely, maximum):

| Factor | Definition |
|---|---|
| `tef` — Threat Event Frequency | Events per year (e.g., 0.1 to 2 ransomware attempts/year) |
| `vuln` — Vulnerability | Probability that an attempt succeeds given current controls (0.0–1.0) |
| `plm` — Primary Loss Magnitude | Direct loss given a successful event (USD per event) |
| `slm` — Secondary Loss Magnitude | Liability, fines, reputational loss given a successful event (USD per event) |

Loss Event Frequency = TEF × Vuln. Loss Magnitude = PLM + SLM. Annualized Loss = LEF × LM.

## Outputs

- **CSV**: `(loss_threshold_usd, probability_of_exceeding)` pairs across the simulation range
- **PNG**: log-scale Loss Exceedance Curve plotted with the 50th, 90th, 95th, and 99th percentile loss values annotated

This is the artifact that goes into the CISO + CFO + CRO joint briefing. It is the closing slide of the board deck for the "how much should we spend on cybersecurity" conversation.

## References

- The Open Group Standard for Risk Taxonomy (O-RT) and Risk Analysis (O-RA) — FAIR canonical reference
- FAIR Institute — community materials and case studies
- NIST IR 8286 series — Integrating Cybersecurity and Enterprise Risk Management
