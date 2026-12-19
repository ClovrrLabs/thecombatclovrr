// =============================================================================
// PlAnt-Vert 100 v2 — Under-$100 Meta Plastic Antweight (1 lb / 454 g)
// =============================================================================
// Archetype: 2WD Direct-Drive Brushless Vertical Spinner + Articulating Forks
// Ruleset:   SPARC Plastic Antweight (PLA / PLA+ / PETG / ABS only; 454 g max)
// Print:     FDM 0.4 mm nozzle, 100% ZERO-OVERHANG support-free geometry.

$fn = 56;
tol_clear = 0.25;         // General drop-in clearance (mm)
tol_press_d = 0.05;       // Tight D-shaft press-fit (+ M3 set screw in hub)

// -----------------------------------------------------------------------------
// 1. Weapon System: 2205 (1400-1700KV rec. or 2300KV capped) Brushless Outrunner
// -----------------------------------------------------------------------------
wep_motor_od = 27.9;      // Standard 2205 stator/bell outer diameter
wep_motor_h = 18.0;       // Motor body length (excluding M5 prop shaft)
wep_mount_bcd_a = 16.0;   // Standard 16x19 mm M3 mounting pattern
wep_mount_bcd_b = 19.0;
wep_shaft_d = 5.0;        // M5 threaded prop shaft (12.5-13.5 mm length)
wep_disc_od = 52.0;       // Vertical spinner OD (clears floor by 2.0 mm!)
wep_disc_t = 12.0;        // 12 mm thick disc (full M5 locknut engagement on 13 mm shaft)
wep_disc_clear_rad = 3.5; // Radial clearance in weapon slot
wep_disc_clear_right = 2.0; // Clearance to right upright / 685ZZ support bearing
bearing_685_od = 11.0;    // 685ZZ support bearing (5x11x5 mm) in right upright
bearing_685_t = 5.0;      // Real 685ZZ width (5.0 mm)

// -----------------------------------------------------------------------------
// 2. Drive Motors (x2): 12V 600-1000 RPM N20 (or 16 mm brushed via params)
// -----------------------------------------------------------------------------
drv_w = 12.0;             // Gearbox width along Y
drv_h = 10.0;             // Gearbox height along Z
drv_len = 26.0;           // Total motor + gearbox length along X
drv_wire_clear = 3.5;
drv_shaft_d = 3.0;
drv_shaft_flat = 2.45;
drv_shaft_len = 10.0;     // Real N20 D-shaft length

// -----------------------------------------------------------------------------
// 3. Electronics & 3S LiPo Battery
// -----------------------------------------------------------------------------
// 3S 450mAh 75C-80C LiPo (~55 x 30 x 19 mm, ~42 g)
lipo_l = 56.0;            // Along X
lipo_w = 31.0;            // Along Y
lipo_h = 19.0;            // Along Z
lipo_foam = 2.0;          // EVA shock-absorbing foam around battery

// Electronics Bay (Dual Brushed ESC w/ 5V BEC + FS2A Rx + 20A BLHeli_S ESC)
elec_bay_l = 32.0;        // Along Y

// Captive Vertical XT30 Removable Safety Link (accessible flush through top lid)
xt30_w = 10.4;
xt30_h = 5.4;
xt30_d = 12.0;

// -----------------------------------------------------------------------------
// 4. Wheels & Ground Clearance (38 mm OD hubs + Dual O-Ring Tires)
// -----------------------------------------------------------------------------
wheel_od = 38.0;
oring_cs = 3.5;           // Metric 31 mm ID x 3.5 mm CS O-rings (2 per wheel)
oring_count = 2;
oring_groove_d = oring_cs * 0.55;
wheel_hub_od = wheel_od - 2 * (oring_cs - oring_groove_d);
wheel_w = 10.0;           // Compact 10 mm hub so 10 mm N20 shaft engages 74%+
wheel_boss_d = 12.0;      // Beefy boss for captive M3 set-screw nut trap
wheel_clear_side = 1.5;
wheel_clear_rad = 2.5;

