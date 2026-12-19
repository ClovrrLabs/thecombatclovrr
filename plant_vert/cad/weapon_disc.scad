// =============================================================================
// PlAnt-Vert 100 — Direct-Drive Asymmetric Single-Tooth Vertical Spinner Disc
// =============================================================================
// Print orientation: Flat on Z = 0, 100% infill / 6+ perimeters in PLA+ or PETG.
// Mounts directly onto a 2205 brushless outrunner's M5 prop shaft + locknut,
// with a recessed bell pocket and 4x M3 anti-slip drive lug holes.

include <params.scad>

eps = 0.05;

module vertical_spinner_disc() {
    r_max = wep_disc_od / 2;    // 26 mm
    r_base = r_max - 5.5;       // 20.5 mm base radius for deep 5.5 mm tooth bite!

    difference() {
        union() {
            // 1. Main asymmetric single-tooth high-MOI rotor profile
            // Spiral ramp increases radius smoothly from r_base to r_max for massive bite
            linear_extrude(height = wep_disc_t)
                polygon(points = [
                    for (a = [0 : 6 : 330])
                        let (r = r_base + (r_max - r_base) * (a / 330))
                        [r * cos(a), r * sin(a)],
                    // Aggressive positive-rake tooth face drop
                    [r_max * cos(332), r_max * sin(332)],
                    [(r_base - 1.0) * cos(344), (r_base - 1.0) * sin(344)]
                ]);

            // 2. Central structural hub boss
            cylinder(h = wep_disc_t, d = 24.0);
        }

        // 3. Static counterbalance pocket on the heavy tooth side (keeps vibration low!)
        translate([11.0, -5.0, -eps])
            cylinder(h = wep_disc_t + 2 * eps, d = 7.5);
        translate([3.5, -13.5, -eps])
            cylinder(h = wep_disc_t + 2 * eps, d = 6.5);

        // 4. Center M5 prop-shaft through bore
        translate([0, 0, -eps])
            cylinder(h = wep_disc_t + 2 * eps, d = wep_shaft_d + tol_clear);

        // 5. Recessed M5 flange locknut pocket on front face (keeps width compact)
        translate([0, 0, wep_disc_t - 5.2])
            cylinder(h = 5.2 + eps, d = 11.0);

        // 6. Recessed bell seating shoulder on rear face (centers disc on 2205 bell)
        translate([0, 0, -eps])
            cylinder(h = 2.0 + eps, d = 14.0);

        // 7. 4x M3 drive-pin / screw holes (12 mm BCD) to mechanically key disc to motor bell
        for (a = [45, 135, 225, 315]) {
            translate([6.0 * cos(a), 6.0 * sin(a), -eps])
                cylinder(h = wep_disc_t + 2 * eps, d = 2.8);
        }
    }
}

vertical_spinner_disc();
