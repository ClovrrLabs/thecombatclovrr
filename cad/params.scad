// =============================================================================
// Budget 3D-Printed Combat Robot — Single Source of Truth Parameters
// =============================================================================
// Ruleset: SPARC baseline (no locomotion weight bonuses), PlAnt-compliant PLA/PLA+
// Update component dimensions with calipers once hardware arrives!

// -----------------------------------------------------------------------------
// 1. Class Preset Selection ("fairyweight" = 150g, "plant" = 454g / 1 lb)
// -----------------------------------------------------------------------------
bot_class = "fairyweight"; // [fairyweight, plant]

is_plant = (bot_class == "plant");

// -----------------------------------------------------------------------------
// 2. Printer & Material Tolerances (0.4 mm nozzle, PLA / PLA+)
// -----------------------------------------------------------------------------
tol_clearance = 0.20;      // General sliding/drop-in clearance (mm)
tol_press_dshaft = 0.15;   // Press-fit tolerance for 3 mm D-shaft hub (mm)
nozzle_d = 0.40;
layer_h = 0.20;
$fn = 48;                  // Curve resolution for clean watertight STL meshes

// -----------------------------------------------------------------------------
// 3. Locked Electronics & Hardware Dimensions (Measure with Calipers!)
// -----------------------------------------------------------------------------

// N20 Micro Metal Gearmotor (x2) — 6V 600-1000 RPM
n20_w = 12.0;              // Gearbox width (along robot Y)
n20_h = 10.0;              // Gearbox height (along robot Z)
n20_len = 25.5;            // Total body length incl. motor + gearbox (along X)
n20_wire_clear = 3.0;      // Extra clearance behind motor terminals
n20_shaft_d = 3.0;         // D-shaft outer diameter
n20_shaft_flat = 2.45;     // D-shaft flat-to-round thickness
n20_shaft_len = 10.0;      // Protruding shaft length

// Malenki Nano (AIO Dual Brushed ESC + AFHDS 2A Receiver)
esc_l = 19.0;              // Along X
esc_w = 16.0;              // Along Y
esc_h = 5.0;               // Along Z
esc_standoff_h = 2.0;      // Clearance underneath PCB for solder joints

// Battery: 2S 300mAh LiPo (Fairyweight) / 2S 450mAh LiPo (PlAnt optional)
lipo_l = is_plant ? 52.0 : 45.0;  // Along X
lipo_w = is_plant ? 22.0 : 18.0;  // Along Y
lipo_h = is_plant ? 14.0 : 12.0;  // Along Z
lipo_foam_pad = is_plant ? 2.5 : 1.5; // EVA foam cushion thickness around LiPo

// Power Switch / Removable Link (Exterior, tool-free operable)
// "slide" = micro slide switch (SS-12D00 / 3A mini slide)
// "jst_link" = removable JST-RCY safety link
switch_type = "slide";     // [slide, jst_link]
switch_body_w = (switch_type == "slide") ? 13.0 : 10.5;
switch_body_h = (switch_type == "slide") ? 6.5  : 7.5;
switch_body_d = (switch_type == "slide") ? 7.0  : 14.0;
switch_recess = 2.2;       // Recess depth so arena walls/impacts cannot toggle it

// Fasteners: M2 (Fairyweight) or M2.5 (PlAnt) self-tapping into PLA+
screw_d = is_plant ? 2.5 : 2.0;
screw_pilot_d = is_plant ? 2.20 : 1.75;    // Self-tapping pilot hole in PLA+
screw_clear_d = screw_d + 0.30;            // Clearance hole in lid / wedge
screw_head_d = is_plant ? 4.8 : 4.0;       // Countersunk head diameter
screw_head_h = is_plant ? 1.6 : 1.3;       // Countersunk head depth
nut_flat_w = is_plant ? 5.0 : 4.0;         // Optional hex nut trap width across flats
nut_h = is_plant ? 2.0 : 1.6;
use_nut_traps = true;                      // Captive nut traps for wedge bolts

// -----------------------------------------------------------------------------
// 4. Wheel & Tire Geometry (3D-Printed Hub + O-Ring Tires)
// -----------------------------------------------------------------------------
wheel_od = is_plant ? 32.0 : 26.0;         // Overall tire outer diameter
oring_cs = is_plant ? 3.5  : 3.0;          // O-ring cross-section diameter (e.g. 3.0 mm)
oring_count = 2;                           // Dual O-rings per wheel for traction
oring_groove_depth = oring_cs * 0.55;      // Groove depth seats O-ring securely
wheel_hub_od = wheel_od - 2 * (oring_cs - oring_groove_depth);
wheel_w = oring_count * (oring_cs + 1.0) + 2.0; // Total hub width (10 mm fairy, 11 mm plant)
wheel_boss_d = 9.5;                        // Central hub reinforcement around D-shaft
wheel_clear_side = 1.5;                    // Lateral clearance in wheel well
wheel_clear_rad = 2.0;                     // Radial clearance in wheel well