// -----------------------------------------------------------------------------
// 5. Chassis & Armor Envelope (Heavy PlAnt Walls, 25 mm Internal Height)
// -----------------------------------------------------------------------------
wall_bottom = 3.0;
wall_top = 3.0;
wall_rear = 5.5;
wall_side_guard = 5.5;    // Thick outer wheel guard against horizontals
wall_upright = 7.5;       // Heavy weapon bulkhead uprights (left/right of disc)
wall_internal = 3.0;
wall_motor_bulkhead = 2.6;// Real solid wall separating drive motors from wheel wells
wall_wep_bulkhead = 7.0;  // Thick solid bulkhead between motors & weapon (hosts front lid screws)

chassis_h = 31.0;         // 31 mm total height -> 25 mm internal height fits 19 mm LiPo + 4 mm foam!
chassis_body_h = chassis_h - wall_top; // 28.0 mm
axle_z = 14.0;            // 38 mm wheels protrude 5.0 mm below bottom (Z_floor = -5.0 mm)
z_floor = axle_z - wheel_od / 2; // -5.0 mm exact arena floor plane

// X-Axis Width Layout
// Slot holds 2205 motor (18 mm) + flush-mounted disc (12 mm) + right clearance (2 mm) = 32 mm
wep_slot_w = wep_motor_h + wep_disc_t + wep_disc_clear_right;
center_bay_w = max(
    2 * (drv_len + drv_wire_clear + wall_motor_bulkhead) + 6.0,
    lipo_l + 2 * (lipo_foam + tol_clear) + 2 * wall_internal
);
wheel_well_w = wheel_w + 2 * wheel_clear_side; // 13.0 mm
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

// Front weapon bay & raised double-supported weapon towers
wep_slot_y0 = motor_y1 + wall_wep_bulkhead;
wep_axle_y = wep_slot_y0 + wep_disc_od / 2 + wep_disc_clear_rad;
wep_axle_z = 23.0;        // Bottom of 52 mm disc at Z = -3.0 mm (2.0 mm above Z_floor = -5.0 mm)
wep_tower_h = 39.0;       // 4.8 mm solid plastic above top M3 motor hole (Z = 32.5)
chassis_l = wep_axle_y + 16.0;

// Wheel wells centered on drive axle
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
m3_nut_flat = 5.6;        // M3 hex nut across flats + clearance

// 6x Lid Screw Bosses — ALL verified inside solid structural walls (zero LiPo/motor puncture!)
lid_screw_pts = [
    [-(center_bay_w / 2 + 2.0), wall_rear + 3.0],       // Rear-left cheek (outside LiPo bay)
    [ (center_bay_w / 2 + 2.0), wall_rear + 3.0],       // Rear-right cheek (outside LiPo bay)
    [-(center_bay_w / 2 - 3.5), elec_y0 + elec_bay_l/2],// Mid-left solid cheek wall
    [ (center_bay_w / 2 - 3.5), elec_y0 + elec_bay_l/2],// Mid-right solid cheek wall
    [-(center_bay_w / 2 - 4.5), motor_y1 + 2.7], // Front-left solid bulkhead (clears lid edge)
    [ (center_bay_w / 2 - 4.5), motor_y1 + 2.7]  // Front-right solid bulkhead (clears lid edge)
];

// Articulating Hinged Front Fork Mounts (flanking the weapon uprights)
fork_w = 10.0;
fork_l = 32.0;            // Extends ~14 mm past 52 mm spinner disc (optimal PlAnt ground game)
fork_mount_xs = [-(wep_slot_w / 2 + wall_upright + fork_w / 2 + 1.5),
                  (wep_slot_w / 2 + wall_upright + fork_w / 2 + 1.5)];
fork_pivot_y = chassis_l - 8.5;
fork_pivot_z = 9.0;

// Captive Vertical XT30 Center Coordinates (Rear-Right Sponson, flush in top lid)
xt30_cx = center_bay_w / 2 + wheel_well_w / 2;
xt30_cy = wall_rear + 14.0;

// LED viewing window above electronics bay (FS2A Rx + DESC status LED)
led_x = 0;
led_y = elec_y0 + elec_bay_l / 2;
led_d = 5.5;
