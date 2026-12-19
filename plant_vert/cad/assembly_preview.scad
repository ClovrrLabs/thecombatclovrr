// =============================================================================
// PlAnt-Vert 100 v2 — Honest Full Assembled 3D Preview (Real Hardware Dimensions)
// =============================================================================
include <params.scad>
use <chassis.scad>
use <weapon_disc.scad>
use <forks.scad>
use <top_plate.scad>
use <wheels.scad>

floor_lift = -z_floor; // +5.0 mm so 38 mm wheels & fork tips sit flush at Z = 0

module mockup_n20_motor(side) {
    // Real 10x12x26 mm N20 seated inside the 2.6 mm inner motor bulkhead
    motor_cx = side * (center_bay_w / 2 - wall_motor_bulkhead - drv_len / 2);
    translate([motor_cx, axle_y, axle_z])
        cube([drv_len, drv_w, drv_h], center = true);
    // Real 10.0 mm N20 D-shaft extending through 2.6 mm bulkhead into wheel hub!
    shaft_start = side * (center_bay_w / 2 - wall_motor_bulkhead);
    translate([shaft_start + side * (drv_shaft_len / 2), axle_y, axle_z])
        rotate([0, 90, 0])
            cylinder(h = drv_shaft_len, d = drv_shaft_d, center = true);
}

module mockup_2205_weapon_motor() {
    // 2205 outrunner mounted on left upright + real 13 mm M5 shaft into 685ZZ bearing
    translate([-wep_slot_w / 2, wep_axle_y, wep_axle_z])
        rotate([0, 90, 0]) {
            cylinder(h = wep_motor_h, d = wep_motor_od);
            cylinder(h = wep_motor_h + wep_disc_t + wep_disc_clear_right + bearing_685_t, d = wep_shaft_d);
        }
    // 685ZZ support bearing seated in right upright
    translate([wep_slot_w / 2, wep_axle_y, wep_axle_z])
        rotate([0, 90, 0])
            cylinder(h = bearing_685_t, d = bearing_685_od);
}

translate([0, 0, floor_lift]) {
    plant_chassis();

    translate([0, 0, chassis_body_h])
        plant_top_plate_installed();

    // Flush-mounted vertical spinner disc directly against 2205 bell (0.0 mm air gap!)
    disc_x = -wep_slot_w / 2 + wep_motor_h;
    translate([disc_x, wep_axle_y, wep_axle_z])
        rotate([0, 90, 0])
            vertical_spinner_disc();

    // Articulating hinged front forks + accessible M3 hinge bolts
    for (sx = [-1, 1]) {
        fx = sx * abs(fork_mount_xs[1]);
        translate([fx - fork_w / 2, fork_pivot_y, fork_pivot_z])
            rotate([90, 0, 90])
                single_fork();
        translate([sx * (chassis_w / 2 - 14.0), fork_pivot_y, fork_pivot_z])
            rotate([0, 90, 0])
                cylinder(h = 24.0, d = m3_d, center = true);
    }

    // 38 mm drive wheels centered in wheel wells
    for (sx = [-1, 1]) {
        wx = sx * (center_bay_w / 2 + wheel_well_w / 2);
        translate([wx - wheel_w / 2, axle_y, axle_z])
            rotate([0, 90, 0])
                single_wheel();
    }

    mockup_n20_motor(-1);
    mockup_n20_motor( 1);
    mockup_2205_weapon_motor();
}
