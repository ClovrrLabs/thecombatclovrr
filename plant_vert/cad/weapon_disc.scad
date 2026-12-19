// =============================================================================
// PlAnt-Vert 100 v2 — Balanced Single-Tooth Vertical Spinner Disc (Support-Free)
// =============================================================================
// Fixes all v1 review findings:
//  - 12 mm thick -> real 13 mm 2205 M5 prop shaft engages full nylon locknut!
//  - Flat bottom face (Z = 0) -> ZERO overhangs, clamps flush to 2205 bell!
//  - Removed phantom 12 mm BCD holes
//  - Analytically balanced counterbalance pockets (COM verified < 0.25 mm in build_stls.sh)
// Print orientation: Flat on Z = 0, 100% infill in PLA+ or PETG.

include <params.scad>

eps = 0.05;

module vertical_spinner_disc() {
    r_max = wep_disc_od / 2;    // 26 mm
    r_base = r_max - 5.5;       // 20.5 mm base radius for deep 5.5 mm tooth bite

    difference() {
        union() {
            // 1. Asymmetric single-tooth high-MOI spiral rotor profile
            linear_extrude(height = wep_disc_t)
                polygon(points = [
                    for (a = [0 : 6 : 330])
                        let (r = r_base + (r_max - r_base) * (a / 330))
                        [r * cos(a), r * sin(a)],
                    [r_max * cos(332), r_max * sin(332)],
                    [(r_base - 1.0) * cos(344), (r_base - 1.0) * sin(344)]
                ]);

            // 2. Central structural hub boss
            cylinder(h = wep_disc_t, d = 22.0);
        }

        // 3. Analytically tuned static counterbalance pockets (1.7 mm solid bridge, zero knife-edge!)
        translate([-10.4, -12.8, -eps])
            cylinder(h = wep_disc_t + 2 * eps, d = 10.2);
        translate([1.2, -15.6, -eps])
            cylinder(h = wep_disc_t + 2 * eps, d = 10.2);

        // 4. Center M5 prop-shaft through bore
        translate([0, 0, -eps])
            cylinder(h = wep_disc_t + 2 * eps, d = wep_shaft_d + tol_clear);

        // 5. Recessed M5 flange locknut pocket on front face (5.5 mm deep -> 6.5 mm solid web)
        // Real 13 mm M5 shaft = 6.5 mm web + 5.0 mm nylon locknut + 1.5 mm protruding threads!
        translate([0, 0, wep_disc_t - 5.5])
            cylinder(h = 5.5 + eps, d = 11.2);
    }
}

vertical_spinner_disc();
