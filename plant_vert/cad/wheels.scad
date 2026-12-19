// =============================================================================
// PlAnt-Vert 100 — 38 mm OD 3D-Printed Wheel Hubs (Pair, Dual O-Ring Grooves)
// =============================================================================
// Print orientation: Flat on wheel face (Z = 0), 100% infill, ZERO supports!

include <params.scad>

eps = 0.05;

module d_shaft_2d() {
    d_eff = drv_shaft_d + tol_press_d;
    flat_eff = drv_shaft_flat + tol_press_d;
    r = d_eff / 2;
    intersection() {
        circle(r = r);
        translate([-r, -r])
            square([d_eff, flat_eff]);
    }
}

module single_wheel() {
    g_space = oring_cs + 1.2;
    z0 = (wheel_w - (oring_count - 1) * g_space) / 2;

    difference() {
        cylinder(h = wheel_w, d = wheel_hub_od);

        // Dual O-ring tire grooves
        for (i = [0 : oring_count - 1]) {
            gz = z0 + i * g_space;
            translate([0, 0, gz])
                rotate_extrude()
                    translate([wheel_hub_od / 2 + oring_cs / 2 - oring_groove_d, 0, 0])
                        circle(d = oring_cs + 0.15);
        }

        // Lightening pockets on both faces
        r_out = wheel_hub_od / 2 - oring_groove_d - 2.6;
        r_in = wheel_boss_d / 2;
        if (r_out > r_in + 1.5) {
            for (zf = [-eps, wheel_w - 2.2]) {
                translate([0, 0, zf])
                    difference() {
                        cylinder(h = 2.2 + eps, r = r_out);
                        cylinder(h = 2.2 + 2 * eps, r = r_in);
                    }
            }
        }

        // 3 mm D-shaft press-fit bore
        translate([0, 0, -eps])
            linear_extrude(height = wheel_w + 2 * eps)
                d_shaft_2d();
    }
}

spacing = wheel_hub_od + 6.0;
translate([-spacing / 2, 0, 0]) single_wheel();
translate([ spacing / 2, 0, 0]) single_wheel();
