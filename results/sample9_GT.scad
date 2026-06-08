// ==========================================
// Global Parameters (参数化定义)
// ==========================================
reactor_length = 260;           // Overall length of the reactor (Y-axis)
reactor_width = 150;            // Overall width of the reactor (X-axis)

// Thickness Parameters (Total = 56, Center = 24)
part1_thickness = 16;           // Part 1 thickness
part2_thickness = 11.9;         // Part 2 thickness
membrane_thickness = 0.2;       // Membrane thickness
part3_thickness = 11.9;         // Part 3 thickness
part4_thickness = 16;           // Part 4 thickness

// Feature Parameters
center_hole_diameter = 50;      // Cathode connection opening
inlet_outlet_diameter = 12.5;   // Liquid inlet/outlet opening
inlet_outlet_distance = 160;    // Distance between inlet and outlet (Y-axis)
screw_diameter = 6;             // Screw hole diameter
octagon_length = 217.6;         // Inner octagon length from top to bottom
octagon_width = 100;            // Inner octagon width

// Z-axis stacking positions
z_part1 = 0;
z_part2 = z_part1 + part1_thickness;
z_membrane = z_part2 + part2_thickness;
z_part3 = z_membrane + membrane_thickness;
z_part4 = z_part3 + part3_thickness;
z_top = z_part4 + part4_thickness;

$fn = 60; // Smoothness for cylinders

// ==========================================
// Helper Modules (Strict Modularity)
// ==========================================

// Compliance: SOP-Section-4.7 (Screw holes must be on sides, avoid octagon)
module screw_holes(h) {
    // Left side holes
    translate([-60,  115, -1]) cylinder(d=screw_diameter, h=h+2);
    translate([-60,   40, -1]) cylinder(d=screw_diameter, h=h+2);
    translate([-60,  -40, -1]) cylinder(d=screw_diameter, h=h+2);
    translate([-60, -115, -1]) cylinder(d=screw_diameter, h=h+2);
    
    // Right side holes
    translate([ 60,  115, -1]) cylinder(d=screw_diameter, h=h+2);
    translate([ 60,   40, -1]) cylinder(d=screw_diameter, h=h+2);
    translate([ 60,  -40, -1]) cylinder(d=screw_diameter, h=h+2);
    translate([ 60, -115, -1]) cylinder(d=screw_diameter, h=h+2);
}

// Compliance: SOP-Section-4.2 & 6 (Octagonal cutout 217.6mm length)
module octagonal_cutout(h) {
    linear_extrude(height=h+2)
    polygon(points=[
        [ octagon_width/2 - 10,  octagon_length/2],
        [ octagon_width/2,       octagon_length/2 - 28.8],
        [ octagon_width/2,      -octagon_length/2 + 28.8],
        [ octagon_width/2 - 10, -octagon_length/2],
        [-octagon_width/2 + 10, -octagon_length/2],
        [-octagon_width/2,      -octagon_length/2 + 28.8],
        [-octagon_width/2,       octagon_length/2 - 28.8],
        [-octagon_width/2 + 10,  octagon_length/2]
    ]);
}

// ==========================================
// Part Modules (Standardized Tagging)
// ==========================================

// Compliance: SOP-Section-4.1 (Part 1: screw holes, center 50mm, side inlets)
module part1() {
    difference() {
        cube([reactor_width, reactor_length, part1_thickness], center=true);
        
        translate([0, 0, -part1_thickness/2]) {
            screw_holes(part1_thickness);
            translate([0, 0, -1]) cylinder(d=center_hole_diameter, h=part1_thickness+2);
            translate([0,  inlet_outlet_distance/2, -1]) cylinder(d=inlet_outlet_diameter, h=part1_thickness+2);
            translate([0, -inlet_outlet_distance/2, -1]) cylinder(d=inlet_outlet_diameter, h=part1_thickness+2);
        }
    }
}

// Compliance: SOP-Section-4.2 (Part 2: octagonal center)
module part2() {
    difference() {
        cube([reactor_width, reactor_length, part2_thickness], center=true);
        translate([0, 0, -part2_thickness/2 - 1]) screw_holes(part2_thickness);
        translate([0, 0, -part2_thickness/2 - 1]) octagonal_cutout(part2_thickness);
    }
}

