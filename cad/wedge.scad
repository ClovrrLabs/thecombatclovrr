// =============================================================================
// Sacrificial Modular Front Wedge / Plow
// =============================================================================
// Print orientation: Laid FLAT on its sloped armor face (Z = 0) so layer lines
// run parallel to the impact face with ZERO supports and maximum shear strength!
// Swap damaged wedges in < 60 seconds via 3x front bulkhead bolts.

include <params.scad>

eps = 0.05;

module wedge_upright() {
    // Rear mounting face at Y = 0, leading tip at Y = wedge_l
    // Bottom tip at Z = 0, top edge at Z = wedge_h
    hole_z = wedge_mount_z + (ground_clearance - 0.5);
    tip_h = 1.2;
    slope = (wedge_h - tip_h) / wedge_l;

    // Safe inner triangle for segmented weight-relief cavities
    // (Leaves solid sloped armor face, end walls, and solid ribs around bolts)
    inset_y0 = wedge_back_t;
    inset_z0 = is_plant ? 3.2 : 1.8;
    max_z_at_y0 = wedge_h - slope * inset_y0 - wedge_face_t / cos(wedge_angle);
    max_y_at_z0 = (wedge_h - inset_z0 - wedge_face_t / cos(wedge_angle)) / slope;

    rib_half_w = is_plant ? 4.5 : 3.6;
    end_wall_t = is_plant ? 4.5 : 3.0;

    // Define 4 clean X-segments between outer end walls and the 3 mounting bolt ribs
    x_left_end   = -wedge_w / 2 + end_wall_t;
    x_right_end  =  wedge_w / 2 - end_wall_t;
    mx_l = wedge_mount_xs[0];
    mx_c = wedge_mount_xs[1];
    mx_r = wedge_mount_xs[2];

    pocket_spans = [
        [x_left_end,        mx_l - rib_half_w],
        [mx_l + rib_half_w, mx_c - rib_half_w],
        [mx_c + rib_half_w, mx_r - rib_half_w],
        [mx_r + rib_half_w, x_right_end]
    ];

    difference() {
        // 1. Solid outer wedge prism
        translate([-wedge_w / 2, 0, 0])
            rotate([90, 0, 90])
                linear_extrude(height = wedge_w)
                    polygon(points = [
                        [0, 0],
                        [wedge_l, 0],
                        [wedge_l, tip_h],
                        [0, wedge_h]
                    ]);

        // 2. Segmented weight-relief pockets (open on rear face so zero internal bridges/supports)
        if (max_z_at_y0 > inset_z0 + 2.5 && max_y_at_z0 > inset_y0 + 2.5) {
            for (span = pocket_spans) {
                pw = span[1] - span[0];
                if (pw > 2.0) {
                    translate([span[0], 0, 0])
                        rotate([90, 0, 90])
                            linear_extrude(height = pw)
                                polygon(points = [
                                    [-eps, inset_z0],
                                    [max_y_at_z0, inset_z0],
                                    [-eps, max_z_at_y0]
                                ]);
                }
            }
        }

        // 3. 3x Countersunk mounting bolt holes through the solid ribs into chassis nut traps
        for (mx = wedge_mount_xs) {
            // Clearance bore through mounting flange
            translate([mx, -eps, hole_z])
                rotate([-90, 0, 0])
                    cylinder(h = wedge_l + 2 * eps, d = screw_clear_d);

            // Tool access & countersink pocket from front sloped face
            translate([mx, wedge_back_t, hole_z])
                rotate([-90, 0, 0])
                    cylinder(h = wedge_l, d = screw_head_d + 1.2);
        }
    }
}

// Print-ready orientation: flat on bottom face (Z = 0), prints flat with zero supports
// and continuous horizontal layer lines running full-width across the impact face!
wedge_upright();
