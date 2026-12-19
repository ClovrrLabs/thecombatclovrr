// =============================================================================
// Removable Top Plate / Armor Lid with Countersunk Fasteners & Motor Clamps
// =============================================================================
// Print orientation: Flat on outer top face (inverted for printing, Z = 0),
// NO supports required. Includes integrated underside N20 motor clamping pads
// and a chamfered power LED viewing port directly over the Malenki Nano.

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

module top_plate_installed() {
    // Sits from Z = 0 (underside) to Z = wall_top (outer top face)
    // Underside features extend down into negative Z (trimmed to exact clearance)
    motor_clamp_drop = (chassis_body_h - (axle_z + n20_h / 2)) - tol_clearance;
    lipo_pad_drop = (chassis_body_h - (wall_bottom + lipo_h + lipo_foam_pad)) - tol_clearance;

    difference() {
        union() {
            // Main armor lid profile
            linear_extrude(height = wall_top)
                rounded_rect_2d(chassis_w, chassis_l, r = 4.0);

            // Integrated underside N20 motor retention clamp blocks (no glue needed!)
            if (motor_clamp_drop > 0.5) {
                for (sx = [-1, 1]) {
                    clamp_len = n20_len - 4.0;
                    clamp_x0 = (sx == -1)
                        ? (-center_bay_w / 2 + 1.5)
                        : ( center_bay_w / 2 - 1.5 - clamp_len);
                    translate([clamp_x0, motor_y0 + 1.0, -motor_clamp_drop])
                        cube([clamp_len, motor_pocket_l - 2.0, motor_clamp_drop + eps]);
                }
            }

            // Gentle LiPo hold-down rib on underside (keeps battery seated with foam)
            if (lipo_pad_drop > 0.5) {
                translate([-lipo_l * 0.35, lipo_y0 + lipo_bay_l / 2 - 2.0, -min(lipo_pad_drop, 2.5)])
                    cube([lipo_l * 0.70, 4.0, min(lipo_pad_drop, 2.5) + eps]);
            }
        }

        // Wheel well cutouts (match chassis so wheels protrude above top plate for invertibility)
        for (sx = [-1, 1]) {
            well_x = sx * (center_bay_w / 2 + wheel_well_w / 2);
            translate([well_x - wheel_well_w / 2, wheel_well_y0, -10.0])
                cube([wheel_well_w, wheel_well_l, wall_top + 12.0]);
        }

        // 6x Countersunk fastener holes (flush with top surface)
        for (pt = lid_screw_pts) {
            // Clearance shaft
            translate([pt[0], pt[1], -eps])
                cylinder(h = wall_top + 2 * eps, d = screw_clear_d);
            // Countersink cone
            translate([pt[0], pt[1], wall_top - screw_head_h])
                cylinder(h = screw_head_h + eps, d1 = screw_clear_d, d2 = screw_head_d);
        }

        // Power LED viewing port directly over Malenki Nano (SPARC safety requirement)
        translate([led_hole_x, led_hole_y, -eps])
            cylinder(h = wall_top + 2 * eps, d = led_hole_d);
        translate([led_hole_x, led_hole_y, wall_top - 1.0])
            cylinder(h = 1.0 + eps, d1 = led_hole_d, d2 = led_hole_d + 2.0);
    }
}

// Print-ready orientation: flipped upside down so the flat outer face sits on Z = 0
translate([0, chassis_l, wall_top])
    rotate([180, 0, 0])
        top_plate_installed();
