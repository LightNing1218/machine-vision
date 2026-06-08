// ==========================================
// Global Parameters (Lab-scale Reactor)
// ==========================================
$fn = 60; // Resolution for curves

// Frame & Core Dimensions
frame_size = 70;         // Square frame outer dimension (assumed to enclose 51.5mm hole)
inner_dia = 51.5;        // Main circular electrolyte volume diameter
screw_hole_dia = 4;      // Corner screw holes diameter
screw_offset = 28;       // Distance of screw holes from center

// Z-Axis Thickness Distribution (Calculated to strictly match 58.2mm total and 24mm core)
th_p1 = 16.1;            // Part 1 Thickness
th_p2 = 1.0;             // Part 2 Thickness
th_p3 = 11.0;            // Part 3 Thickness
th_p4 = 0.9;             // Part 4 Thickness
th_mem = 0.2;            // Membrane Thickness
th_p5 = 0.9;             // Part 5 Thickness
th_p6 = 11.0;            // Part 6 Thickness
th_p7 = 1.0;             // Part 7 Thickness
th_p8 = 16.1;            // Part 8 Thickness

// Tube & Port Dimensions
top_tube_dia = 10.5;     // Top liquid in/out tubes diameter
top_tube_dist_x = 50.75; // Distance between the two tubes in X axis
elec_tube_dia = 11;      // Electrode connection tubes diameter

// ==========================================
// Base Utilities & Helpers
// ==========================================

// Compliance: SOP-Section-1.1
// Utility module: Standard Square Frame with Corner Holes
module base_frame(thickness, is_hollow) {
    difference() {
        // Main body
        translate([-frame_size/2, -frame_size/2, 0]) 
            cube([frame_size, frame_size, thickness]);
        
        // Central electrolyte void
        if (is_hollow) {
            translate([0, 0, -1]) 
                cylinder(d=inner_dia, h=thickness + 2);
        }
        
        // 4 Corner screw holes
        for (x = [-1, 1]) {
            for (y = [-1, 1]) {
                translate([x * screw_offset, y * screw_offset, -1]) 
                    cylinder(d=screw_hole_dia, h=thickness + 2);
            }
        }
    }
}

// ==========================================
// Reactor Component Modules
// ==========================================

// Compliance: SOP-Section-2.1
// Part 1 & 8: End Plates with electrode connections
module end_plate(thickness) {
    union() {
        base_frame(thickness, is_hollow=false);
        // Inner protruding boss 
        translate([0, 0, thickness]) 
            cylinder(d=inner_dia, h=4);
        // Electrode connection holes
        for (x = [-10, 10]) {
            translate([x, 0, thickness]) 
                difference() {
                    cylinder(d=elec_tube_dia, h=10);
                    translate([0, 0, -1]) cylinder(d=elec_tube_dia-4, h=12);
                }
        }
    }
}

// Compliance: SOP-Section-2.2
// Part 2, 4, 5, 7: Spacers / Gaskets
module gasket(thickness) {
    base_frame(thickness, is_hollow=true);
}

// Compliance: SOP-Section-2.3
// Part 3 & 6: Main Flow Chambers with Top Tubes
module flow_chamber(thickness, tube_z_pos) {
    union() {
        base_frame(thickness, is_hollow=true);
        // Top Tubes for Liquid In/Out
        for (x = [-top_tube_dist_x/2, top_tube_dist_x/2]) {
            translate([x, frame_size/2 - 2, tube_z_pos]) 
                rotate([-90, 0, 0]) 
                    difference() {
                        cylinder(d=top_tube_dia, h=15);
                        translate([0,0,-1]) cylinder(d=top_tube_dia-3, h=17);
                    }
        }
    }
}

// Compliance: SOP-Section-2.4
// Membrane Component
module proton_exchange_membrane(thickness) {
    color("blue", 0.3)
    base_frame(thickness, is_hollow=false);
}

// ==========================================
// Annotation & Dimensioning Modules
// ==========================================

// Compliance: SOP-Section-3.1
// 3D Text Labeling for Assembly Parts
module part_label(name, z_pos, text_offset_x = 45) {
    color("black") {
        // Pointer Line
        translate([frame_size/2, 0, z_pos]) 
            rotate([0, 90, 0]) 
                cylinder(d=0.8, h=text_offset_x - frame_size/2 - 2);
        // Text
        translate([text_offset_x, -2, z_pos - 1.5]) 
            rotate([90, 0, 0]) 
                linear_extrude(1) 
                    text(name, size=3.5, valign="center");
    }
}

