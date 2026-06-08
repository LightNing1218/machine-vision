// ==========================================
// Global Parameters
// ==========================================
// Base dimensions for the flow cell plates
plate_length = 75.0;      // Outer length of all square plates
plate_width = 75.0;       // Outer width of all square plates
plate_thickness = 6.0;    // Thickness of Plate_A and Plate_B

// Plate B specific
plate_B_total_length = 95.0; // Plate B total length including side inlet/outlet tubes
hex_hole_width = 40.0;       // Width of the hexagonal hole

// Flow field and holes
channel_diameter = 3.0;   // Fluid flow hole diameter
ref_hole_diameter = 0.5;  // Reference electrode hole diameter
tube_outer_dia = 5.0;     // Outer diameter of the inlet/outlet connector tubes

// Gaskets
gasket_thickness = 1.0;   // Adjusted gasket thickness (matches electrocatalyst material roughly)

// Assembly configuration
explode_spacing = 25.0;   // Spacing distance for expanded assembly view


// ==========================================
// Modules (Strict Modularity)
// ==========================================

// Compliance: SOP-Section-2.1
// Module for 3D Text Annotation (Labels for Parts)
module Label_Text(text_str, size=4) {
    color("red")
    linear_extrude(0.5)
    text(text_str, size=size, valign="center");
}

// Compliance: SOP-Section-2.2
// Module for 3D Text Annotation (Dimension numbers)
module Dimension_Text(text_str, size=3) {
    color("blue")
    linear_extrude(0.5)
    text(text_str, size=size, halign="center", valign="center");
}

// Compliance: SOP-Section-2.3
// Module for simplified serpentine flow field
module Serpentine_Field() {
    union() {
        // Horizontal straight channels
        translate([0, -10, 0]) cube([30, 2, 1.5], center=true);
        translate([0, -5, 0])  cube([30, 2, 1.5], center=true);
        translate([0, 0, 0])   cube([30, 2, 1.5], center=true);
        translate([0, 5, 0])   cube([30, 2, 1.5], center=true);
        translate([0, 10, 0])  cube([30, 2, 1.5], center=true);
        // Vertical connector channels
        translate([14, -7.5, 0])  cube([2, 5, 1.5], center=true);
        translate([-14, -2.5, 0]) cube([2, 5, 1.5], center=true);
        translate([14, 2.5, 0])   cube([2, 5, 1.5], center=true);
        translate([-14, 7.5, 0])  cube([2, 5, 1.5], center=true);
    }
}

// Compliance: SOP-Section-2.4
// Module for the O-Ring
module O_Ring() {
    color("black")
    difference() {
        cube([44, 44, 1.5], center=true);
        cube([41, 41, 2.0], center=true);
    }
}

// Compliance: SOP-Section-2.5
// Module for Plate_A (Top & Bottom, containing serpentine flow field)
module Plate_A() {
    color("ghostwhite")
    difference() {
        union() {
            // Main rectangular body
            cube([plate_length, plate_width, plate_thickness], center=true);
            // Inlet/Outlet connection tubes on the back face
            translate([10, 10, plate_thickness/2]) cylinder(h=5, d=tube_outer_dia, $fn=30);
            translate([-10, -10, plate_thickness/2]) cylinder(h=5, d=tube_outer_dia, $fn=30);
        }
        // Hollow pathways
        // 3.0mm inlet/outlet holes through the whole thickness
        translate([10, 10, 0]) cylinder(h=plate_thickness+15, d=channel_diameter, center=true, $fn=30);
        translate([-10, -10, 0]) cylinder(h=plate_thickness+15, d=channel_diameter, center=true, $fn=30);
        
        // Inner recessed square area for serpentine field
        translate([0, 0, -plate_thickness/2 + 0.5]) cube([35, 35, 1.5], center=true);
        
        // Serpentine flow field tracks
        translate([0, 0, -plate_thickness/2 + 0.5]) Serpentine_Field();
        
        // Groove for O-ring
        difference() {
            translate([0, 0, -plate_thickness/2]) cube([45, 45, 2], center=true);
            translate([0, 0, -plate_thickness/2]) cube([40, 40, 2.5], center=true);
        }
    }
}

// Compliance: SOP-Section-2.6
// Module for Plate_B (Center plate with hexagonal hole and side pipes)
module Plate_B() {
    color("ghostwhite")
    difference() {
        union() {
            // Main rectangular body
            cube([plate_length, plate_width, plate_thickness], center=true);
            // Side extended tubes (increases total length to 95mm)
            rotate([0, 90, 0]) cylinder(h=plate_B_total_length, d=tube_outer_dia, center=true, $fn=30);
        }
        
        // Center Hexagonal hole
        cylinder(h=plate_thickness+2, d=hex_hole_width, $fn=6, center=true);
        
        // Fluid flow inner channels (3.0mm) across the extended tubes
        rotate([0, 90, 0]) cylinder(h=plate_B_total_length+2, d=channel_diameter, center=true, $fn=30);
        
        // Small opening near inlet for 0.5 mm wire-based reference electrode
        translate([25, 15, 0]) cylinder(h=plate_thickness+2, d=ref_hole_diameter, center=true, $fn=10);
    }
}

