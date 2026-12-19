# $100 Budget 3D-Printed Combat Robot (150g Fairyweight / 1 lb PlAnt)

A parametric, SPARC-compliant, pure 2WD wedge/pusher combat robot engineered for **FDM 3D printing in rigid PLA / PLA+** (0.4 mm nozzle, zero supports required) with a total hardware budget under **$100**.

## Key Features
- **Dual Weight-Class Presets (`cad/params.scad`):**
  - `fairyweight` (primary): **150 g** limit (no locomotion weight bonuses — compatible with Texas Robot Combat & North Texas Bot Battles).
  - `plant`: **1 lb (454 g)** Plastic Antweight preset with scaled-up armor walls, thicker wedge, and 32 mm wheels.
- **100% Invertible Geometry:** Wheels protrude equally above the top plate and below the chassis floor (`2.0 mm` ground clearance in Fairyweight, `2.5 mm` in PlAnt), so the bot drives normally even when flipped upside down.
- **Spinner-Resistant Wheel Guards:** Full-length recessed wheel wells protect both wheels from horizontal spinners.
- **No Glue-Only Motor Mounts:** N20 gearmotors are captured by tight gearbox pockets, under-cradle zip-tie retention slots, and integrated clamping ribs on the underside of the removable top plate.
- **Fast Pit-Swap Modular Wedge:** Low-angle sacrificial front wedge bolts onto the front bulkhead via 3x M2 (or M2.5) screws into captive hex nut traps for < 60-second swaps between matches.
- **SPARC Safety Compliant:**
  - Recessed exterior power switch / JST removable link in the rear-right sponson (operable without tools, protected from arena wall impacts).
  - Chamfered top-plate LED viewing port directly above the Malenki Nano status LED.
  - Fully enclosed, EVA-foam-padded rear LiPo battery bay isolated away from the front impact zone.

---

## Repository Structure

```text
.
├── bom.csv                   # Complete hardware BOM (<= $100) + on-bot masses
├── cad/
│   ├── params.scad           # Single source of truth for all dimensions & presets
│   ├── chassis.scad          # Main unibody tub (motor pockets, wheel guards, LiPo & ESC bays)
│   ├── wedge.scad            # Sacrificial front wedge (prints flat, zero supports)
│   ├── top_plate.scad        # Removable countersunk lid + LED port + motor clamp ribs
│   └── wheels.scad           # Pair of 3 mm D-shaft press-fit hubs w/ dual O-ring grooves
├── dist/stl/                 # Compiled, watertight STL outputs + stl_metrics.json
└── scripts/
    ├── build_stls.sh         # Compiles all SCAD -> STL, verifies manifold/watertightness
    └── weight_budget.py      # Checks BOM cost & total printed + hardware weight margin
```

---

## Quickstart

### 1. Measure Parts & Update `cad/params.scad`
Once your electronics arrive, measure the actual N20 gearbox, Malenki Nano, 2S LiPo, O-rings, and switch with calipers and update the nominal values in `cad/params.scad`.

### 2. Compile & Verify Watertight STLs
```bash
# Primary 150g Fairyweight preset (outputs to dist/stl/)
./scripts/build_stls.sh --class fairyweight

# 1 lb (454g) Plastic Antweight ("PlAnt") preset
./scripts/build_stls.sh --class plant
```

### 3. Run the Weight & Budget Margin Report
```bash
# Check 150g Fairyweight margin (default infill_factor=0.72)
python3 scripts/weight_budget.py --class fairyweight

# Check 454g PlAnt margin (e.g., 100% solid infill)
python3 scripts/weight_budget.py --class plant --infill-factor 1.00
```

---

## Recommended FDM Print Settings (PLA / PLA+, 0.4 mm Nozzle)

| Part | Print Orientation | Supports | Walls / Perimeters | Infill (Fairyweight) | Infill (PlAnt) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `chassis.stl` | Flat on bottom face (`Z=0`) | None | 3–4 | 25–35% Gyroid | 60–100% Gyroid |
| `wedge.stl` | Flat on bottom face (`Z=0`) | None | 4 | 35–40% Gyroid | 80–100% Gyroid |
| `top_plate.stl` | Flipped flat on outer face (pre-oriented) | None | 3–4 | 30% Gyroid | 80–100% Gyroid |
| `wheels.stl` | Flat on wheel face (pre-oriented) | None | 4 | 100% | 100% |

> **Tip:** Print 2–3 spare `wedge.stl` parts before an event — the front wedge is designed to absorb kinetic hits and swap out in under a minute.

---

## Wiring & SPARC Tech Inspection Checklist
1. **Power Path:** `2S 300mAh LiPo (JST-RCY)` → `Exterior Power Switch / Removable Link` → `Malenki Nano Battery Pads (+/-)`.
2. **Drive Motors:** Solder left & right N20 motors to Malenki Nano `M1` and `M2` pads, routing leads through the internal center bulkhead channel.
3. **Failsafe (Required by SPARC):** Bind the FlySky FS-i4X to the Malenki Nano (AFHDS 2A) and verify that turning off the transmitter immediately stops both drive motors within 1 second.
4. **Battery Safety:** Line the rear LiPo bay with 1.5–2 mm EVA foam so the battery cannot shift on impact. *(Note: a 2S LiPo balance charger such as a compact B3 charger is treated as a tool and excluded from the $100 hardware BOM.)*
