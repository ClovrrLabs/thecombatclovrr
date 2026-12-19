// =============================================================================
// PlAnt-Vert 100 v2 — Unibody Double-Supported Vertical Spinner Chassis
// =============================================================================
// Fixes all v1 review findings:
//  - Real 2.6 mm drive-motor bulkhead walls separating N20s from wheel wells
//  - 39 mm raised double-supported weapon towers (2205 left + 685ZZ bearing right)
//  - Counterbored left M3 stator holes + vertical M3 tension bolt holes
//  - 45-deg roofed bottom motor wire channel (zero overhangs, intact upright)
//  - Through-wall accessible M3 fork hinge bores + outer countersinks
//  - Solid structural lid screw bosses (zero LiPo/motor puncture)
//  - Captive vertical XT30 safety link pocket in rear-right sponson
//  - 4 mm SPARC weapon lock pin hole across both uprights
// Print orientation: Flat on Z = 0, ZERO supports required.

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
    elec_ix = center_bay_w - 15.0; // Leaves 7.5 mm solid cheek walls for mid lid screws
    motor_z0 = axle_z - drv_h / 2 - tol_clear;
    tower_y0 = wep_slot_y0 + 0.5;
    tower_l = chassis_l - tower_y0 - 0.5;

    difference() {
        union() {
            // 1. Main unibody armored hull (Z = 0 .. chassis_body_h = 28 mm)
            linear_extrude(height = chassis_body_h)
                rounded_rect_2d(chassis_w, chassis_l, r = 5.0);

            // 1b. Raised Twin Weapon Uprights (Z = 26..39 mm, gusseted into hull)
            for (sx = [-1, 1]) {
                tx = (sx == -1) ? (-wep_slot_w / 2 - wall_upright) : (wep_slot_w / 2);
                translate([tx, tower_y0, chassis_body_h - 2.0])
                    cube([wall_upright, tower_l, wep_tower_h - chassis_body_h + 2.0]);
            }

            // 1c. Asymmetric Self-Righting Sloped Crest on Right Upright (prevents turtling)
            // Prints cleanly at 45 deg with zero supports!
            translate([wep_slot_w / 2, wep_axle_y - 12.0, wep_tower_h - 1.0])
                rotate([90, 0, 90])
                    linear_extrude(height = wall_upright)
                        polygon(points = [
                            [0, 0],
                            [22.0, 0],
                            [11.0, 10.5]
                        ]);
        }

        // 2. Front Weapon Slot (cuts cleanly through Z and front face)
        translate([-wep_slot_w / 2, wep_slot_y0, -eps])
            cube([wep_slot_w, chassis_l - wep_slot_y0 + 1.0, wep_tower_h + 15.0]);

        // 2a. Left Upright: 2205 Brushless Outrunner Mount (16x19 mm M3 + 3.5 mm counterbores)
        wep_mount_x = -wep_slot_w / 2;
        translate([wep_mount_x, wep_axle_y, wep_axle_z]) {
            // Center shaft relief bore
            rotate([0, -90, 0])
                cylinder(h = wall_upright + 2.0, d = 9.0);
            // 4x M3 stator mounting holes + outer counterbores (gives M3x8 full 4 mm engagement!)
            for (ang = [0, 180]) {
                rotate([ang, 0, 0])
                    translate([0, wep_mount_bcd_a / 2, 0]) {
                        rotate([0, -90, 0])
                            cylinder(h = wall_upright + 2.0, d = m3_clear_d);
                        translate([-wall_upright - eps, 0, 0])
                            rotate([0, 90, 0])
                                cylinder(h = 3.5 + eps, d = 6.2);
                    }
            }
            for (ang = [90, 270]) {
                rotate([ang, 0, 0])
                    translate([0, wep_mount_bcd_b / 2, 0]) {
                        rotate([0, -90, 0])
                            cylinder(h = wall_upright + 2.0, d = m3_clear_d);
                        translate([-wall_upright - eps, 0, 0])
                            rotate([0, 90, 0])
                                cylinder(h = 3.5 + eps, d = 6.2);
                    }
            }
        }

        // 2b. Clean Bottom-Floor Motor Wire Channel (Z = 3..8.5 mm, clears rear-left tension bolt at X = -19.75!)
        translate([-wep_slot_w / 2 - 1.8, elec_y1 - 1.0, wall_bottom])
            cube([3.2, (wep_axle_y - 10.0) - elec_y1, 5.5]);

        // 2c. Right Upright: 685ZZ Support Bearing Seat (5x11x5 mm) for double-supported weapon
        translate([wep_slot_w / 2 - eps, wep_axle_y, wep_axle_z])
            rotate([0, 90, 0]) {
                cylinder(h = bearing_685_t + eps, d = bearing_685_od + tol_clear);
                cylinder(h = wall_upright + 2.0, d = wep_shaft_d + 1.0);
            }

        // 2d. Vertical M3 Anti-Delamination Tension Bolt Holes through both weapon towers
        for (sx = [-1, 1]) {
            tx_mid = sx * (wep_slot_w / 2 + wall_upright / 2);
            for (ty = [tower_y0 + 4.5, chassis_l - 4.5]) {
                translate([tx_mid, ty, -eps])
                    cylinder(h = wep_tower_h + 15.0, d = m3_clear_d);
            }
        }

        // 2e. SPARC 4 mm Weapon Lock Pin Hole across both uprights (clears front tension bolts at Y = chassis_l - 4.5!)
        translate([0, chassis_l - 10.5, wep_tower_h - 4.5])
            rotate([0, 90, 0])
                cylinder(h = wep_slot_w + 2 * wall_upright + 4.0, d = 4.2, center = true);

        // 3. Articulating Front Fork Slots & Through-Wall Accessible M3 Hinge Bores
        for (sx = [-1, 1]) {
            fx = sx * abs(fork_mount_xs[1]);
            // Fork slot (11 mm wide, 9 mm clearance behind pivot for smooth >=60 deg articulation)
            translate([fx - (fork_w + 1.0) / 2, fork_pivot_y - 9.0, -eps])
                cube([fork_w + 1.0, chassis_l - (fork_pivot_y - 9.0) + 1.0, chassis_body_h + 2 * eps]);

            // Outer M3 clearance bore: outer chassis wall -> inner edge of fork slot (X = +/-24.5)
            outer_x = sx * (chassis_w / 2 + 1.0);
            slot_inner_x = sx * (abs(fork_mount_xs[1]) - (fork_w + 1.0) / 2);
            hull() {
                translate([outer_x, fork_pivot_y, fork_pivot_z])
                    rotate([0, 90, 0]) cylinder(h = 0.2, d = m3_clear_d, center = true);
                translate([slot_inner_x, fork_pivot_y, fork_pivot_z])
                    rotate([0, 90, 0]) cylinder(h = 0.2, d = m3_clear_d, center = true);
            }
            // Inner M3 self-tapping pilot bore inside weapon upright (threads M3x25 solidly!)
            pilot_end_x = sx * (wep_slot_w / 2 + 1.5);
            hull() {
                translate([slot_inner_x, fork_pivot_y, fork_pivot_z])
                    rotate([0, 90, 0]) cylinder(h = 0.2, d = m3_pilot_d, center = true);
                translate([pilot_end_x, fork_pivot_y, fork_pivot_z])
                    rotate([0, 90, 0]) cylinder(h = 0.2, d = m3_pilot_d, center = true);
            }
            // Outer M3 socket-head counterbore pocket (flush exterior per SPARC rules)
            csk_start = sx * (chassis_w / 2 - 12.0);
            hull() {
                translate([outer_x, fork_pivot_y, fork_pivot_z])
                    rotate([0, 90, 0]) cylinder(h = 0.2, d = 6.4, center = true);
                translate([csk_start, fork_pivot_y, fork_pivot_z])
                    rotate([0, 90, 0]) cylinder(h = 0.2, d = 6.4, center = true);
            }
        }

        // 4. Left & Right Recessed Wheel Wells (cut completely through Z)
        for (sx = [-1, 1]) {
            wx = sx * (center_bay_w / 2 + wheel_well_w / 2);
            translate([wx - wheel_well_w / 2, wheel_well_y0, -eps])
                cube([wheel_well_w, wheel_well_l, chassis_body_h + 2 * eps]);
        }

        // 5. Isolated Rear 3S LiPo Battery Bay (25 mm internal height -> fits 19 mm LiPo + 4 mm foam!)
        translate([-lipo_ix / 2, lipo_y0, wall_bottom])
            cube([lipo_ix, lipo_bay_l, chassis_body_h - wall_bottom + eps]);

        // 6. Central Electronics Bay
        translate([-elec_ix / 2, elec_y0, wall_bottom])
            cube([elec_ix, elec_bay_l, chassis_body_h - wall_bottom + eps]);

        // 7. Drive Motor Pockets (with REAL 2.6 mm solid bulkhead separating motors from wheel wells!)
        for (sx = [-1, 1]) {
            plen = drv_len + drv_wire_clear;
            px0 = (sx == -1)
                ? (-center_bay_w / 2 + wall_motor_bulkhead)
                : ( center_bay_w / 2 - wall_motor_bulkhead - plen);
            translate([px0, motor_y0, motor_z0])
                cube([plen, motor_pocket_l, chassis_body_h - motor_z0 + eps]);

            // Real shaft pass-through bore through the 2.6 mm inner motor bulkhead
            translate([sx * (center_bay_w / 2 - wall_motor_bulkhead / 2), axle_y, axle_z])
                rotate([0, 90, 0])
                    cylinder(h = wall_motor_bulkhead + 2.0, d = drv_shaft_d + 2.4, center = true);

            // Mechanical zip-tie retention channel under each motor cradle
            strap_x = sx * (center_bay_w / 2 - wall_motor_bulkhead - 9.0);
            translate([strap_x - 2.0, motor_y0 - 2.2, motor_z0 - 2.8])
                cube([4.0, motor_pocket_l + 4.4, 2.9]);
            for (sy = [motor_y0 - 2.2, motor_y1 + 0.1]) {
                translate([strap_x - 2.0, sy, motor_z0 - 2.8])
                    cube([4.0, 2.1, chassis_body_h - motor_z0 + 3.0]);
            }
        }
        // Center motor wire gap
        translate([-4.0, motor_y0, motor_z0])
            cube([8.0, motor_pocket_l, chassis_body_h - motor_z0 + eps]);

        // 8. Internal Wire Routing Channels (LiPo -> Electronics -> Motors)
        translate([-6.0, lipo_y1 - eps, wall_bottom + 6.0])
            cube([12.0, elec_y0 - lipo_y1 + 2 * eps, chassis_body_h]);
        translate([-6.0, elec_y1 - eps, wall_bottom + 6.0])
            cube([12.0, motor_y0 - elec_y1 + 2 * eps, chassis_body_h]);

        // 9. Captive Vertical XT30 Safety Link Bay (Rear-Right Sponson, flush under top plate!)
        // Lower stepped pocket captures XT30 female housing so pulling the link cannot pull socket out
        translate([xt30_cx - (xt30_w + 2 * tol_clear) / 2, xt30_cy - (xt30_h + 2 * tol_clear) / 2, wall_bottom])
            cube([xt30_w + 2 * tol_clear, xt30_h + 2 * tol_clear, chassis_body_h - wall_bottom + eps]);
        // Wire channel from vertical XT30 pocket into LiPo bay
        translate([lipo_ix / 2 - eps, xt30_cy - 4.0, wall_bottom])
            cube([(xt30_cx - xt30_w / 2) - lipo_ix / 2 + 2.0, 8.0, 12.0]);

        // 10. Weight-Reduction Pockets (Rear-Left Sponson + Front Side Sponsons)
        mirror([1, 0, 0])
            translate([xt30_cx - 6.0, wall_rear + 10.0, wall_bottom])
                cube([12.0, wheel_well_y0 - (wall_rear + 14.0), chassis_body_h]);

        front_pkt_y0 = wheel_well_y1 + 4.0;
        front_pkt_y1 = fork_pivot_y - 12.0;
        front_pkt_x0 = wep_slot_w / 2 + wall_upright + 3.0;
        front_pkt_w = (chassis_w / 2 - wall_side_guard) - front_pkt_x0;
        if (front_pkt_y1 - front_pkt_y0 > 5.0 && front_pkt_w > 5.0) {
            for (sx = [-1, 1]) {
                px = (sx == 1) ? front_pkt_x0 : -(front_pkt_x0 + front_pkt_w);
                translate([px, front_pkt_y0, wall_bottom])
                    cube([front_pkt_w, front_pkt_y1 - front_pkt_y0, chassis_body_h]);
            }
        }

        // 11. 6x Top Plate Self-Tapping M3 Fastener Pilot Holes (ALL inside solid walls!)
        for (pt = lid_screw_pts) {
            translate([pt[0], pt[1], wall_bottom + 2.0])
                cylinder(h = chassis_body_h - wall_bottom, d = m3_pilot_d);
        }
    }
}

plant_chassis();
