#!/usr/bin/env bash
# =============================================================================
# Build & Verify All Combat Robot STLs (OpenSCAD -> dist/stl/)
# =============================================================================
# Usage:
#   ./scripts/build_stls.sh                  # Build Fairyweight (150g) preset
#   ./scripts/build_stls.sh --class plant    # Build Plastic Antweight (454g) preset

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CAD_DIR="${ROOT_DIR}/cad"
OUT_DIR="${ROOT_DIR}/dist/stl"
BOT_CLASS="fairyweight"
INFILL_FACTOR="0.72"

while [[ $# -gt 0 ]]; do
    case "$1" in
        --class)
            BOT_CLASS="$2"
            shift 2
            ;;
        --infill-factor)
            INFILL_FACTOR="$2"
            shift 2
            ;;
        -h|--help)
            echo "Usage: $0 [--class fairyweight|plant] [--infill-factor 0.72]"
            exit 0
            ;;
        *)
            echo "Unknown option: $1" >&2
            exit 1
            ;;
    esac
done

if [[ "${BOT_CLASS}" != "fairyweight" && "${BOT_CLASS}" != "plant" ]]; then
    echo "Error: --class must be 'fairyweight' or 'plant' (got '${BOT_CLASS}')" >&2
    exit 1
fi

# Locate OpenSCAD CLI
OPENSCAD_BIN=""
if command -v openscad >/dev/null 2>&1; then
    OPENSCAD_BIN="$(command -v openscad)"
elif [[ -x "/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD" ]]; then
    OPENSCAD_BIN="/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD"
else
    echo "Error: OpenSCAD CLI not found in PATH or /Applications/OpenSCAD.app" >&2
    exit 1
fi

# Detect whether Manifold backend is supported (fast + guaranteed watertight)
BACKEND_ARGS=()
if "${OPENSCAD_BIN}" --help 2>&1 | grep -q -- "--backend"; then
    BACKEND_ARGS=(--backend=Manifold)
fi

mkdir -p "${OUT_DIR}"
PARTS=(chassis wedge top_plate wheels)

echo "==================================================================="
echo "Building Combat Robot STLs | Class: ${BOT_CLASS}"
echo "OpenSCAD: ${OPENSCAD_BIN} ${BACKEND_ARGS[*]:-}"
echo "Output:   ${OUT_DIR}"
echo "==================================================================="

for part in "${PARTS[@]}"; do
    src="${CAD_DIR}/${part}.scad"
    dst="${OUT_DIR}/${part}.stl"
    if [[ ! -f "${src}" ]]; then
        echo "Error: Missing CAD file ${src}" >&2
        exit 1
    fi
    echo "-> Compiling ${part}.scad ..."
    "${OPENSCAD_BIN}" \
        "${BACKEND_ARGS[@]}" \
        -D "bot_class=\"${BOT_CLASS}\"" \
        -o "${dst}" \
        "${src}"
    if [[ ! -s "${dst}" ]]; then
        echo "Error: Compiled STL is empty: ${dst}" >&2
        exit 1
    fi
done

echo ""
echo "Verifying watertightness, bounding boxes, and estimated PLA+ masses..."
python3 - "${OUT_DIR}" "${BOT_CLASS}" "${INFILL_FACTOR}" <<'PYEOF'
import json
import os
import struct
import sys
from collections import Counter

out_dir = sys.argv[1]
bot_class = sys.argv[2]
infill_factor = float(sys.argv[3])
PLA_DENSITY = 1.24  # g/cm^3

def parse_stl(path):
    with open(path, "rb") as f:
        data = f.read()
    # Detect binary vs ASCII STL
    is_binary = False
    if len(data) >= 84:
        tri_count = struct.unpack("<I", data[80:84])[0]
        if 84 + tri_count * 50 == len(data):
            is_binary = True
    triangles = []
    if is_binary:
        offset = 84
        for _ in range(tri_count):
            vals = struct.unpack_from("<12fH", data, offset)
            v0 = (vals[3], vals[4], vals[5])
            v1 = (vals[6], vals[7], vals[8])
            v2 = (vals[9], vals[10], vals[11])
            triangles.append((v0, v1, v2))
            offset += 50
    else:
        text = data.decode("utf-8", errors="ignore")
        verts = []
        for line in text.splitlines():
            line = line.strip()
            if line.startswith("vertex "):
                parts = line.split()
                verts.append((float(parts[1]), float(parts[2]), float(parts[3])))
                if len(verts) == 3:
                    triangles.append(tuple(verts))
                    verts = []
    return triangles

