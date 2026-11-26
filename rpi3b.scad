use <library/misc_boards.scad>;
use <library/misc_parts.scad>;
use <tft35_st7796.scad>;

/* [Assembly] */
// Vertical gap in mm from the Pi PCB top to the TFT PCB underside.
screen_gap = 30; // [24:0.5:60]
// Select one shell half for STL export.
case_view = "assembly"; // [assembly:Assembly, bottom:Bottom, lid:Lid]
// Keep components installed in each shell half, or separate all four layers.
explode_layout = "shell_halves"; // [shell_halves:Assembled halves, all_layers:All four layers]
// Extra vertical separation in mm. Zero shows the assembly.
explode = 30; // [0:1:60]
// Hide the lid and TFT in the assembly preview.
hide_upper = false;
// Hide the base and Raspberry Pi in the assembly preview.
hide_lower = false;
// Integral pin diameter for the TFT PCB's nominal 3 mm mounting holes.
screen_pin_diameter = 2.95; // [2.8:0.05:3.2]
// Pin length measured from the TFT PCB seating face.
screen_pin_length = 5.5; // [2:0.25:6]
// Height of the lid face above the TFT face.
screen_recess = 0.2; // [0:0.1:0.8]

/* [Speaker] */
// Space in mm from the inside of the floor to the underside of the Pi PCB.
speaker_space = 9; // [3:0.5:20]

/* [Hidden] */
pi_pcb = [56, 85, 1.60];
pi_z = 3;
tft_pcb = [59.15, 94.84];
tft_panel = [55.26, 85.00];
tft_panel_xy = [tft_pcb.x - 1.98 - tft_panel.x, tft_pcb.y - 4.90 - tft_panel.y];
tft_window_clearance = 0.30;
tft_position = [
    (pi_pcb.x - tft_pcb.x) / 2,
    (pi_pcb.y - tft_pcb.y) / 2,
    pi_z + pi_pcb.z + screen_gap
];

wall = 2.4;
floor_thickness = 2.4;
floor_z = pi_z - speaker_space;
speaker_xy = [pi_pcb.x / 2, 34];
grille_diameter = 35;
grille_hole = 2.6;
grille_pitch = 4;
lid_thickness = 2;
board_clearance = 0.6;
lip_clearance = 0.3;
lip_height = 2;
eps = 0.01;
$fn = 48;

// Side space keeps the locating rails and latches outside the TFT insertion path.
side_space = 3;
inside_xy = [tft_position.x - board_clearance - side_space, tft_position.y - board_clearance];
inside_size = tft_pcb + 2 * [board_clearance + side_space, board_clearance];
case_xy = inside_xy - [wall, wall];
case_size = inside_size + [2, 2] * wall;
case_right = case_xy.x + case_size.x;
case_back = case_xy.y + case_size.y;
pi_top = pi_z + pi_pcb.z;
seam_z = pi_top + 19;
screen_front = tft_position.z + 4.30;
lid_top = screen_front + screen_recess;
lid_inside = lid_top - lid_thickness;
screen_pcb_top = tft_position.z + 1.20;
screen_holes = [
    [5.575, 2.55], [53.575, 2.67],
    [5.575, 92.56], [53.575, 92.68]
];
bottom_face = floor_z - floor_thickness;
snap_width = 7;
snap_side_clearance = 0.45;
snap_shoulder = -5.5;
snap_end = -8;
snap_capture = 1.05;

// Local X points into the case and local Z starts at the seam.
module snap_positions() {
    for (y = [24, 66]) {
        translate([inside_xy.x, y, seam_z]) children();
        translate([inside_xy.x + inside_size.x, y, seam_z])
            mirror([1, 0, 0]) children();
    }
}

module lid_snap() {
    translate([0.45, -snap_width / 2, snap_end])
        cube([1.2, snap_width, lip_height - snap_end + 1]);
    translate([-0.8, -snap_width / 2, lip_height + eps])
        cube([2.45, snap_width, 1.5]);
    // Ramp pushes the spring inward as the lid is lowered.
    hull() {
        translate([0.45, -snap_width / 2, snap_end])
            cube([0.4, snap_width, eps]);
        translate([-snap_capture, -snap_width / 2, snap_shoulder - 0.5])
            cube([1.65, snap_width, 0.5]);
    }
}

