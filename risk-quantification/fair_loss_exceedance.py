"""FAIR Loss Exceedance Curve — Monte Carlo simulation.

Generates an annualized loss exceedance curve from FAIR loss-factor inputs.
Outputs CSV and PNG. Single-file, no external dependencies beyond numpy + matplotlib.

Usage:
    python3 fair_loss_exceedance.py --inputs sample-inputs.json --iterations 100000 \\
        --output curve.png --csv curve.csv

The PERT distribution is approximated as a scaled Beta(alpha, beta) where
alpha = 1 + lambda * (most_likely - min) / (max - min)
beta  = 1 + lambda * (max - most_likely) / (max - min)
with lambda = 4 (the standard PERT parameter).
"""

from __future__ import annotations

import argparse
import csv
import json
import sys
from dataclasses import dataclass
from pathlib import Path

import numpy as np


PERT_LAMBDA = 4.0


@dataclass
class PertParams:
    minimum: float
    most_likely: float
    maximum: float

    def __post_init__(self) -> None:
        if not (self.minimum <= self.most_likely <= self.maximum):
            raise ValueError(
                f"PERT requires min <= most_likely <= max, got "
                f"{self.minimum}, {self.most_likely}, {self.maximum}"
            )
        if self.maximum == self.minimum:
            raise ValueError("PERT requires max > min")

    def sample(self, rng: np.random.Generator, size: int) -> np.ndarray:
        spread = self.maximum - self.minimum
        alpha = 1.0 + PERT_LAMBDA * (self.most_likely - self.minimum) / spread
        beta = 1.0 + PERT_LAMBDA * (self.maximum - self.most_likely) / spread
        beta_samples = rng.beta(alpha, beta, size=size)
        return self.minimum + beta_samples * spread


@dataclass
class ScenarioInputs:
    name: str
    tef: PertParams
    vuln: PertParams
    plm: PertParams
    slm: PertParams

    @classmethod
    def from_dict(cls, data: dict) -> "ScenarioInputs":
        return cls(
            name=data["name"],
            tef=PertParams(**data["tef"]),
            vuln=PertParams(**data["vuln"]),
            plm=PertParams(**data["plm"]),
            slm=PertParams(**data["slm"]),
        )


def simulate_annualized_loss(scenario: ScenarioInputs, iterations: int, seed: int) -> np.ndarray:
    rng = np.random.default_rng(seed)
    tef = scenario.tef.sample(rng, iterations)
    vuln = np.clip(scenario.vuln.sample(rng, iterations), 0.0, 1.0)
    plm = np.maximum(0.0, scenario.plm.sample(rng, iterations))
    slm = np.maximum(0.0, scenario.slm.sample(rng, iterations))

    lef = tef * vuln
    loss_per_event = plm + slm
    events_per_year = rng.poisson(lef)
    annualized_loss = events_per_year * loss_per_event
    return annualized_loss


def loss_exceedance_curve(losses: np.ndarray, points: int = 200) -> tuple[np.ndarray, np.ndarray]:
    sorted_losses = np.sort(losses)
    n = sorted_losses.size
    upper = np.percentile(sorted_losses, 99.9)
    if upper <= 0:
        return np.array([0.0]), np.array([0.0])
    thresholds = np.linspace(0.0, upper, points)
    probabilities = np.empty_like(thresholds)
    for i, t in enumerate(thresholds):
        probabilities[i] = np.sum(sorted_losses >= t) / n
    return thresholds, probabilities


def write_csv(path: Path, thresholds: np.ndarray, probabilities: np.ndarray) -> None:
    with path.open("w", newline="") as fh:
        writer = csv.writer(fh)
        writer.writerow(["loss_threshold_usd", "probability_of_exceeding"])
        for t, p in zip(thresholds, probabilities):
            writer.writerow([f"{t:.2f}", f"{p:.6f}"])


def plot_curve(
    scenario_name: str,
    losses: np.ndarray,
    thresholds: np.ndarray,
    probabilities: np.ndarray,
    output_path: Path,
) -> None:
    import matplotlib.pyplot as plt

    p50 = float(np.percentile(losses, 50))
    p90 = float(np.percentile(losses, 90))
    p95 = float(np.percentile(losses, 95))
    p99 = float(np.percentile(losses, 99))

    fig, ax = plt.subplots(figsize=(10, 6))
    ax.plot(thresholds, probabilities, linewidth=2)
    ax.set_xscale("log")
    ax.set_xlabel("Annualized loss exposure (USD, log scale)")
    ax.set_ylabel("Probability of exceeding loss threshold")
    ax.set_title(f"Loss Exceedance Curve — {scenario_name}")
    ax.grid(True, which="both", linestyle="--", alpha=0.4)

    for pct, value, label_color in (
        (50, p50, "tab:green"),
        (90, p90, "tab:orange"),
        (95, p95, "tab:red"),
        (99, p99, "tab:purple"),
    ):
        if value > 0:
            ax.axvline(value, color=label_color, linestyle=":", alpha=0.7)
            ax.text(
                value,
                0.02 + (pct / 100) * 0.05,
                f"P{pct}: ${value:,.0f}",
                color=label_color,
                fontsize=9,
                rotation=90,
                va="bottom",
                ha="right",
            )

    fig.tight_layout()
    fig.savefig(output_path, dpi=120)
    plt.close(fig)


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--inputs", required=True, type=Path, help="Path to scenario inputs JSON")
    parser.add_argument("--iterations", type=int, default=100_000, help="Monte Carlo iterations")
    parser.add_argument("--seed", type=int, default=42, help="RNG seed for reproducibility")
    parser.add_argument("--output", type=Path, default=Path("curve.png"), help="PNG output path")
    parser.add_argument("--csv", type=Path, default=Path("curve.csv"), help="CSV output path")
    args = parser.parse_args(argv)

    data = json.loads(args.inputs.read_text())
    scenario = ScenarioInputs.from_dict(data)

    losses = simulate_annualized_loss(scenario, args.iterations, args.seed)
    thresholds, probabilities = loss_exceedance_curve(losses)
    write_csv(args.csv, thresholds, probabilities)

    png_status = "skipped (matplotlib not installed)"
    try:
        plot_curve(scenario.name, losses, thresholds, probabilities, args.output)
        png_status = str(args.output)
    except ImportError:
        pass

    print(f"Scenario: {scenario.name}")
    print(f"  Iterations:         {args.iterations:,}")
    print(f"  Mean annualized:    ${np.mean(losses):>15,.0f}")
    print(f"  Median (P50):       ${np.percentile(losses, 50):>15,.0f}")
    print(f"  P90:                ${np.percentile(losses, 90):>15,.0f}")
    print(f"  P95:                ${np.percentile(losses, 95):>15,.0f}")
    print(f"  P99:                ${np.percentile(losses, 99):>15,.0f}")
    print(f"  CSV written to:     {args.csv}")
    print(f"  PNG:                {png_status}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