// -----------------------------------------------------------------------------
// 5. Structural Wall Thicknesses & Chassis Dimensions
// -----------------------------------------------------------------------------
wall_bottom = is_plant ? 4.0 : 2.2;
wall_top = is_plant ? 4.0 : 2.2;           // Top plate thickness
wall_front = is_plant ? 9.0 : 4.8;         // Front impact bulkhead
wall_rear = is_plant ? 7.5 : 3.6;          // Rear armor wall
wall_side_guard = is_plant ? 7.0 : 3.6;    // Outer recessed wheel guard thickness
wall_internal = is_plant ? 3.2 : 2.0;      // Internal bulkhead & LiPo walls

// Chassis height chosen so wheels protrude equally top & bottom -> 100% invertible!
ground_clearance = is_plant ? 2.5 : 2.0;
chassis_h = wheel_od - 2 * ground_clearance; // 22 mm (fairy) / 27 mm (plant)
chassis_body_h = chassis_h - wall_top;       // Main tub height before top lid
axle_z = chassis_h / 2;                      // Centered Z for invertibility

// Internal bay sizes
center_bay_w = max(
    2 * (n20_len + n20_wire_clear) + 4.0,
    lipo_l + 2 * (lipo_foam_pad + tol_clearance) + 2 * wall_internal
);
wheel_well_w = wheel_w + 2 * wheel_clear_side;
chassis_w = center_bay_w + 2 * (wheel_well_w + wall_side_guard);

// Y-axis layout (Rear = 0, Front = chassis_l)
lipo_bay_l = lipo_w + 2 * (lipo_foam_pad + tol_clearance);
lipo_y0 = wall_rear;
lipo_y1 = lipo_y0 + lipo_bay_l;

motor_pocket_l = n20_w + 2 * tol_clearance;
motor_y0 = lipo_y1 + wall_internal;
motor_y1 = motor_y0 + motor_pocket_l;
axle_y = (motor_y0 + motor_y1) / 2;

esc_bay_l = esc_w + 2 * tol_clearance + 3.0; // Extra room for servo/motor leads
esc_y0 = motor_y1 + wall_internal;
esc_y1 = esc_y0 + esc_bay_l;

chassis_l = esc_y1 + wall_front;

// Wheel well Y bounds
wheel_well_l = wheel_od + 2 * wheel_clear_rad;
wheel_well_y0 = axle_y - wheel_well_l / 2;
wheel_well_y1 = axle_y + wheel_well_l / 2;

// -----------------------------------------------------------------------------
// 6. Sacrificial Modular Front Wedge Parameters
// -----------------------------------------------------------------------------
wedge_angle = 32;                          // Low wedge angle (degrees) for under-scoop
wedge_w = chassis_w;                       // Full-width protection across wheel guards
wedge_h = chassis_h + ground_clearance - 0.5; // Reaches within 0.5 mm of arena floor
wedge_l = wedge_h / tan(wedge_angle);      // Horizontal projection length
wedge_face_t = is_plant ? 4.8 : 2.6;       // Sloped armor face thickness
wedge_back_t = is_plant ? 4.8 : 2.8;       // Rear mounting flange thickness
wedge_mount_xs = [-chassis_w * 0.34, 0, chassis_w * 0.34]; // 3-bolt fast pit swap
wedge_mount_z = chassis_body_h * 0.52;

// -----------------------------------------------------------------------------
// 7. Top Plate Fastener Boss Positions (6 perimeter screws)
// -----------------------------------------------------------------------------
boss_d = is_plant ? 7.5 : 6.0;
lid_screw_pts = [
    [-center_bay_w / 2 + 3.5, wall_rear + 3.5],
    [ center_bay_w / 2 - 3.5, wall_rear + 3.5],
    [-center_bay_w / 2 + 3.5, motor_y1 + wall_internal / 2],
    [ center_bay_w / 2 - 3.5, motor_y1 + wall_internal / 2],
    [-center_bay_w / 2 + 3.5, chassis_l - wall_front - 3.0],
    [ center_bay_w / 2 - 3.5, chassis_l - wall_front - 3.0]
];

// LED viewing window above Malenki Nano
led_hole_x = 0;
led_hole_y = (esc_y0 + esc_y1) / 2;
led_hole_d = 4.5;
