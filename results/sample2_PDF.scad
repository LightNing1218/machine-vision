// Global Parameters
// Definition of all physical parameters extracted from the literature (Lab-scale EMMR)
$fn = 60;                        // Resolution of curved surfaces
monolith_od = 2.6;               // Micromonolithic cell diameter: ~2.6 mm
channel_dia = 0.85;              // Channel diameter: 0.85 mm
channel_offset = 0.6;            // Radial offset for the 6 channels to fit within the core
monolith_length = 30.0;          // Total length of the cell (assumed 30 mm to accommodate 20 mm active area)
active_length = 20.0;            // Active YSZ8-LSM length (2 cm = 20 mm)
layer_visual_th = 0.05;          // Visual thickness for micro-layers (real is 15 um, scaled for CAD visibility)
catalyst_radial_depth = 3.0;     // Radial depth of catalyst bed: 3.0 mm
shell_id = monolith_od + 2 * catalyst_radial_depth; // 2.6 + 6.0 = 8.6 mm
shell_od = shell_id + 2.0;       // Quartz/Ceramic outer tube outer diameter
quartz_wool_length = 2.0;        // Length of quartz wool supports
text_size = 0.6;                 // 3D text annotation size


// Compliance: SOP-Section-2.2
module micromonolith_core() {
    // Part1: Ni-YSZ8 support acting as CO2 conversion domain
    color("DimGray")
    difference() {
        cylinder(h=monolith_length, d=monolith_od - 4*layer_visual_th, center=true);
        // 6 internal channels (explicitly written to avoid nested loops for static analysis)
        translate([channel_offset, 0, 0]) cylinder(h=monolith_length+1, d=channel_dia, center=true);
        translate([channel_offset*0.5, channel_offset*0.866, 0]) cylinder(h=monolith_length+1, d=channel_dia, center=true);
        translate([-channel_offset*0.5, channel_offset*0.866, 0]) cylinder(h=monolith_length+1, d=channel_dia, center=true);
        translate([-channel_offset, 0, 0]) cylinder(h=monolith_length+1, d=channel_dia, center=true);
        translate([-channel_offset*0.5, -channel_offset*0.866, 0]) cylinder(h=monolith_length+1, d=channel_dia, center=true);
        translate([channel_offset*0.5, -channel_offset*0.866, 0]) cylinder(h=monolith_length+1, d=channel_dia, center=true);
    }
}

// Compliance: SOP-Section-2.2
module ysz8_membrane() {
    // Part2: Dense YSZ8 electrolyte membrane
    color("LightGray")
    difference() {
        cylinder(h=monolith_length, d=monolith_od - 2*layer_visual_th, center=true);
        cylinder(h=monolith_length+1, d=monolith_od - 4*layer_visual_th, center=true);
    }
}

// Compliance: SOP-Section-2.2
module ysz8_lsm_positrode() {
    // Part3: YSZ8-LSM active positrode layer (only covers the central 20 mm)
    color("DarkSlateGray")
    difference() {
        cylinder(h=active_length, d=monolith_od, center=true);
        cylinder(h=active_length+1, d=monolith_od - 2*layer_visual_th, center=true);
    }
}

// Compliance: SOP-Section-2.3
module sic_packing() {
    // Part4 (Variant A): Pure SiC packing for blank evaluation (Configuration D1)
    color("SaddleBrown", 0.8)
    difference() {
        cylinder(h=active_length, d=shell_id, center=true);
        cylinder(h=active_length+1, d=monolith_od, center=true);
    }
}

// Compliance: SOP-Section-2.3
module mns_catalyst_packing() {
    // Part4 (Variant B): SiC-diluted MNS catalyst packing (Configuration D3)
    color("DarkOrange", 0.8)
    difference() {
        cylinder(h=active_length, d=shell_id, center=true);
        cylinder(h=active_length+1, d=monolith_od, center=true);
    }
}

// Compliance: SOP-Section-2.3
module quartz_wool(z_pos) {
    // Part5: Quartz wool to hold the packed bed in place
    color("LemonChiffon", 0.9)
    translate([0, 0, z_pos])
    difference() {
        cylinder(h=quartz_wool_length, d=shell_id, center=true);
        cylinder(h=quartz_wool_length+1, d=monolith_od, center=true);
    }
}

