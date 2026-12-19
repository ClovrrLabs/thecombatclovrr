// =============================================================================
// PlAnt-Vert 100 — Removable Top Armor Plate (Countersunk M3 + LED Port)
// =============================================================================
// Print orientation: Flipped flat on outer top face (Z = 0), ZERO supports!

include <params.scad>

eps = 0.05;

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
    wep_slot_y0 = motor_y1 + wall_internal;

    difference() {
        union() {
            // Main armor lid covers rear, battery, electronics, and drive bays
            // Stops cleanly ahead of the front weapon slot + fork pivots
            linear_extrude(height = wall_top)
                rounded_rect_2d(chassis_w, wep_slot_y0 + 10.0, r = 5.0);

            // Integrated underside drive-motor retention clamp ribs
            if (motor_clamp_drop > 0.5) {
                for (sx = [-1, 1]) {
                    clen = drv_len - 4.0;
                    cx0 = (sx == -1) ? (-center_bay_w / 2 + 2.0) : (center_bay_w / 2 - 2.0 - clen);
                    translate([cx0, motor_y0 + 1.0, -motor_clamp_drop])
                        cube([clen, motor_pocket_l - 2.0, motor_clamp_drop + eps]);
                }
            }
        }

        // Wheel well cutouts (allows 38 mm wheels to protrude above top lid -> invertible!)
        for (sx = [-1, 1]) {
            wx = sx * (center_bay_w / 2 + wheel_well_w / 2);
            translate([wx - wheel_well_w / 2, wheel_well_y0, -15.0])
                cube([wheel_well_w, wheel_well_l, wall_top + 17.0]);
        }

        // Clearance notch for rear of vertical spinner disc
        translate([-wep_slot_w / 2, wep_slot_y0 - 1.0, -eps])
            cube([wep_slot_w, 15.0, wall_top + 2 * eps]);

        // 6x Countersunk M3 fastener holes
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
translate([0, motor_y1 + wall_internal + 10.0, wall_top])
    rotate([180, 0, 0])
        plant_top_plate_installed();
