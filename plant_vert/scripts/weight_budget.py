#!/usr/bin/env python3
"""Weight (454 g PlAnt) & Budget ($100) Margin Analyzer for PlAnt-Vert 100."""

import csv
import json
import os
import sys

LIMIT_G = 454.0
BUDGET_USD = 100.00


def main():
    root = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
    bom_path = os.path.join(root, "bom.csv")
    metrics_path = os.path.join(root, "dist", "stl", "stl_metrics.json")

    with open(bom_path, newline="", encoding="utf-8") as f:
        bom = list(csv.DictReader(f))
    with open(metrics_path, encoding="utf-8") as f:
        metrics = json.load(f)

    total_cost = sum(float(r["total_cost_usd"]) for r in bom)
    bom_mass = sum(float(r["total_mass_g"]) for r in bom if r["on_bot"].strip().lower() == "yes")
    printed_mass = sum(p["est_printed_mass_g"] for p in metrics["parts"].values())
    total_mass = bom_mass + printed_mass

    w_margin = LIMIT_G - total_mass
    c_margin = BUDGET_USD - total_cost
    w_ok = total_mass <= LIMIT_G
    c_ok = total_cost <= BUDGET_USD

    print("=" * 74)
    print("PlAnt-Vert 100 (1 lb PLASTIC ANTWEIGHT) — WEIGHT & BUDGET REPORT")
    print("=" * 74)
    print(f"On-Bot Electronics/Hardware : {bom_mass:6.2f} g")
    print(f"3D-Printed PLA+ Parts       : {printed_mass:6.2f} g")
    print("-" * 74)
    print(f"Total Robot Mass : {total_mass:6.2f} g / {LIMIT_G:6.1f} g  | Margin: {w_margin:+6.2f} g ({w_margin/LIMIT_G*100:+5.1f}%) | [{'PASS' if w_ok else 'FAIL'}]")
    print(f"Total BOM Cost   : ${total_cost:6.2f} / ${BUDGET_USD:6.2f} | Margin: ${c_margin:+6.2f} ({c_margin/BUDGET_USD*100:+5.1f}%) | [{'PASS' if c_ok else 'FAIL'}]")
    print("=" * 74)
    sys.exit(0 if (w_ok and c_ok) else 1)


if __name__ == "__main__":
    main()
