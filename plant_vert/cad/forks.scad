// =============================================================================
// PlAnt-Vert 100 v2 — Articulating Hinged Ground-Game Forks (Pair)
// =============================================================================
// Fixes all v1 review findings:
//  - Rounded rear heel (r = 6.5 mm centered on pivot) allows >= 60 deg upward
//    articulation over arena floor seams without jamming!
//  - Shortened to fork_l = 32 mm (~14 mm ahead of spinner disc) for optimal bite.
// Print orientation: Flat on side face (Z = 0), 100% infill, ZERO supports!

include <params.scad>

eps = 0.05;

module single_fork() {
    difference() {
        union() {
            // Rounded rear pivot hub (smooth clearance inside 9 mm deep chassis slot)
            cylinder(h = fork_w, r = 6.5);

            // Forward scraping beam riding flush on arena floor (Y = -14.0 -> Z = -5.0 mm)
            linear_extrude(height = fork_w)
                polygon(points = [
                    [0, -6.5],
                    [fork_l, -14.0],    // Flush ground contact tip
                    [fork_l, -12.2],    // 1.8 mm blunt tip resists curling
                    [4.0, 5.8],         // Sloped ramp feeds opponents into vertical disc
                    [0, 6.5]
                ]);
        }

        // M3 pivot hinge clearance hole
        translate([0, 0, -eps])
            cylinder(h = fork_w + 2 * eps, d = m3_clear_d + 0.15);

        // Weight-relief slot in beam
        translate([12.0, -4.0, -eps])
            hull() {
                cylinder(h = fork_w + 2 * eps, d = 3.2);
                translate([8.0, -2.5, 0])
                    cylinder(h = fork_w + 2 * eps, d = 2.4);
            }
    }
}

translate([0, -14, 0]) single_fork();
translate([0,  14, 0]) single_fork();
