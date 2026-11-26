// 3.5TFT-03-SPI-16P-8P-ST7796_LCM, dimensions in mm.
// Front view: origin at the PCB's lower-left corner on its rear surface.
// +Y points toward the SPI pin row, +Z toward the viewer.
module tft35_st7796(show_rear_keepout = false, pcb_corner_radius = 1) {
    pcb = [59.15, 94.84, 1.20];
    panel = [55.26, 85.00, 2.40];
    panel_xy = [pcb.x - 1.98 - panel.x, pcb.y - 4.90 - panel.y];
    panel_top = 6.30 - 2.00;
    active_area = [48.96, 73.44];
    active_xy = [(pcb.x - active_area.x) / 2, pcb.y - 7.65 - active_area.y];
    left_hole_x = (pcb.x - 48.00) / 2;
    right_hole_x = left_hole_x + 48.00;
    mounting_holes = [
        [left_hole_x, 2.55],
        [right_hole_x, 2.67],
        [left_hole_x, 2.55 + 90.01],
        [right_hole_x, 2.67 + 90.01]
    ];
    spi_start_x = pcb.x - 19.44 - 8 * 2.54;
    // Slot coordinates are dimensioned on the rear view and mirrored in X.
    edge_slot_x = 1.14 + 0.92 / 2;
    edge_slot_bottom = 17.69 + 4.50 / 2;
    edge_slot_top = 17.69 + 60.50 - 4.50 / 2;
    cut_extra = 0.01;
    $fn = 48;

    color("SeaGreen")
        difference() {
            // The drawing shows rounded corners without a radius dimension.
            linear_extrude(pcb.z)
                offset(r = pcb_corner_radius)
                    translate([pcb_corner_radius, pcb_corner_radius])
                        square([pcb.x, pcb.y] - 2 * [pcb_corner_radius, pcb_corner_radius]);

            for (hole = mounting_holes)
                translate([hole.x, hole.y, -cut_extra])
                    cylinder(d = 3.00, h = pcb.z + 2 * cut_extra);

            for (pin = [0 : 8])
                translate([spi_start_x + pin * 2.54, pcb.y - 1.75, -cut_extra])
                    cylinder(d = 0.89, h = pcb.z + 2 * cut_extra);

            for (x = [edge_slot_x, pcb.x - edge_slot_x],
                 y = [edge_slot_bottom, edge_slot_top])
                translate([x, y, -cut_extra])
                    hull()
                        for (dy = [-1, 1] * (4.50 - 0.92) / 2)
                            translate([0, dy, 0])
                                cylinder(d = 0.92, h = pcb.z + 2 * cut_extra);

            translate([pcb.x - 17.65 - 12, 30.80 + 2.20 / 2, -cut_extra])
                hull()
                    for (dx = [-1, 1] * (24.00 - 2.20) / 2)
                        translate([dx, 0, 0])
                            cylinder(d = 2.20, h = pcb.z + 2 * cut_extra);
        }

    // Represent the space between the PCB and the panel as occupied.
    color("DimGray")
        translate([panel_xy.x, panel_xy.y, pcb.z])
            cube([panel.x, panel.y, panel_top - panel.z - pcb.z]);

    color("Black")
        translate([panel_xy.x, panel_xy.y, panel_top - panel.z])
            cube(panel);

    // Preview overlay marking the active area on the panel surface.
    %color("SlateGray")
        translate([active_xy.x, active_xy.y, panel_top])
            linear_extrude(cut_extra)
                square(active_area);

    // Preview envelope for the rear SMD height. Add clearance for actual wiring.
    if (show_rear_keepout)
        %color("Orange", 0.25)
            translate([0, 0, -2.00])
                cube([pcb.x, pcb.y, 2.00]);
}

tft35_st7796(show_rear_keepout = true);