// Compliance: SOP-Section-3.2
// 3D Dimensioning Lines and Values
module dimension_mark(val_str, pt1, pt2, offset_vec, text_rot=[90,0,0]) {
    color("red") {
        // Main dimension line
        translate(pt1 + offset_vec) 
            // Calculate distance and rotate cylinder
            hull() {
                sphere(d=0.8);
                translate(pt2 - pt1) sphere(d=0.8);
            }
        // Guide lines
        hull() { translate(pt1) sphere(d=0.5); translate(pt1 + offset_vec) sphere(d=0.5); }
        hull() { translate(pt2) sphere(d=0.5); translate(pt2 + offset_vec) sphere(d=0.5); }
        
        // Text Value
        mid_pt = (pt1 + pt2) / 2 + offset_vec;
        translate(mid_pt + [0, -2, 2]) 
            rotate(text_rot) 
                linear_extrude(1) 
                    text(val_str, size=4, align="center");
    }
}

// ==========================================
// Decoupled Assembly
// ==========================================

// Compliance: SOP-Section-4.1
// Final Assembly and layout compilation
module reactor_assembly() {
    
    // Calculate precise Z-positions to match exact dimension constraints
    z_mem = -th_mem/2;
    z_p4  = z_mem - th_p4;
    z_p3  = z_p4 - th_p3;
    z_p2  = z_p3 - th_p2;
    z_p1  = z_p2 - th_p1;
    
    z_p5  = z_mem + th_mem;
    z_p6  = z_p5 + th_p5;
    z_p7  = z_p6 + th_p6;
    z_p8  = z_p7 + th_p7;

    // Build Physical Model
    union() {
        color("darkgray")  translate([0, 0, z_p1]) rotate([180,0,0]) translate([0,0,-th_p1]) end_plate(th_p1); // Part 1
        color("gold")      translate([0, 0, z_p2]) gasket(th_p2);       // Part 2
        color("lightgray") translate([0, 0, z_p3]) flow_chamber(th_p3, 0.9); // Part 3 (Tube offset for 22.2 gap)
        color("gold")      translate([0, 0, z_p4]) gasket(th_p4);       // Part 4
                           translate([0, 0, z_mem]) proton_exchange_membrane(th_mem); // Membrane
        color("gold")      translate([0, 0, z_p5]) gasket(th_p5);       // Part 5
        color("lightgray") translate([0, 0, z_p6]) flow_chamber(th_p6, 10.1); // Part 6 (Tube offset for 22.2 gap)
        color("gold")      translate([0, 0, z_p7]) gasket(th_p7);       // Part 7
        color("darkgray")  translate([0, 0, z_p8]) end_plate(th_p8);    // Part 8
    }

    // Apply Part Name Labels (Right Side)
    part_label("a. Part 1", z_p1 + th_p1/2);
    part_label("b. Part 2", z_p2 + th_p2/2);
    part_label("c. Part 3", z_p3 + th_p3/2);
    part_label("d. Part 4", z_p4 + th_p4/2);
    part_label("e. Membrane", z_mem);
    part_label("f. Part 5", z_p5 + th_p5/2);
    part_label("g. Part 6", z_p6 + th_p6/2);
    part_label("h. Part 7", z_p7 + th_p7/2);
    part_label("i. Part 8", z_p8 + th_p8/2);

    // Apply Required Dimension Annotations
    // 1. Total Thickness: 58.2 (Bottom side)
    dimension_mark("58.2", [0, -frame_size/2, z_p1], [0, -frame_size/2, z_p8+th_p8], [0, -20, 0]);
    
    // 2. Core Thickness: 24.0 (Top side)
    dimension_mark("24", [0, frame_size/2, z_p3], [0, frame_size/2, z_p6+th_p6], [0, 20, 0]);
    
    // 3. Tube Gap: 22.2 (Top-most side)
    z_tube_p3 = z_p3 + 0.9;
    z_tube_p6 = z_p6 + 10.1;
    dimension_mark("22.2", [0, frame_size/2+15, z_tube_p3], [0, frame_size/2+15, z_tube_p6], [0, 15, 0]);

    // 4. Inner Diameter: 51.5 (Front face, projected outwards for visibility)
    dimension_mark("51.5", [-inner_dia/2, 0, z_p8+th_p8], [inner_dia/2, 0, z_p8+th_p8], [0, 0, 15], text_rot=[0,0,0]);
}

// Render Model
reactor_assembly();