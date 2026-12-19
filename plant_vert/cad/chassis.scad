// =============================================================================
// PlAnt-Vert 100 — Main Unibody Vertical Spinner Chassis
// =============================================================================
// Print orientation: Flat on bottom face (Z = 0), ZERO supports required.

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

module plant_chassis() {
    lipo_ix = lipo_l + 2 * (lipo_foam + tol_clear);
    elec_ix = center_bay_w - 14.0;
    motor_z0 = axle_z - drv_h / 2 - tol_clear;
    xt30_x = center_bay_w / 2 + wheel_well_w / 2;

    difference() {
        union() {
            // 1. Main unibody armored hull
            linear_extrude(height = chassis_body_h)
                rounded_rect_2d(chassis_w, chassis_l, r = 5.0);

            // 1b. Raised Twin Weapon Uprights (support 2205 outrunner at wep_axle_z = 23 mm)
            tower_y0 = motor_y1 + wall_internal + 0.5;
            tower_l = chassis_l - tower_y0 - 0.5;
            for (sx = [-1, 1]) {
                tx = (sx == -1) ? (-wep_slot_w / 2 - wall_upright) : (wep_slot_w / 2);
                translate([tx, tower_y0, chassis_body_h - 2.0])
                    cube([wall_upright, tower_l, wep_tower_h - chassis_body_h + 2.0]);
            }
        }

        // 2. Front Weapon Slot (cuts cleanly through Z and front face for vertical spinner)
        // Houses 2205 outrunner on the left upright + 52 mm vertical disc on the right side of slot
        wep_slot_y0 = motor_y1 + wall_internal;
        translate([-wep_slot_w / 2, wep_slot_y0, -eps])
            cube([wep_slot_w, chassis_l - wep_slot_y0 + 1.0, wep_tower_h + 2 * eps]);

        // 2205 Brushless Outrunner M3 Mounting Pattern (16x19 mm) on Left Weapon Upright
        // Centered at Y = wep_axle_y, Z = wep_axle_z
        wep_mount_x = -wep_slot_w / 2;
        translate([wep_mount_x, wep_axle_y, wep_axle_z]) {
            // Center shaft relief bore
            rotate([0, -90, 0])
                cylinder(h = wall_upright + 2.0, d = 9.0);
            // 4x M3 stator mounting holes (16x19 mm cross pattern)
            for (ang = [0, 180]) {
                rotate([ang, 0, 0])
                    translate([0, wep_mount_bcd_a / 2, 0])
                        rotate([0, -90, 0])
                            cylinder(h = wall_upright + 2.0, d = m3_clear_d);
            }
            for (ang = [90, 270]) {
                rotate([ang, 0, 0])
                    translate([0, wep_mount_bcd_b / 2, 0])
                        rotate([0, -90, 0])
                            cylinder(h = wall_upright + 2.0, d = m3_clear_d);
            }
            // Motor wire routing channel from left upright back into electronics bay
            translate([-wall_upright - 1.0, -wep_axle_y + elec_y1 - 2.0, -5.0])
                cube([wall_upright + 2.0, wep_axle_y - elec_y1 + 4.0, 6.0]);
        }

        // Front-side chamfered weight-relief / fork pockets flanking the weapon uprights
        for (fx = fork_mount_xs) {
            // Hinge slot for articulating front fork
            translate([fx - (fork_w + 1.0) / 2, chassis_l - 15.0, -eps])
                cube([fork_w + 1.0, 16.0, chassis_body_h + 2 * eps]);
            // M3 horizontal hinge pin hole across fork slot
            translate([fx, fork_pivot_y, fork_pivot_z])
                rotate([0, 90, 0])
                    cylinder(h = fork_w + 14.0, d = m3_clear_d, center = true);
        }

        // 3. Left & Right Recessed Wheel Wells (cut completely through Z)
        for (sx = [-1, 1]) {
            wx = sx * (center_bay_w / 2 + wheel_well_w / 2);
            translate([wx - wheel_well_w / 2, wheel_well_y0, -eps])
                cube([wheel_well_w, wheel_well_l, chassis_body_h + 2 * eps]);
        }

        // 4. Isolated Rear 3S LiPo Battery Bay (padded, far from front weapon impacts)
        translate([-lipo_ix / 2, lipo_y0, wall_bottom])
            cube([lipo_ix, lipo_bay_l, chassis_body_h - wall_bottom + eps]);

        // 5. Central Electronics Bay (Repeat Budget Ant DESC + FS2A Rx + 20A BLHeli_S ESC)
        translate([-elec_ix / 2, elec_y0, wall_bottom])
            cube([elec_ix, elec_bay_l, chassis_body_h - wall_bottom + eps]);

        // 6. Drive Motor Pockets (Left & Right N20 / 16 mm cradles)
        for (sx = [-1, 1]) {
            plen = drv_len + drv_wire_clear;
            px0 = (sx == -1) ? (-center_bay_w / 2) : (center_bay_w / 2 - plen);
            translate([px0, motor_y0, motor_z0])
                cube([plen, motor_pocket_l, chassis_body_h - motor_z0 + eps]);

            // D-shaft pass-through bore into wheel well
            translate([sx * (center_bay_w / 2), axle_y, axle_z])
                rotate([0, 90, 0])
                    cylinder(h = 6.0, d = drv_shaft_d + 2.6, center = true);

            // Mechanical zip-tie retention channel under each motor cradle
            strap_x = sx * (center_bay_w / 2 - 9.0);
            translate([strap_x - 2.0, motor_y0 - 2.2, motor_z0 - 2.8])
                cube([4.0, motor_pocket_l + 4.4, 2.9]);
            for (sy = [motor_y0 - 2.2, motor_y1 + 0.1]) {
                translate([strap_x - 2.0, sy, motor_z0 - 2.8])
                    cube([4.0, 2.1, chassis_body_h - motor_z0 + 3.0]);
            }
        }
        // Center motor wire gap
        translate([-5.0, motor_y0, motor_z0])
            cube([10.0, motor_pocket_l, chassis_body_h - motor_z0 + eps]);

        // 7. Internal Wire Routing Channels (LiPo -> Electronics -> Motors)
        translate([-6.0, lipo_y1 - eps, wall_bottom + 6.0])
            cube([12.0, elec_y0 - lipo_y1 + 2 * eps, chassis_body_h]);
        translate([-6.0, elec_y1 - eps, wall_bottom + 6.0])
            cube([12.0, motor_y0 - elec_y1 + 2 * eps, chassis_body_h]);

        // 8. Recessed Exterior XT30 Removable Safety Link (Rear-Right Sponson)
        xt30_z = chassis_body_h * 0.50;
        // Finger-pull recess on rear armor face
        translate([xt30_x - (xt30_w + 5.0) / 2, -eps, xt30_z - (xt30_h + 5.0) / 2])
            cube([xt30_w + 5.0, xt30_recess + eps, xt30_h + 5.0]);
        // XT30 bulkhead socket pocket
        translate([xt30_x - (xt30_w + 2 * tol_clear) / 2, xt30_recess - eps, xt30_z - (xt30_h + 2 * tol_clear) / 2])
            cube([xt30_w + 2 * tol_clear, xt30_d + 4.0, chassis_body_h]);
        // Wire slot from XT30 pocket into LiPo bay
        translate([lipo_ix / 2 - eps, lipo_y0 + 5.0, wall_bottom + 5.0])
            cube([(xt30_x - xt30_w / 2) - lipo_ix / 2 + 3.0, 8.0, chassis_body_h]);

        // 9. Rear-Left & Front-Sponson Weight-Reduction Pockets (keeps bot safely under 454 g)
        mirror([1, 0, 0])
            translate([xt30_x - xt30_w / 2 - 1.0, wall_rear + 2.0, wall_bottom])
                cube([xt30_w + 2.0, wheel_well_y0 - wall_rear - 6.0, chassis_body_h]);

        // Front-left & front-right sponson lightening pockets (outside weapon uprights, ahead of wheel wells)
        front_pkt_y0 = wheel_well_y1 + 4.0;
        front_pkt_y1 = chassis_l - 18.0;
        front_pkt_x0 = wep_slot_w / 2 + wall_upright + 2.0;
        front_pkt_w = (chassis_w / 2 - wall_side_guard) - front_pkt_x0;
        if (front_pkt_y1 - front_pkt_y0 > 6.0 && front_pkt_w > 5.0) {
            for (sx = [-1, 1]) {
                px = (sx == 1) ? front_pkt_x0 : -(front_pkt_x0 + front_pkt_w);
                translate([px, front_pkt_y0, wall_bottom])
                    cube([front_pkt_w, front_pkt_y1 - front_pkt_y0, chassis_body_h]);
            }
        }

        // 10. Top Plate Self-Tapping M3 Fastener Pilot Holes (6 perimeter bosses)
        for (pt = lid_screw_pts) {
            translate([pt[0], pt[1], wall_bottom + 2.0])
                cylinder(h = chassis_body_h - wall_bottom, d = m3_pilot_d);
        }
    }
}

plant_chassis();
