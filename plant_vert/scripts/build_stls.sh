#!/usr/bin/env bash
# =============================================================================
# Build & Verify All PlAnt-Vert 100 STLs (OpenSCAD -> plant_vert/dist/stl/)
# =============================================================================
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CAD_DIR="${ROOT_DIR}/cad"
OUT_DIR="${ROOT_DIR}/dist/stl"
INFILL_FACTOR="${1:-0.78}"

OPENSCAD_BIN=""
if command -v openscad >/dev/null 2>&1; then
    OPENSCAD_BIN="$(command -v openscad)"
elif [[ -x "/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD" ]]; then
    OPENSCAD_BIN="/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD"
else
    echo "Error: OpenSCAD CLI not found." >&2
    exit 1
fi

BACKEND_ARGS=()
if "${OPENSCAD_BIN}" --help 2>&1 | grep -q -- "--backend"; then
    BACKEND_ARGS=(--backend=Manifold)
fi

mkdir -p "${OUT_DIR}"
PARTS=(chassis weapon_disc forks top_plate wheels)

echo "==================================================================="
echo "Building PlAnt-Vert 100 (1 lb Plastic Antweight) STLs"
echo "OpenSCAD: ${OPENSCAD_BIN} ${BACKEND_ARGS[*]:-}"
echo "Output:   ${OUT_DIR}"
echo "==================================================================="

for part in "${PARTS[@]}"; do
    src="${CAD_DIR}/${part}.scad"
    dst="${OUT_DIR}/${part}.stl"
    echo "-> Compiling ${part}.scad ..."
    "${OPENSCAD_BIN}" "${BACKEND_ARGS[@]}" -o "${dst}" "${src}"
    if [[ ! -s "${dst}" ]]; then
        echo "Error: Empty STL: ${dst}" >&2
        exit 1
    fi
done

echo ""
echo "Verifying watertightness, bounding boxes, and estimated PLA+ masses..."
python3 - "${OUT_DIR}" "${INFILL_FACTOR}" <<'PYEOF'
import json
import os
import struct
import sys
from collections import Counter

out_dir = sys.argv[1]
default_infill = float(sys.argv[2])
PLA_DENSITY = 1.24  # g/cm^3

# Weapon disc, forks, and wheels are printed solid (100%); chassis & lid use infill_factor
PART_INFILL = {
    "chassis": default_infill,
    "weapon_disc": 1.00,
    "forks": 1.00,
    "top_plate": default_infill,
    "wheels": 1.00,
}

def parse_stl(path):
    with open(path, "rb") as f:
        data = f.read()
    is_binary = len(data) >= 84 and (84 + struct.unpack("<I", data[80:84])[0] * 50 == len(data))
    tris = []
    if is_binary:
        n = struct.unpack("<I", data[80:84])[0]
        off = 84
        for _ in range(n):
            v = struct.unpack_from("<12fH", data, off)
            tris.append(((v[3], v[4], v[5]), (v[6], v[7], v[8]), (v[9], v[10], v[11])))
            off += 50
    else:
        verts = []
        for line in data.decode("utf-8", errors="ignore").splitlines():
            s = line.strip()
            if s.startswith("vertex "):
                p = s.split()
                verts.append((float(p[1]), float(p[2]), float(p[3])))
                if len(verts) == 3:
                    tris.append(tuple(verts))
                    verts = []
    return tris

def analyze(tris, infill):
    vol6 = 0.0
    edges = Counter()
    xs, ys, zs = [], [], []
    q = lambda v: (round(v[0], 4), round(v[1], 4), round(v[2], 4))
    for v0, v1, v2 in tris:
        cx = v1[1]*v2[2] - v1[2]*v2[1]
        cy = v1[2]*v2[0] - v1[0]*v2[2]
        cz = v1[0]*v2[1] - v1[1]*v2[0]
        vol6 += v0[0]*cx + v0[1]*cy + v0[2]*cz
        q0, q1, q2 = q(v0), q(v1), q(v2)
        for a, b in ((q0, q1), (q1, q2), (q2, q0)):
            if a != b:
                edges[(a, b)] += 1
        for v in (v0, v1, v2):
            xs.append(v[0]); ys.append(v[1]); zs.append(v[2])
    unmatched = sum(abs(c - edges.get((b, a), 0)) for (a, b), c in edges.items())
    non_man = sum(1 for c in edges.values() if c > 1)
    vol_cm3 = (vol6 / 6.0) / 1000.0
    wt = (unmatched == 0 and non_man == 0 and vol_cm3 > 0)
    return {
        "triangles": len(tris),
        "watertight": wt,
        "unmatched_edges": unmatched,
        "non_manifold_edges": non_man,
        "volume_cm3": round(vol_cm3, 3),
        "infill_factor": infill,
        "est_printed_mass_g": round(vol_cm3 * PLA_DENSITY * infill, 2),
        "bbox_mm": [round(max(xs)-min(xs), 1), round(max(ys)-min(ys), 1), round(max(zs)-min(zs), 1)],
    }

parts = ["chassis", "weapon_disc", "forks", "top_plate", "wheels"]
report = {"robot": "PlAnt-Vert 100", "pla_density_g_cm3": PLA_DENSITY, "parts": {}}
all_ok = True
print(f"{'Part':<13} {'Tris':>7} {'Watertight':>11} {'BBox (mm)':>22} {'Vol(cm3)':>9} {'Fill':>6} {'Mass(g)':>9}")
print("-" * 82)
t_vol = t_mass = 0.0
for p in parts:
    info = analyze(parse_stl(os.path.join(out_dir, f"{p}.stl")), PART_INFILL[p])
    report["parts"][p] = info
    if not info["watertight"]:
        all_ok = False
    bb = f"{info['bbox_mm'][0]:.1f}x{info['bbox_mm'][1]:.1f}x{info['bbox_mm'][2]:.1f}"
    print(f"{p:<13} {info['triangles']:>7} {'OK' if info['watertight'] else 'FAIL':>11} {bb:>22} {info['volume_cm3']:>9.2f} {info['infill_factor']:>6.2f} {info['est_printed_mass_g']:>9.2f}")
    t_vol += info["volume_cm3"]
    t_mass += info["est_printed_mass_g"]
print("-" * 82)
print(f"{'TOTAL':<13} {'':>7} {'':>11} {'':>22} {t_vol:>9.2f} {'':>6} {t_mass:>9.2f}")

with open(os.path.join(out_dir, "stl_metrics.json"), "w") as f:
    json.dump(report, f, indent=2)

if not all_ok:
    sys.exit(1)
print(f"\nAll {len(parts)} PlAnt-Vert STLs verified watertight.")
PYEOF