// Compliance: SOP-Section-4.3 (Membrane: solid octagon)
module membrane() {
    translate([0, 0, -membrane_thickness/2])
    linear_extrude(height=membrane_thickness)
    polygon(points=[
        [ octagon_width/2 - 10,  octagon_length/2],
        [ octagon_width/2,       octagon_length/2 - 28.8],
        [ octagon_width/2,      -octagon_length/2 + 28.8],
        [ octagon_width/2 - 10, -octagon_length/2],
        [-octagon_width/2 + 10, -octagon_length/2],
        [-octagon_width/2,      -octagon_length/2 + 28.8],
        [-octagon_width/2,       octagon_length/2 - 28.8],
        [-octagon_width/2 + 10,  octagon_length/2]
    ]);
}

// Compliance: SOP-Section-4.4 (Part 3: Identical to Part 2)
module part3() {
    part2();
}

// Compliance: SOP-Section-4.5 (Part 4: Identical to Part 1)
module part4() {
    part1();
}

// ==========================================
// Annotations Module (Tags & Dimensions)
// ==========================================

// Compliance: SOP-Section-Task-Annotations
module annotations() {
    // 1. Part Name Labels (Right Side)
    color("Black") {
        translate([85, 0, z_part1 + part1_thickness/2]) rotate([90, 0, 90]) text("Part 1", size=8, halign="center", valign="center");
        translate([85, 0, z_part2 + part2_thickness/2]) rotate([90, 0, 90]) text("Part 2", size=8, halign="center", valign="center");
        translate([85, 0, z_membrane]) rotate([90, 0, 90]) text("Membrane", size=6, halign="center", valign="center");
        translate([85, 0, z_part3 + part3_thickness/2]) rotate([90, 0, 90]) text("Part 3", size=8, halign="center", valign="center");
        translate([85, 0, z_part4 + part4_thickness/2]) rotate([90, 0, 90]) text("Part 4", size=8, halign="center", valign="center");
    }

    // 2. Dimension: 56 mm (Total Thickness - Left Side)
    color("Red") {
        translate([-85, 0, z_part1]) cube([5, 2, z_top]); // Vertical line
        translate([-90, 0, z_part1]) cube([10, 2, 1]);    // Bottom bracket
        translate([-90, 0, z_top]) cube([10, 2, 1]);      // Top bracket
        translate([-95, 0, z_top/2]) rotate([90, 0, 90]) text("56 mm", size=8, halign="center", valign="center");
    }

    // 3. Dimension: 24 mm (Center Combo Thickness - Left Side)
    color("Blue") {
        translate([-110, 0, z_part2]) cube([5, 2, 24]);   // Vertical line
        translate([-115, 0, z_part2]) cube([10, 2, 1]);   // Bottom bracket
        translate([-115, 0, z_part4]) cube([10, 2, 1]);   // Top bracket
        translate([-120, 0, z_part2 + 12]) rotate([90, 0, 90]) text("24 mm", size=8, halign="center", valign="center");
    }

    // 4. Dimension: 50 mm (Center Hole - Top View)
    color("DarkGreen") {
        translate([0, 0, z_top + 5]) cylinder(d=center_hole_diameter, h=1, $fn=60);
        translate([0, 30, z_top + 5]) text("Dia: 50 mm", size=8, halign="center", valign="center");
        translate([0, 0, z_top + 2]) cylinder(d=2, h=4); // Center marker
    }

    // 5. Dimension: 217.6 mm (Octagon Length - Front View)
    color("Purple") {
        translate([40, -octagon_length/2, z_top + 2]) cube([2, octagon_length, 2]); // Horizontal line
        translate([35, -octagon_length/2, z_top + 2]) cube([12, 2, 2]);             // Left bracket
        translate([35,  octagon_length/2, z_top + 2]) cube([12, 2, 2]);             // Right bracket
        translate([50, 0, z_top + 2]) text("217.6 mm", size=8, halign="center", valign="center");
    }
}

// ==========================================
// Decoupled Assembly (Main Execution)
// ==========================================

// Compliance: SOP-Section-4.6 (Layer the printed parts bottom to top)
union() {
    // Base Reactor
    // Alpha channel applied to outer blocks so inner annotations/octagons can be partially seen
    translate([0, 0, z_part1 + part1_thickness/2]) color("LightGray", 0.6) part1();
    translate([0, 0, z_part2 + part2_thickness/2]) color("DarkSlateGray", 0.9) part2();
    translate([0, 0, z_membrane + membrane_thickness/2]) color("SaddleBrown", 0.8) membrane();
    translate([0, 0, z_part3 + part3_thickness/2]) color("DarkSlateGray", 0.9) part3();
    translate([0, 0, z_part4 + part4_thickness/2]) color("LightGray", 0.6) part4();
    
    // Add 3D Annotations
    annotations();
}