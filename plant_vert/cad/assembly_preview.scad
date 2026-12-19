// =============================================================================
// PlAnt-Vert 100 — Full Assembled 3D Preview (Printed Parts + Hardware Mockups)
// =============================================================================
// Note: Motor/shaft/bolt mockups are for visual verification ONLY; production
// printable STLs are built separately via scripts/build_stls.sh.

include <params.scad>
use <chassis.scad>
use <weapon_disc.scad>
use <forks.scad>
use <top_plate.scad>
use <wheels.scad>

floor_lift = wheel_od / 2 - axle_z; // 19 - 14 = 5.0 mm (wheels & forks sit at Z = 0)

module mockup_n20_motor(side) {
    // N20 10x12x26 mm gearmotor body + protruding 3 mm D-shaft into wheel hub
    translate([side * (center_bay_w / 2 - drv_len / 2), axle_y, axle_z])
        cube([drv_len, drv_w, drv_h], center = true);
    // 3 mm shaft extending out through inner wall into wheel center
    shaft_len = wheel_well_w + 4.0;
    translate([side * (center_bay_w / 2 + wheel_well_w / 2 - 2.0), axle_y, axle_z])
        rotate([0, 90, 0])
            cylinder(h = shaft_len, d = drv_shaft_d, center = true);
}

module mockup_2205_weapon_motor() {
    // 2205 brushless outrunner mounted on left upright + M5 shaft through spinner disc
    translate([-wep_slot_w / 2, wep_axle_y, wep_axle_z])
        rotate([0, 90, 0]) {
            cylinder(h = wep_motor_h, d = wep_motor_od);
            // M5 prop shaft extending through the vertical spinner disc
            cylinder(h = wep_motor_h + wep_disc_clear_side + wep_disc_t + 2.0, d = wep_shaft_d);
        }
}

translate([0, 0, floor_lift]) {
    // 1. Printed Chassis
    plant_chassis();

    // 2. Printed Top Armor Plate
    translate([0, 0, chassis_body_h])
        plant_top_plate_installed();

    // 3. Printed Vertical Spinner Disc
    disc_x = -wep_slot_w / 2 + wep_motor_h + wep_disc_clear_side;
    translate([disc_x, wep_axle_y, wep_axle_z])
        rotate([0, 90, 0])
            vertical_spinner_disc();

    // 4. Printed Hinged Front Forks + M3 Hinge Bolts
    for (fx = fork_mount_xs) {
        translate([fx - fork_w / 2, fork_pivot_y, fork_pivot_z])
            rotate([90, 0, 90])
                single_fork();
        // M3 hinge bolt connecting fork to chassis ears
        translate([fx, fork_pivot_y, fork_pivot_z])
            rotate([0, 90, 0])
                cylinder(h = fork_w + 10.0, d = m3_d, center = true);
    }

    // 5. Printed 38 mm Drive Wheels (independent left & right)
    for (sx = [-1, 1]) {
        wx = sx * (center_bay_w / 2 + wheel_well_w / 2);
        translate([wx - wheel_w / 2, axle_y, axle_z])
            rotate([0, 90, 0])
                single_wheel();
    }

    // 6. Off-the-Shelf Hardware Mockups (2x N20 motors/shafts + 2205 weapon motor)
    mockup_n20_motor(-1);
    mockup_n20_motor( 1);
    mockup_2205_weapon_motor();
}
