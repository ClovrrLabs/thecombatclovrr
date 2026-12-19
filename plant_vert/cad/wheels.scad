// =============================================================================
// PlAnt-Vert 100 v2 — 38 mm OD Wheel Hubs (Zero-Overhang + M3 Set-Screw Lock)
// =============================================================================
// Fixes all v1 review findings:
//  - Removed unsupported bottom annular pocket (100% flat Z = 0 -> ZERO overhangs)
//  - 45-degree chamfered V-grooves for O-rings (prints cleanly with zero droop)
//  - Tight 0.05 mm D-shaft fit PLUS radial M3 set-screw bore + captive M3 hex nut trap!
// Print orientation: Flat on Z = 0, 100% infill, ZERO supports!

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
    g_space = oring_cs + 1.0;
    z0 = (wheel_w - (oring_count - 1) * g_space) / 2;

    difference() {
        cylinder(h = wheel_w, d = wheel_hub_od);

        // Dual 45-degree V-grooves for O-rings (zero horizontal overhang!)
        for (i = [0 : oring_count - 1]) {
            gz = z0 + i * g_space;
            translate([0, 0, gz])
                rotate_extrude()
                    polygon(points = [
                        [wheel_hub_od / 2 - oring_groove_d, 0],
                        [wheel_hub_od / 2 + 0.5,  oring_groove_d + 0.5],
                        [wheel_hub_od / 2 + 0.5, -(oring_groove_d + 0.5)]
                    ]);
        }

        // Top-only lightening pocket (bottom face stays 100% flat for support-free printing!)
        r_out = wheel_hub_od / 2 - oring_groove_d - 2.6;
        r_in = wheel_boss_d / 2 + 1.5;
        if (r_out > r_in + 1.2) {
            translate([0, 0, wheel_w - 2.4])
                difference() {
                    cylinder(h = 2.4 + eps, r = r_out);
                    cylinder(h = 2.4 + 2 * eps, r = r_in);
                }
        }

        // Tight 3 mm D-shaft bore
        translate([0, 0, -eps])
            linear_extrude(height = wheel_w + 2 * eps)
                d_shaft_2d();

        // Radial M3 set-screw bore (presses directly onto the D-shaft flat!)
        translate([0, 0, wheel_w / 2])
            rotate([-90, 0, 0])
                cylinder(h = wheel_hub_od / 2 + 1.0, d = m3_pilot_d);

        // Captive M3 hex nut trap inside hub boss for indestructible set-screw grip
        translate([-m3_nut_flat / 2, drv_shaft_d / 2 + 1.2, wheel_w / 2 - m3_nut_flat / 2])
            cube([m3_nut_flat, 2.6, wheel_w]);
    }
}

spacing = wheel_hub_od + 6.0;
translate([-spacing / 2, 0, 0]) single_wheel();
translate([ spacing / 2, 0, 0]) single_wheel();
