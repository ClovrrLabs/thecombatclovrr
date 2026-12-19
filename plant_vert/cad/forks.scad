// =============================================================================
// PlAnt-Vert 100 — Articulating Hinged Ground-Game Forks (Pair)
// =============================================================================
// Print orientation: Flat on side face (Z = 0) so layer lines run full-length
// along the fork beam — maximum resistance to snapping on frontal impacts!

include <params.scad>

eps = 0.05;

module single_fork() {
    // 2D side profile in XY plane, extruded to thickness = fork_w
    // Pivot bore at [0, 0] (fork_pivot_z = 9 mm); arena floor is at Y = -14.0 mm (Z = -5 mm)
    difference() {
        linear_extrude(height = fork_w)
            polygon(points = [
                [-6.5, -6.5],           // Rear stop heel (prevents flipping up into weapon)
                [fork_l, -14.0],        // Rides flush on arena floor (Z = -5.0 mm)
                [fork_l, -12.4],        // 1.6 mm blunt tip resists curling
                [6.0, 5.5],             // Top sloped ramp feeds opponents into spinner
                [-6.5, 5.5]
            ]);

        // M3 pivot hinge clearance hole
        translate([0, 0, -eps])
            cylinder(h = fork_w + 2 * eps, d = m3_clear_d + 0.15);

        // Weight-relief slot in middle of fork
        translate([15.0, -2.5, -eps])
            hull() {
                cylinder(h = fork_w + 2 * eps, d = 3.5);
                translate([10.0, -1.5, 0])
                    cylinder(h = fork_w + 2 * eps, d = 2.5);
            }
    }
}

// Export left & right forks side-by-side on one build plate
translate([0, -12, 0]) single_fork();
translate([0,  12, 0]) single_fork();