// Compliance: SOP-Section-2.7
// Module for Square Gaskets (Gasket 1 and Gasket 3)
module Gasket_Square() {
    color("darkslategrey")
    difference() {
        cube([plate_length, plate_width, gasket_thickness], center=true);
        // Inner square cut to identical dimension of Plate A inner square
        cube([35, 35, gasket_thickness+2], center=true);
    }
}

// Compliance: SOP-Section-2.8
// Module for Hex Gaskets (Gasket 2)
module Gasket_Hex() {
    color("darkslategrey")
    difference() {
        cube([plate_length, plate_width, gasket_thickness], center=true);
        // Hexagonal cut
        cylinder(h=gasket_thickness+2, d=hex_hole_width, $fn=6, center=true);
    }
}

// ==========================================
// Decoupled Assembly
// ==========================================

// Compliance: SOP-Section-2.9
// Comprehensive Flow Cell Assembly
module Flow_Cell_Assembly() {
    // Calculate Z positions for each layer based on explode spacing
    z1 = 0;
    z2 = z1 + (plate_thickness/2 + gasket_thickness/2) + explode_spacing;
    z3 = z2 + (gasket_thickness/2 + gasket_thickness/2) + explode_spacing;
    z4 = z3 + (gasket_thickness/2 + plate_thickness/2) + explode_spacing;
    z5 = z4 + (plate_thickness/2 + gasket_thickness/2) + explode_spacing;
    z6 = z5 + (gasket_thickness/2 + plate_thickness/2) + explode_spacing;

    union() {
        // ----------------------------------------------------
        // Part 1: Plate_A (Bottom)
        // ----------------------------------------------------
        translate([0, 0, z1]) {
            rotate([180, 0, 0]) Plate_A();  // Serpentine face pointing UP
            translate([0, 0, plate_thickness/2 - 0.5]) O_Ring();
            
            translate([plate_length/2 + 20, 0, 0]) Label_Text("Part 1: Plate_A (Bottom)");
            translate([0, -plate_width/2 - 10, 0]) Dimension_Text("75 mm");
            translate([-plate_length/2 - 5, 0, 0]) rotate([90, 0, 90]) Dimension_Text("6 mm Thickness");
            translate([15, 20, plate_thickness/2 + 2]) Dimension_Text("3.0 mm hole");
        }

        // ----------------------------------------------------
        // Part 2: Gasket 1 (with Square Hole)
        // ----------------------------------------------------
        translate([0, 0, z2]) {
            Gasket_Square();
            
            translate([plate_length/2 + 20, 0, 0]) Label_Text("Part 2: Gasket 1");
            translate([-plate_length/2 - 5, 0, 0]) rotate([90, 0, 90]) Dimension_Text("1 mm Thick");
        }

        // ----------------------------------------------------
        // Part 3: Gasket 2 (with Hex Hole) & Porous Membrane
        // ----------------------------------------------------
        translate([0, 0, z3]) {
            Gasket_Hex();
            
            translate([plate_length/2 + 20, 0, 0]) Label_Text("Part 3: Gasket 2");
            translate([0, -plate_width/2 - 10, 0]) Dimension_Text("75 mm");
        }

        // ----------------------------------------------------
        // Part 4: Plate_B
        // ----------------------------------------------------
        translate([0, 0, z4]) {
            Plate_B();
            
            translate([plate_length/2 + 20, 0, 0]) Label_Text("Part 4: Plate_B");
            translate([0, -plate_width/2 - 10, 0]) Dimension_Text("75 mm width");
            translate([-plate_length/2 - 5, 0, 0]) rotate([90, 0, 90]) Dimension_Text("6 mm Thickness");
            translate([plate_B_total_length/2 + 10, 0, 0]) Dimension_Text("95 mm Total Length (with tubes)");
            translate([-plate_B_total_length/2 - 10, -5, 0]) Dimension_Text("3.0 mm Inlet Flow Hole");
            translate([25, 25, 0]) Dimension_Text("0.5 mm ref electrode opening");
        }

        // ----------------------------------------------------
        // Part 5: Gasket 3 (with Square Hole)
        // ----------------------------------------------------
        translate([0, 0, z5]) {
            Gasket_Square();
            
            translate([plate_length/2 + 20, 0, 0]) Label_Text("Part 5: Gasket 3");
            translate([-plate_length/2 - 5, 0, 0]) rotate([90, 0, 90]) Dimension_Text("1 mm Thick");
        }

        // ----------------------------------------------------
        // Part 6: Plate_A (Top)
        // ----------------------------------------------------
        translate([0, 0, z6]) {
            Plate_A();  // Serpentine face pointing DOWN
            translate([0, 0, -plate_thickness/2 + 0.5]) O_Ring();
            
            translate([plate_length/2 + 20, 0, 0]) Label_Text("Part 6: Plate_A (Top)");
            translate([0, -plate_width/2 - 10, 0]) Dimension_Text("75 mm");
            translate([-plate_length/2 - 5, 0, 0]) rotate([90, 0, 90]) Dimension_Text("6 mm Thickness");
        }
    }
}

// Trigger Render Process
Flow_Cell_Assembly();