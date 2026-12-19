#!/usr/bin/env python3
"""
Weight & Budget Margin Analyzer for the $100 3D-Printed Combat Robot.

Reads:
  - bom.csv (hardware costs + on-bot component masses)
  - dist/stl/*.stl (computes exact STL volume -> PLA+ printed mass)

Formula:
  printed_mass_g = stl_volume_cm3 * 1.24 (g/cm^3) * infill_factor

Usage:
  python3 scripts/weight_budget.py
  python3 scripts/weight_budget.py --class plant --infill-factor 0.80
"""

import argparse
import csv
import os
import struct
import sys

PLA_DENSITY_G_CM3 = 1.24
BUDGET_LIMIT_USD = 100.00
CLASS_LIMITS_G = {
    "fairyweight": 150.0,
    "plant": 454.0,
}
PARTS = ["chassis", "wedge", "top_plate", "wheels"]


def stl_volume_cm3(path: str) -> float:
    """Compute exact enclosed volume (cm^3) of a binary or ASCII STL file."""
    with open(path, "rb") as f:
        data = f.read()

    is_binary = False
    if len(data) >= 84:
        tri_count = struct.unpack("<I", data[80:84])[0]
        if 84 + tri_count * 50 == len(data):
            is_binary = True

    signed_vol_6 = 0.0
    if is_binary:
        offset = 84
        for _ in range(tri_count):
            vals = struct.unpack_from("<12fH", data, offset)
            x0, y0, z0 = vals[3], vals[4], vals[5]
            x1, y1, z1 = vals[6], vals[7], vals[8]
            x2, y2, z2 = vals[9], vals[10], vals[11]
            cx = y1 * z2 - z1 * y2
            cy = z1 * x2 - x1 * z2
            cz = x1 * y2 - y1 * x2
            signed_vol_6 += x0 * cx + y0 * cy + z0 * cz
            offset += 50
    else:
        verts = []
        for line in data.decode("utf-8", errors="ignore").splitlines():
            line = line.strip()
            if line.startswith("vertex "):
                p = line.split()
                verts.append((float(p[1]), float(p[2]), float(p[3])))
                if len(verts) == 3:
                    (x0, y0, z0), (x1, y1, z1), (x2, y2, z2) = verts
                    cx = y1 * z2 - z1 * y2
                    cy = z1 * x2 - x1 * z2
                    cz = x1 * y2 - y1 * x2
                    signed_vol_6 += x0 * cx + y0 * cy + z0 * cz
                    verts = []

    return abs(signed_vol_6 / 6.0) / 1000.0


def load_bom(bom_path: str):
    rows = []
    with open(bom_path, newline="", encoding="utf-8") as f:
        for row in csv.DictReader(f):
            rows.append(row)
    return rows


def main():
    parser = argparse.ArgumentParser(description="Combat robot weight & budget margin report.")
    parser.add_argument(
        "--class",
        dest="bot_class",
        choices=list(CLASS_LIMITS_G.keys()),
        default="fairyweight",
        help="Target combat weight class (default: fairyweight)",
    )
    parser.add_argument(
        "--infill-factor",
        type=float,
        default=0.72,
        help="Effective solid fraction for FDM shells + infill (default: 0.72 for 3-4 walls + 35-40%% infill)",
    )
    parser.add_argument(
        "--stl-dir",
        default=None,
        help="Directory containing compiled STL files (default: dist/stl)",
    )
    parser.add_argument(
        "--bom",
        default=None,
        help="Path to bom.csv (default: bom.csv)",
    )
    args = parser.parse_args()

    root_dir = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
    stl_dir = args.stl_dir or os.path.join(root_dir, "dist", "stl")
    bom_path = args.bom or os.path.join(root_dir, "bom.csv")

    if not os.path.isfile(bom_path):
        print(f"ERROR: Missing BOM file: {bom_path}", file=sys.stderr)
        sys.exit(1)

    bom_rows = load_bom(bom_path)
    total_cost = 0.0
    on_bot_bom_mass = 0.0

    print("=" * 74)
    print(f"COMBAT ROBOT WEIGHT & BUDGET REPORT | CLASS: {args.bot_class.upper()}")
    print("=" * 74)

    print("\n1. HARDWARE BOM (bom.csv)")
    print(f"{'Item':<32} {'Qty':>3} {'Cost ($)':>9} {'Mass (g)':>10} {'On-Bot':>7}")
    print("-" * 74)
    for r in bom_rows:
        qty = int(r["qty"])
        cost = float(r["total_cost_usd"])
        mass = float(r["total_mass_g"])
        on_bot = r["on_bot"].strip().lower() == "yes"
        total_cost += cost
        if on_bot:
            on_bot_bom_mass += mass
        print(f"{r['item'][:32]:<32} {qty:>3} {cost:>9.2f} {mass:>10.2f} {'yes' if on_bot else 'no':>7}")
    print("-" * 74)
    print(f"{'BOM SUBTOTAL':<32} {'':>3} {total_cost:>9.2f} {on_bot_bom_mass:>10.2f}")

    print(f"\n2. 3D-PRINTED PLA+ PARTS (density={PLA_DENSITY_G_CM3} g/cm^3, infill_factor={args.infill_factor:.2f})")
    print(f"{'Part':<20} {'STL Vol (cm^3)':>15} {'Solid (g)':>12} {'Est Printed (g)':>17}")
    print("-" * 74)
    printed_mass = 0.0
    missing_stls = []
    for part in PARTS:
        stl_path = os.path.join(stl_dir, f"{part}.stl")
        if not os.path.isfile(stl_path):
            missing_stls.append(stl_path)
            continue
        vol = stl_volume_cm3(stl_path)
        solid_g = vol * PLA_DENSITY_G_CM3
        est_g = solid_g * args.infill_factor
        printed_mass += est_g
        print(f"{part:<20} {vol:>15.2f} {solid_g:>12.2f} {est_g:>17.2f}")

    if missing_stls:
        print("\nERROR: Missing compiled STL files (run ./scripts/build_stls.sh first):", file=sys.stderr)
        for p in missing_stls:
            print(f"  - {p}", file=sys.stderr)
        sys.exit(1)

    print("-" * 74)
    print(f"{'PRINTED SUBTOTAL':<20} {'':>15} {'':>12} {printed_mass:>17.2f}")

    limit_g = CLASS_LIMITS_G[args.bot_class]
    total_mass = on_bot_bom_mass + printed_mass
    weight_margin = limit_g - total_mass
    weight_pass = total_mass <= limit_g

    budget_margin = BUDGET_LIMIT_USD - total_cost
    budget_pass = total_cost <= BUDGET_LIMIT_USD

    print("\n3. MARGIN SUMMARY")
    print("-" * 74)
    print(
        f"Total Robot Mass : {total_mass:6.2f} g / {limit_g:6.1f} g  "
        f"| Margin: {weight_margin:+6.2f} g ({weight_margin / limit_g * 100:+5.1f}%)  "
        f"| [{'PASS' if weight_pass else 'FAIL'}]"
    )
    print(
        f"Total BOM Cost   : ${total_cost:6.2f} / ${BUDGET_LIMIT_USD:6.2f} "
        f"| Margin: ${budget_margin:+6.2f} ({budget_margin / BUDGET_LIMIT_USD * 100:+5.1f}%)  "
        f"| [{'PASS' if budget_pass else 'FAIL'}]"
    )
    print("=" * 74)

    sys.exit(0 if (weight_pass and budget_pass) else 1)


if __name__ == "__main__":
    main()
