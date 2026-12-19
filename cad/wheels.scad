// =============================================================================
// 3D-Printed 3 mm D-Shaft Wheel Hubs (Pair) with Dual O-Ring Tire Grooves
// =============================================================================
// Print orientation: Flat on wheel face (Z = 0), NO supports required.
// Press-fit onto N20 3 mm D-shaft (tuned via tol_press_dshaft in params.scad).

include <params.scad>

eps = 0.05;

module d_shaft_profile_2d() {
    d_eff = n20_shaft_d + tol_press_dshaft;
    flat_eff = n20_shaft_flat + tol_press_dshaft;
    r = d_eff / 2;
    intersection() {
        circle(r = r);
        translate([-r, -r])
            square([d_eff, flat_eff]);
    }
}

module single_wheel() {
    groove_spacing = oring_cs + 1.0;
    first_groove_z = (wheel_w - (oring_count - 1) * groove_spacing) / 2;

    difference() {
        // Outer hub cylinder
        cylinder(h = wheel_w, d = wheel_hub_od);

        // Dual O-ring tire grooves (revolved semicircular channels)
        for (i = [0 : oring_count - 1]) {
            gz = first_groove_z + i * groove_spacing;
            translate([0, 0, gz])
                rotate_extrude()
                    translate([wheel_hub_od / 2 + oring_cs / 2 - oring_groove_depth, 0, 0])
                        circle(d = oring_cs + 0.15);
        }

        // Lightening spokes / recessed face pockets (keep central boss & outer rim thick)
        rim_t = 2.4;
        recess_r_out = wheel_hub_od / 2 - oring_groove_depth - rim_t;
        recess_r_in = wheel_boss_d / 2;
        if (recess_r_out > recess_r_in + 1.2) {
            for (z_face = [-eps, wheel_w - 1.6]) {
                translate([0, 0, z_face])
                    difference() {
                        cylinder(h = 1.6 + eps, r = recess_r_out);
                        cylinder(h = 1.6 + 2 * eps, r = recess_r_in);
                    }
            }
        }

        // 3 mm D-shaft press-fit bore (through-hub with slight entry chamfer)
        translate([0, 0, -eps])
            linear_extrude(height = wheel_w + 2 * eps)
                d_shaft_profile_2d();
    }
}

// Export both left & right wheels on one build plate
spacing = wheel_hub_od + 6.0;
translate([-spacing / 2, 0, 0]) single_wheel();
translate([ spacing / 2, 0, 0]) single_wheel();
