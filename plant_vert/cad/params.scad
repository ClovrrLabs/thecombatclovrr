// =============================================================================
// PlAnt-Vert 100 — Under-$100 Meta Plastic Antweight (1 lb / 454 g)
// =============================================================================
// Archetype: 2WD Direct-Drive Brushless Vertical Spinner + Hinged Ground Forks
// Ruleset:   SPARC Plastic Antweight (PLA / PLA+ / PETG / ABS only; 454 g max)
// Print:     FDM 0.4 mm nozzle, zero supports required on all 5 parts.

$fn = 56;
tol_clear = 0.25;         // General drop-in clearance (mm)
tol_press_d = 0.15;       // 3 mm D-shaft press-fit tolerance (mm)

// -----------------------------------------------------------------------------
// 1. Weapon System: 2205 2300KV Brushless Outrunner (Direct-Drive Vertical Disc)
// -----------------------------------------------------------------------------
wep_motor_od = 27.9;      // Standard 2205 stator/bell outer diameter
wep_motor_h = 18.0;       // Motor body length (excluding M5 prop shaft)
wep_mount_bcd_a = 16.0;   // Standard 16x19 mm M3 mounting pattern
wep_mount_bcd_b = 19.0;
wep_shaft_d = 5.0;        // M5 threaded prop shaft
wep_disc_od = 52.0;       // Vertical spinner outer diameter (52 mm -> 2 mm floor clearance!)
wep_disc_t = 16.0;        // Disc thickness (16 mm thick drum/disc for high MOI + durability)
wep_disc_clear_rad = 3.5; // Radial clearance in weapon slot
wep_disc_clear_side = 2.5;// Side clearance per face inside weapon pocket

// -----------------------------------------------------------------------------
// 2. Drive Motors (x2): N20 6V/12V 600-1000 RPM (or 16 mm brushed upgradeable)
// -----------------------------------------------------------------------------
drv_w = 12.0;             // Gearbox width along Y
drv_h = 10.0;             // Gearbox height along Z
drv_len = 26.0;           // Total motor + gearbox length along X
drv_wire_clear = 4.0;
drv_shaft_d = 3.0;
drv_shaft_flat = 2.45;

// -----------------------------------------------------------------------------
// 3. Electronics & 3S LiPo Battery
// -----------------------------------------------------------------------------
// 3S 450mAh 45C-75C LiPo (~55 x 30 x 18 mm, ~42 g)
lipo_l = 56.0;            // Along X
lipo_w = 31.0;            // Along Y
lipo_h = 19.0;            // Along Z
lipo_foam = 2.0;          // EVA shock-absorbing foam around battery

// Electronics Bay (Repeat Budget Ant DESC + FS2A Rx + 20A BLHeli_S Weapon ESC)
elec_bay_l = 32.0;        // Along Y (plenty of room for stacked/side-by-side ESCs + Rx)

// Exterior XT30 Removable Safety Link (SPARC legal, tool-free, 30A+)
xt30_w = 10.4;
xt30_h = 5.4;
xt30_d = 12.0;
xt30_recess = 3.0;

// -----------------------------------------------------------------------------
// 4. Wheels & Ground Clearance (38 mm OD hubs + Dual O-Ring Tires)
// -----------------------------------------------------------------------------
wheel_od = 38.0;
oring_cs = 3.5;           // Metric 31 mm ID x 3.5 mm CS O-rings (2 per wheel)
oring_count = 2;
oring_groove_d = oring_cs * 0.55;
wheel_hub_od = wheel_od - 2 * (oring_cs - oring_groove_d);
wheel_w = 12.0;
wheel_boss_d = 11.0;
wheel_clear_side = 2.0;
wheel_clear_rad = 2.5;

// -----------------------------------------------------------------------------
// 5. Chassis & Armor Envelope (Heavy PlAnt Walls)
// -----------------------------------------------------------------------------
wall_bottom = 3.0;
wall_top = 3.0;
wall_rear = 5.5;
wall_side_guard = 5.5;    // Thick outer wheel guard against horizontals
wall_upright = 7.5;       // Heavy weapon bulkhead uprights (left/right of disc)
wall_internal = 2.8;