def analyze_mesh(triangles):
    if not triangles:
        return {"valid": False, "error": "0 triangles"}
    signed_vol_6 = 0.0
    edge_counts = Counter()
    xs, ys, zs = [], [], []
    def q(v):
        return (round(v[0], 4), round(v[1], 4), round(v[2], 4))

    for v0, v1, v2 in triangles:
        # Signed volume contribution: v0 . (v1 x v2) / 6
        cx = v1[1] * v2[2] - v1[2] * v2[1]
        cy = v1[2] * v2[0] - v1[0] * v2[2]
        cz = v1[0] * v2[1] - v1[1] * v2[0]
        signed_vol_6 += v0[0] * cx + v0[1] * cy + v0[2] * cz

        q0, q1, q2 = q(v0), q(v1), q(v2)
        for a, b in ((q0, q1), (q1, q2), (q2, q0)):
            if a != b:
                edge_counts[(a, b)] += 1

        for v in (v0, v1, v2):
            xs.append(v[0]); ys.append(v[1]); zs.append(v[2])

    # Watertight & manifold check: every directed edge (a,b) matches reverse (b,a)
    unmatched = 0
    non_manifold = 0
    for (a, b), cnt in edge_counts.items():
        rev = edge_counts.get((b, a), 0)
        if cnt != rev:
            unmatched += abs(cnt - rev)
        if cnt > 1:
            non_manifold += 1

    vol_mm3 = signed_vol_6 / 6.0
    vol_cm3 = vol_mm3 / 1000.0
    watertight = (unmatched == 0 and non_manifold == 0 and vol_mm3 > 0)
    bbox = [round(max(xs) - min(xs), 2), round(max(ys) - min(ys), 2), round(max(zs) - min(zs), 2)]
    return {
        "triangles": len(triangles),
        "watertight": watertight,
        "unmatched_edges": unmatched,
        "non_manifold_edges": non_manifold,
        "volume_cm3": round(vol_cm3, 3),
        "solid_mass_g": round(vol_cm3 * PLA_DENSITY, 2),
        "est_printed_mass_g": round(vol_cm3 * PLA_DENSITY * infill_factor, 2),
        "bbox_mm": bbox,
    }

parts = ["chassis", "wedge", "top_plate", "wheels"]
report = {"bot_class": bot_class, "infill_factor": infill_factor, "pla_density_g_cm3": PLA_DENSITY, "parts": {}}
all_ok = True

print(f"{'Part':<12} {'Tris':>7} {'Watertight':>11} {'BBox (mm)':>24} {'Vol (cm3)':>10} {'Mass (g)':>10}")
print("-" * 80)
total_vol = 0.0
total_mass = 0.0

for p in parts:
    stl_path = os.path.join(out_dir, f"{p}.stl")
    tris = parse_stl(stl_path)
    info = analyze_mesh(tris)
    report["parts"][p] = info
    status = "OK" if info["watertight"] else f"FAIL({info['unmatched_edges']})"
    if not info["watertight"]:
        all_ok = False
    bbox_str = f"{info['bbox_mm'][0]:.1f}x{info['bbox_mm'][1]:.1f}x{info['bbox_mm'][2]:.1f}"
    print(f"{p:<12} {info['triangles']:>7} {status:>11} {bbox_str:>24} {info['volume_cm3']:>10.2f} {info['est_printed_mass_g']:>10.2f}")
    total_vol += info["volume_cm3"]
    total_mass += info["est_printed_mass_g"]

print("-" * 80)
print(f"{'TOTAL':<12} {'':>7} {'':>11} {'':>24} {total_vol:>10.2f} {total_mass:>10.2f}")

metrics_path = os.path.join(out_dir, "stl_metrics.json")
with open(metrics_path, "w") as f:
    json.dump(report, f, indent=2)

if not all_ok:
    print("\nERROR: One or more STLs failed watertight verification!", file=sys.stderr)
    sys.exit(1)

print(f"\nAll {len(parts)} STLs verified watertight. Metrics saved to {metrics_path}")
PYEOF
