// ==========================================
// Global Parameters (参数化定义)
// ==========================================
plate_width = 75.0;         // Base width of all plates (mm)
plate_length = 75.0;        // Base length of all plates (mm)
plate_thickness = 6.0;      // Thickness of plates A and B (mm)
plate_b_length = 95.0;      // Total length of Plate B including tubes (mm)

channel_diameter = 3.0;     // Diameter of fluid flow holes (mm)
ref_electrode_dia = 0.5;    // Diameter of reference electrode hole (mm)
gasket_thickness = 1.0;     // Thickness of gasket (adjusted to fit electrocatalyst)
active_area_size = 40.0;    // Inner square/serpentine area size (mm)
hex_radius = 22.0;          // Inner hexagon radius (mm)

explode_spacing = 30.0;     // Z-axis spacing for assembly visualization

$fn = 50;                   // Resolution for cylinders/holes

// ==========================================
// Helper Modules for Annotation (辅助标注模块)
// ==========================================

// Compliance: Standardized Tagging - Annotation Helper
module 3d_annotation(text_string, text_size=4) {
    color("black")
    linear_extrude(1.0)
    text(text_string, size=text_size, valign="center", halign="left");
}

// Compliance: Standardized Tagging - Dimension Line Helper
module dimension_mark(val_string) {
    color("red") {
        translate([0, 0, 0.5])
        linear_extrude(1.0)
        text(val_string, size=3.5, valign="center", halign="center");
    }
}

// ==========================================
// Physical Component Modules (完全模块化)
// ==========================================

// Compliance: Ref-1, Ref-6, Ref-8, Ref-9
// SOP-Section: Plate_A Design (Serpentine flow field)
module plate_A() {
    difference() {
        // Main Body
        color("LightGrey")
        cube([plate_width, plate_length, plate_thickness], center=true);
        
        // Simplified Serpentine Flow Field & Inner Square (Ref 9 - inner square)
        translate([0, 0, plate_thickness/2 - 1])
        cube([active_area_size, active_area_size, 2.1], center=true);
        
        // Inlet / Outlet Holes (3.0mm diameter)
        translate([0, active_area_size/2 - 2, 0])
        cylinder(h=plate_thickness+2, d=channel_diameter, center=true);
        translate([0, -active_area_size/2 + 2, 0])
        cylinder(h=plate_thickness+2, d=channel_diameter, center=true);
    }
    
    // Dimension Annotation for Plate_A (75mm x 75mm x 6mm)
    translate([0, plate_length/2 + 5, 0]) dimension_mark("75 mm");
    translate([plate_width/2 + 5, 0, 0]) rotate([0, 0, -90]) dimension_mark("75 mm");
    translate([plate_width/2 + 2, plate_length/2 + 2, 0]) dimension_mark("Thickness: 6 mm");
}

// Compliance: Ref-1, Ref-7, Ref-8, Ref-9
// SOP-Section: Plate_B Design (Hexagonal center, shifted connections)
module plate_B() {
    union() {
        difference() {
            // Main Body
            color("DarkGrey")
            cube([plate_width, plate_length, plate_thickness], center=true);
            
            // Hollow Hexagonal Center
            cylinder(h=plate_thickness+2, r=hex_radius, $fn=6, center=true);
            
            // Reference Electrode Opening near inlet (0.5 mm)
            translate([-hex_radius - 5, 0, 0])
            cylinder(h=plate_thickness+2, d=ref_electrode_dia, center=true);
        }
        
        // Shifted Inlet/Outlet Connections (Total length 95mm)
        difference() {
            color("DarkGrey")
            cube([plate_b_length, 10, plate_thickness], center=true);
            
            // Fluid flow channels (3.0mm diameter) through the shifted tubes
            rotate([0, 90, 0])
            cylinder(h=plate_b_length+2, d=channel_diameter, center=true);
        }
    }
    
    // Dimension Annotations for Plate_B (95mm length, holes)
    translate([0, -15, 0]) dimension_mark("Total Length: 95 mm");
    translate([-hex_radius - 5, 5, plate_thickness/2]) dimension_mark("0.5mm Ref Hole");
    translate([-plate_b_length/2 - 5, 0, 0]) dimension_mark("3.0mm Inlet");
}

// Compliance: Ref-2, Ref-3, Ref-9
// SOP-Section: Gasket 1 & 3 Design (Rubber gasket with inner square)
module gasket_square() {
    difference() {
        color("Orange")
        cube([plate_width, plate_length, gasket_thickness], center=true);
        
        // Inner square cut (Matches Plate_A active area)
        cube([active_area_size, active_area_size, gasket_thickness+2], center=true);
    }
}

// Compliance: Ref-2, Ref-3, Ref-9
// SOP-Section: Gasket 2 Design (Rubber gasket with hexagonal hole)
module gasket_hex() {
    difference() {
        color("Orange")
        cube([plate_width, plate_length, gasket_thickness], center=true);
        
        // Inner hexagonal cut (Matches Plate_B hex area)
        cylinder(h=gasket_thickness+2, r=hex_radius, $fn=6, center=true);
    }
}


// ==========================================
// Decoupled Assembly (解耦调用与组装)
// ==========================================

// Compliance: Ref-9 (Flow Cell Assembly order a-f)
module flow_cell_assembly() {
    
    // Part 1: Plate_A (Bottom)
    translate([0, 0, 0 * explode_spacing]) {
        plate_A();
        translate([plate_width/2 + 20, 0, 0]) 
        3d_annotation("Part 1: Plate_A (Bottom)");
    }
    
    // Part 2: Gasket 1
    translate([0, 0, 1 * explode_spacing]) {
        gasket_square();
        translate([plate_width/2 + 20, 0, 0]) 
        3d_annotation("Part 2: Gasket 1 (Anode Holder)");
    }
    
    // Part 3: Gasket 2
    translate([0, 0, 2 * explode_spacing]) {
        gasket_hex();
        translate([plate_width/2 + 20, 0, 0]) 
        3d_annotation("Part 3: Gasket 2 (Membrane Holder)");
    }
    
    // Part 4: Plate_B
    translate([0, 0, 3 * explode_spacing]) {
        plate_B();
        translate([plate_width/2 + 20, 0, 0]) 
        3d_annotation("Part 4: Plate_B (Middle Hex Plate)");
    }
    
    // Part 5: Gasket 3
    translate([0, 0, 4 * explode_spacing]) {
        gasket_square();
        translate([plate_width/2 + 20, 0, 0]) 
        3d_annotation("Part 5: Gasket 3 (Cathode Holder)");
    }
    
    // Part 6: Plate_A (Top)
    translate([0, 0, 5 * explode_spacing]) {
        // Top plate is flipped face-down towards the reactor core
        rotate([180, 0, 0]) plate_A();
        translate([plate_width/2 + 20, 0, 0]) 
        3d_annotation("Part 6: Plate_A (Top)");
    }
}

// Execute the assembly
flow_cell_assembly();