// Compliance: SOP-Section-3.1
module outer_shell() {
    // Part6: Outer Quartz/Ceramic Shell Tube
    color([0.5, 0.7, 0.9, 0.3]) // Transparent to show internal structure without cutaways
    difference() {
        cylinder(h=monolith_length, d=shell_od, center=true);
        cylinder(h=monolith_length+1, d=shell_id, center=true);
    }
}

// Compliance: SOP-Section-3.1
// Utility module for standardized drawing lines and annotations
module draw_annotation(txt, start_pt, end_pt) {
    color("Black") {
        translate(start_pt) text(txt, size=text_size, halign="left", valign="center");
        hull() {
            translate(start_pt - [0.2, 0, 0]) sphere(r=0.05, $fn=10);
            translate(end_pt) sphere(r=0.05, $fn=10);
        }
    }
}

// Compliance: SOP-Section-3.1
module annotations_d1() {
    // Annotations specific to Assembly 1 (No Catalyst)
    // Physical dimensions
    draw_annotation("2.6 mm", [3, 4, 15], [monolith_od/2, 0, 15]);
    draw_annotation("0.85 mm", [3, 2.5, 15], [channel_offset + channel_dia/2, 0, 15]);
    draw_annotation("15 um", [3, 1, 15], [monolith_od/2 - layer_visual_th, 0, 15]);
    draw_annotation("3 mm", [shell_od/2 + 2, 0, 15], [monolith_od/2 + catalyst_radial_depth/2, 0, 15]);
    draw_annotation("20 mm", [shell_od/2 + 2, 0, active_length/2], [shell_od/2, 0, active_length/2]);

    // Assembly Part Markers
    draw_annotation("Part1: Ni-YSZ8 Core", [-12, -1, 15], [-monolith_od/2, 0, 15]);
    draw_annotation("Part2: YSZ8 Membrane", [-12, -3, 15], [-monolith_od/2, 0, 15]);
    draw_annotation("Part3: YSZ8-LSM Positrode", [-14, 0, 8], [-monolith_od/2, 0, 8]);
    draw_annotation("Part4: Pure SiC Packing (No Cat)", [-14, 0, 3], [-shell_id/2 + 1, 0, 3]);
    draw_annotation("Part5: Quartz Wool", [-12, 0, active_length/2 + 1], [-shell_id/2 + 1, 0, active_length/2 + 1]);
    draw_annotation("Part6: Outer Shell", [-12, 0, -8], [-shell_od/2, 0, -8]);
}

// Compliance: SOP-Section-3.1
module annotations_d3() {
    // Annotations specific to Assembly 2 (With MNS Catalyst)
    draw_annotation("Part4: SiC-diluted MNS Catalyst", [-15, 0, 3], [-shell_id/2 + 1, 0, 3]);
}

// Compliance: SOP-Section-Assembly
module EMMR_Without_Catalyst() {
    union() {
        micromonolith_core();
        ysz8_membrane();
        ysz8_lsm_positrode();
        sic_packing();
        quartz_wool(active_length/2 + quartz_wool_length/2);
        quartz_wool(-(active_length/2 + quartz_wool_length/2));
        outer_shell();
        annotations_d1();
    }
}

// Compliance: SOP-Section-Assembly
module EMMR_With_Catalyst() {
    union() {
        micromonolith_core();
        ysz8_membrane();
        ysz8_lsm_positrode();
        mns_catalyst_packing();
        quartz_wool(active_length/2 + quartz_wool_length/2);
        quartz_wool(-(active_length/2 + quartz_wool_length/2));
        outer_shell();
        annotations_d3();
    }
}

// ---------------------------------------------------------
// Main Decoupled Assembly
// ---------------------------------------------------------
union() {
    // Generates Configuration D1 (Fig 2) on the left
    translate([-15, 0, 0]) {
        color("Black") translate([0, -10, -20]) text("Config D1: EMMR Without Packed Catalyst", size=1.0, halign="center");
        EMMR_Without_Catalyst();
    }

    // Generates Configuration D3 (Fig 2) on the right
    translate([20, 0, 0]) {
        color("Black") translate([0, -10, -20]) text("Config D3: Practical EMMR With OCM Catalyst", size=1.0, halign="center");
        EMMR_With_Catalyst();
    }
}