ground_clear = 3.0;       // 3 mm bottom clearance
chassis_h = 28.0;         // 28 mm total height -> 38 mm wheels protrude 5 mm top & bottom (invertible!)
chassis_body_h = chassis_h - wall_top;
axle_z = chassis_h / 2;   // 14.0 mm (100% invertible drive!)

// X-Axis Width Layout
wep_slot_w = wep_disc_t + wep_motor_h + 2 * wep_disc_clear_side; // Accommodates motor + disc side-by-side
center_bay_w = max(
    2 * (drv_len + drv_wire_clear) + 6.0,
    lipo_l + 2 * (lipo_foam + tol_clear) + 2 * wall_internal
);
wheel_well_w = wheel_w + 2 * wheel_clear_side;
chassis_w = center_bay_w + 2 * (wheel_well_w + wall_side_guard);

// Y-Axis Length Layout (Rear = 0, Front = chassis_l)
lipo_bay_l = lipo_w + 2 * (lipo_foam + tol_clear);
lipo_y0 = wall_rear;
lipo_y1 = lipo_y0 + lipo_bay_l;

elec_y0 = lipo_y1 + wall_internal;
elec_y1 = elec_y0 + elec_bay_l;

motor_pocket_l = drv_w + 2 * tol_clear;
motor_y0 = elec_y1 + wall_internal;
motor_y1 = motor_y0 + motor_pocket_l;
axle_y = (motor_y0 + motor_y1) / 2;

// Front weapon bay extends forward of the drive bulkhead
// Raised weapon towers (uprights) hold the 2205 outrunner at Z = 23 mm so the 52 mm disc
// clears the arena floor (Z = -5 mm) by 2.0 mm while biting aggressively!
wep_axle_y = motor_y1 + wall_internal + wep_disc_od / 2 + wep_disc_clear_rad;
wep_axle_z = 23.0;
wep_tower_h = 34.0;
chassis_l = wep_axle_y + 16.0; // Uprights wrap forward around weapon axle

// Wheel wells centered on rear/mid drive axle
wheel_well_l = wheel_od + 2 * wheel_clear_rad;
wheel_well_y0 = axle_y - wheel_well_l / 2;
wheel_well_y1 = axle_y + wheel_well_l / 2;

// -----------------------------------------------------------------------------
// 6. Fasteners (M3 Socket Head / Countersunk Screws)
// -----------------------------------------------------------------------------
m3_d = 3.0;
m3_pilot_d = 2.65;        // Self-tapping into PLA+
m3_clear_d = 3.4;
m3_csk_d = 6.2;
m3_csk_h = 1.9;

lid_screw_pts = [
    [-center_bay_w / 2 + 4.5, wall_rear + 4.5],
    [ center_bay_w / 2 - 4.5, wall_rear + 4.5],
    [-center_bay_w / 2 + 4.5, elec_y0 + elec_bay_l / 2],
    [ center_bay_w / 2 - 4.5, elec_y0 + elec_bay_l / 2],
    [-center_bay_w / 2 + 4.5, motor_y1 + wall_internal / 2],
    [ center_bay_w / 2 - 4.5, motor_y1 + wall_internal / 2]
];

// Hinged Front Fork Mounts (flanking the weapon bay)
fork_w = 10.0;
fork_l = 46.0;
fork_h = 12.0;
fork_mount_xs = [-(wep_slot_w / 2 + wall_upright + fork_w / 2 + 1.0),
                  (wep_slot_w / 2 + wall_upright + fork_w / 2 + 1.0)];
fork_pivot_y = chassis_l - 8.0;
fork_pivot_z = 9.0;

// LED viewing window above electronics bay (FS2A Rx + DESC status LED)
led_x = 0;
led_y = elec_y0 + elec_bay_l / 2;
led_d = 5.5;