module bottom_shell() {
    difference() {
        union() {
            difference() {
                translate([case_xy.x, case_xy.y, floor_z - floor_thickness])
                    cube([case_size.x, case_size.y, seam_z - floor_z + floor_thickness]);
                translate([inside_xy.x, inside_xy.y, floor_z])
                    cube([inside_size.x, inside_size.y, seam_z - floor_z + eps]);
            }
            for (x = [3.5, 52.5], y = [3.5, 61.5])
                translate([x, y, floor_z - eps])
                    cylinder(d = 6, h = pi_z - floor_z + eps);
        }

        // Latch seats double as outside tool access for releasing each hook.
        snap_positions()
            translate([-wall - eps, -snap_width / 2 - snap_side_clearance, snap_end - 0.35])
                cube([wall + 2 * eps, snap_width + 2 * snap_side_clearance,
                      snap_shoulder - snap_end + 0.7]);

        // Pilot holes for M2.5 screws, with a closed bottom.
        for (x = [3.5, 52.5], y = [3.5, 61.5])
            translate([x, y, -1.2])
                cylinder(d = 2.1, h = pi_z + 1.2 + eps);

        // Keep each small hole entirely within the circular grille boundary.
        grille_steps = floor(grille_diameter / (2 * grille_pitch));
        for (row = [-grille_steps : grille_steps], col = [-grille_steps : grille_steps]) {
            hole_xy = [grille_pitch * (col + (abs(row) % 2) / 2),
                       grille_pitch * sqrt(3) / 2 * row];
            if (norm(hole_xy) + grille_hole / 2 <= grille_diameter / 2)
                translate([speaker_xy.x + hole_xy.x, speaker_xy.y + hole_xy.y,
                           floor_z - floor_thickness - eps])
                    cylinder(d = grille_hole, h = floor_thickness + 2 * eps, $fn = 24);
        }

        // +Y wall: two USB stacks and Ethernet.
        for (port = [[1.2, 16.9, -1.1, 17.2],
                     [19.2, 16.9, -1.1, 17.2],
                     [37.0, 17.5, -0.8, 15.1]])
            translate([port.x, case_back - wall - eps, pi_top + port.z])
                cube([port.y, wall + 2 * eps, port[3]]);

        // +X wall: micro USB power, HDMI and 3.5 mm audio/video.
        for (port = [[4, 13.1, -3, 8.4],
                     [21, 23.1, -1.8, 10.4],
                     [47, 13, -3, 11.6]])
            translate([case_right - wall - eps, port.x, pi_top + port.z])
                cube([wall + 2 * eps, port.y, port[3]]);

        // -Y wall: microSD access.
        translate([19.5, case_xy.y - eps, pi_z - 2])
            cube([17, wall + 2 * eps, 3.2]);
    }
}

module lid_with_rails() {
    rim_top = seam_z + lip_height;
    assert(tft_position.z - 2 > rim_top, "Increase screen_gap to clear the locating rim.");
    difference() {
        union() {
            difference() {
                translate([case_xy.x, case_xy.y, seam_z])
                    cube([case_size.x, case_size.y, lid_top - seam_z]);
                translate([inside_xy.x, inside_xy.y, rim_top])
                    cube([inside_size.x, inside_size.y, lid_inside - rim_top]);
            }
            // The two locating rails stay to either side of the TFT opening.
            translate([inside_xy.x + lip_clearance, inside_xy.y + lip_clearance, seam_z - lip_height])
                cube([inside_size.x - 2 * lip_clearance, inside_size.y - 2 * lip_clearance,
                      lip_height + eps]);
            for (hole = screen_holes)
                translate(tft_position + [hole.x, hole.y, 1.20]) {
                    cylinder(d = 5.2, h = lid_inside - screen_pcb_top + eps);
                    translate([0, 0, 0.6 - screen_pin_length])
                        cylinder(d = screen_pin_diameter, h = screen_pin_length - 0.6 + eps);
                    translate([0, 0, -screen_pin_length])
                        cylinder(d1 = 2.6, d2 = screen_pin_diameter, h = 0.6 + eps);
                }
        }

        translate([inside_xy.x + wall, inside_xy.y - eps, seam_z - lip_height - eps])
            cube([inside_size.x - 2 * wall, inside_size.y + 2 * eps, 2 * lip_height + 2 * eps]);

        // Expose the entire panel, including the black bezel.
        translate(tft_position + [tft_panel_xy.x - tft_window_clearance,
                                  tft_panel_xy.y - tft_window_clearance, 1.20])
            cube([tft_panel.x + 2 * tft_window_clearance,
                  tft_panel.y + 2 * tft_window_clearance, lid_top - screen_pcb_top + eps]);

        // Interrupt the locating rail locally so the spring can deflect.
        snap_positions()
            translate([0, -snap_width / 2 - snap_side_clearance, -lip_height - eps])
                cube([wall + eps, snap_width + 2 * snap_side_clearance, 2 * lip_height + eps]);
    }
}

module lid_shell() {
    lid_with_rails();
    snap_positions() lid_snap();
}

if (case_view == "bottom") {
    translate([0, 0, -bottom_face])
        bottom_shell();
} else if (case_view == "lid") {
    translate([0, 0, lid_top])
        rotate([180, 0, 0])
            lid_shell();
} else {
    four_layers = explode_layout == "all_layers";
    pi_lift = four_layers ? explode : 0;
    screen_lift = four_layers ? 2 * explode : explode;
    lid_lift = four_layers ? 3 * explode : explode;

    if (!hide_lower) {
        color("DarkSlateGray") bottom_shell();
        %translate([0, 0, pi_z + pi_lift]) {
            board_raspberrypi_3_model_b(show_power_plug = false);
            translate([58.2 + pi_lift / 2, 10.55, pi_pcb.z + 1.2])
                rotate([0, 0, 270]) usb_male_micro_b_connector();
        }
    }
    if (!hide_upper) {
        %translate(tft_position + [0, 0, screen_lift])
            tft35_st7796();
        translate([0, 0, lid_lift])
            color("LightSteelBlue") lid_shell();
    }
}
