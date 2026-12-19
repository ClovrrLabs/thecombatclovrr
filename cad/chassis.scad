// =============================================================================
// Main Unibody Chassis — 2WD Fairyweight / PlAnt Combat Robot
// =============================================================================
// Print orientation: Flat on bottom face (Z = 0), NO supports required.
// Material: Rigid PLA / PLA+ (SPARC PlAnt compliant).

include <params.scad>

eps = 0.05;

// Helper: 2D rounded rectangle centered on X, starting at Y = 0
module rounded_rect_2d(w, l, r) {
    hull() {
        for (sx = [-1, 1]) {
            translate([sx * (w / 2 - r), r]) circle(r = r);
            translate([sx * (w / 2 - r), l - r]) circle(r = r);
        }
    }
}

// Helper: Regular hexagon for captive nut trap (flat-to-flat width = w_flat)
module hex_nut_2d(w_flat) {
    r_circum = w_flat / (2 * cos(30));
    circle(r = r_circum, $fn = 6);
}

module chassis() {
    switch_x = center_bay_w / 2 + wheel_well_w / 2;
    lipo_inner_x = lipo_l + 2 * (lipo_foam_pad + tol_clearance);
    esc_inner_x = esc_l + 2 * tol_clearance;
    motor_z0 = axle_z - n20_h / 2 - tol_clearance;

