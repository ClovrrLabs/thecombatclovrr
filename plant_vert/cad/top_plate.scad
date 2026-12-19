// =============================================================================
// PlAnt-Vert 100 v2 — Removable Top Armor Plate (Zero Tower Collision!)
// =============================================================================
// Terminates cleanly ahead of the raised weapon towers (Y = wep_slot_y0 - 0.3).
// Includes captive XT30 link access cutout, LED port, and motor clamp ribs.
// Print orientation: Flipped flat on outer top face (Z = 0), ZERO supports!

include <params.scad>

eps = 0.05;
lid_l = wep_slot_y0 - 0.3; // Stops cleanly behind raised weapon towers (0.0 mm collision!)

module rounded_rect_2d(w, l, r) {
    hull() {
        for (sx = [-1, 1]) {
            translate([sx * (w / 2 - r), r]) circle(r = r);
            translate([sx * (w / 2 - r), l - r]) circle(r = r);
        }
    }
}

module plant_top_plate_installed() {
    motor_clamp_drop = (chassis_body_h - (axle_z + drv_h / 2)) - tol_clear;

    difference() {
        union() {
            // Main armor lid covering rear, LiPo, electronics, and drive bays
            linear_extrude(height = wall_top)
                rounded_rect_2d(chassis_w, lid_l, r = 5.0);

            // Integrated underside drive-motor retention clamp ribs
            if (motor_clamp_drop > 0.5) {
                for (sx = [-1, 1]) {
                    clen = drv_len - 4.0;
                    cx0 = (sx == -1)
                        ? (-center_bay_w / 2 + wall_motor_bulkhead + 2.0)
                        : ( center_bay_w / 2 - wall_motor_bulkhead - 2.0 - clen);
                    translate([cx0, motor_y0 + 1.0, -motor_clamp_drop])
                        cube([clen, motor_pocket_l - 2.0, motor_clamp_drop + eps]);
                }
            }
        }

        // Wheel well cutouts (38 mm wheels protrude above top lid)
        for (sx = [-1, 1]) {
            wx = sx * (center_bay_w / 2 + wheel_well_w / 2);
            translate([wx - wheel_well_w / 2, wheel_well_y0, -15.0])
                cube([wheel_well_w, wheel_well_l, wall_top + 17.0]);
        }

        // Captive Vertical XT30 Safety Link Access Slot (tight pass-through captures flanged/epoxied XT30-F below)
        translate([xt30_cx - (xt30_w + 0.6) / 2, xt30_cy - (xt30_h + 0.6) / 2, -eps])
            cube([xt30_w + 0.6, xt30_h + 0.6, wall_top + 2 * eps]);

        // 6x Countersunk M3 fastener holes (aligned to solid chassis bosses)
        for (pt = lid_screw_pts) {
            translate([pt[0], pt[1], -eps])
                cylinder(h = wall_top + 2 * eps, d = m3_clear_d);
            translate([pt[0], pt[1], wall_top - m3_csk_h])
                cylinder(h = m3_csk_h + eps, d1 = m3_clear_d, d2 = m3_csk_d);
        }

        // Chamfered Power LED viewing port over electronics bay (SPARC safety)
        translate([led_x, led_y, -eps])
            cylinder(h = wall_top + 2 * eps, d = led_d);
        translate([led_x, led_y, wall_top - 1.2])
            cylinder(h = 1.2 + eps, d1 = led_d, d2 = led_d + 2.4);
    }
}

// Print-ready orientation: flipped flat on outer top face (Z = 0)
translate([0, lid_l, wall_top])
    rotate([180, 0, 0])
        plant_top_plate_installed();