    difference() {
        // 1. Solid outer unibody envelope
        linear_extrude(height = chassis_body_h)
            rounded_rect_2d(chassis_w, chassis_l, r = 4.0);

        // 2. Left & Right Recessed Wheel Wells (cut completely through Z)
        for (sx = [-1, 1]) {
            well_x = sx * (center_bay_w / 2 + wheel_well_w / 2);
            translate([well_x - wheel_well_w / 2, wheel_well_y0, -eps])
                cube([wheel_well_w, wheel_well_l, chassis_body_h + 2 * eps]);
        }

        // 3. Dedicated Walled LiPo Battery Bay (rear, away from front impact zone)
        translate([-lipo_inner_x / 2, lipo_y0, wall_bottom])
            cube([lipo_inner_x, lipo_bay_l, chassis_body_h - wall_bottom + eps]);

        // 4. N20 Motor Pockets (Left & Right, centered on axle_y and axle_z)
        for (sx = [-1, 1]) {
            pocket_len = n20_len + n20_wire_clear;
            pocket_x0 = (sx == -1)
                ? (-center_bay_w / 2)
                : ( center_bay_w / 2 - pocket_len);

            // Main motor pocket
            translate([pocket_x0, motor_y0, motor_z0])
                cube([pocket_len, motor_pocket_l, chassis_body_h - motor_z0 + eps]);

            // D-shaft pass-through bore into wheel well
            translate([sx * (center_bay_w / 2), axle_y, axle_z])
                rotate([0, 90, 0])
                    cylinder(h = 4.0, d = n20_shaft_d + 2.2, center = true);

            // Mechanical zip-tie retention channel under each N20 gearbox
            // Allows strapping motors down mechanically even with top plate removed
            strap_x = sx * (center_bay_w / 2 - 8.0);
            translate([strap_x - 1.75, motor_y0 - 2.0, motor_z0 - 2.4])
                cube([3.5, motor_pocket_l + 4.0, 2.5]);
            // Vertical zip-tie pass slots on front & rear edges of motor cradle
            for (sy = [motor_y0 - 2.0, motor_y1 + 0.1]) {
                translate([strap_x - 1.75, sy, motor_z0 - 2.4])
                    cube([3.5, 1.9, chassis_body_h - motor_z0 + 2.5]);
            }
        }

        // Center wire-gap cavity between the two N20 motor tails
        translate([-4.0, motor_y0, motor_z0])
            cube([8.0, motor_pocket_l, chassis_body_h - motor_z0 + eps]);

        // 5. Malenki Nano ESC+Rx Mounting Bay (with raised standoff floor)
        translate([-esc_inner_x / 2, esc_y0, wall_bottom + esc_standoff_h])
            cube([esc_inner_x, esc_bay_l, chassis_body_h - wall_bottom - esc_standoff_h + eps]);

        // Wire relief pockets to left and right of ESC bay (clear of lid screw bosses)
        for (sx = [-1, 1]) {
            side_wire_w = (center_bay_w / 2 - esc_inner_x / 2) - boss_d - 1.5;
            if (side_wire_w > 3.0) {
                wx0 = (sx == -1) ? (-esc_inner_x / 2 - side_wire_w) : (esc_inner_x / 2);
                translate([wx0, esc_y0 + 1.0, wall_bottom + 1.0])
                    cube([side_wire_w, esc_bay_l - 2.0, chassis_body_h]);
            }
        }

        // 6. Internal Wire Routing Channels (through bulkheads)
        // LiPo bay -> Motor center gap -> ESC bay
        translate([-4.0, lipo_y1 - eps, wall_bottom + 5.0])
            cube([8.0, motor_y0 - lipo_y1 + 2 * eps, chassis_body_h]);
        translate([-4.0, motor_y1 - eps, wall_bottom + 5.0])
            cube([8.0, esc_y0 - motor_y1 + 2 * eps, chassis_body_h]);

        // 7. Exterior Power Switch / Removable Link Cutout (Rear-Right Sponson)
        // Recessed so arena walls/impacts cannot toggle it; operable without tools
        switch_z_center = chassis_body_h * 0.52;
        // Exterior finger recess
        translate([
            switch_x - (switch_body_w + 3.0) / 2,
            -eps,
            switch_z_center - (switch_body_h + 2.5) / 2
        ])
            cube([switch_body_w + 3.0, switch_recess + eps, switch_body_h + 2.5]);

        // Switch / JST-link body pocket
        translate([
            switch_x - (switch_body_w + 2 * tol_clearance) / 2,
            switch_recess - eps,
            switch_z_center - (switch_body_h + 2 * tol_clearance) / 2
        ])
            cube([
                switch_body_w + 2 * tol_clearance,
                switch_body_d + 2.0,
                chassis_body_h // Open from top for easy drop-in assembly
            ]);

        // Wire channel from rear-right switch pocket into LiPo bay
        translate([lipo_inner_x / 2 - eps, lipo_y0 + 3.0, wall_bottom + 4.0])
            cube([
                (switch_x - switch_body_w / 2) - lipo_inner_x / 2 + 3.0,
                6.0,
                chassis_body_h
            ]);

        // 8. Weight-reduction pockets in rear-left & front-left/right sponsons
        // Rear-left sponson (balances switch pocket on rear-right)
        mirror([1, 0, 0])
            translate([
                switch_x - (switch_body_w) / 2,
                wall_rear,
                wall_bottom + 1.0
            ])
                cube([switch_body_w, wheel_well_y0 - wall_rear - 3.0, chassis_body_h]);

        // Front-left & front-right sponsons (in front of wheel wells, behind front bulkhead)
        front_sponson_l = (chassis_l - wall_front - 2.5) - (wheel_well_y1 + 2.5);
        if (front_sponson_l > 4.0) {
            for (sx = [-1, 1]) {
                sponson_w = wheel_well_w - 2.0;
                sponson_x0 = (sx == -1)
                    ? (-center_bay_w / 2 - wheel_well_w + 1.0)
                    : ( center_bay_w / 2 + 1.0);
                translate([sponson_x0, wheel_well_y1 + 2.5, wall_bottom])
                    cube([sponson_w, front_sponson_l, chassis_body_h - wall_bottom + eps]);
            }
        }

        // 9. Front Wedge Mounting Holes + Captive Hex Nut Traps (3-bolt fast pit swap)
        for (mx = wedge_mount_xs) {
            // Clearance through-hole in front armor bulkhead
            translate([mx, chassis_l - wall_front - eps, wedge_mount_z])
                rotate([-90, 0, 0])
                    cylinder(h = wall_front + 2 * eps, d = screw_clear_d);

            // Captive hex nut trap on inside face of front bulkhead
            if (use_nut_traps) {
                translate([mx, chassis_l - wall_front - eps, wedge_mount_z])
                    rotate([-90, 0, 0])
                        linear_extrude(height = nut_h + 0.5)
                            hex_nut_2d(nut_flat_w + tol_clearance);
            }
        }

        // 10. Top Plate Self-Tapping Fastener Pilot Holes (6 perimeter bosses)
        for (pt = lid_screw_pts) {
            translate([pt[0], pt[1], wall_bottom + 1.5])
                cylinder(h = chassis_body_h - wall_bottom, d = screw_pilot_d);
        }
    }
}

chassis();
