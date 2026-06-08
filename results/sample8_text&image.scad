// Global Parameters
plate_w = 75;            // Reactor width
plate_l = 75;            // Reactor length
plate_h = 6;             // Plate thickness
tube_length_E = 95;      // Total length of Plate_E with inlet tubes
tube_dia_out = 4.0;      // Outer diameter of tubes
tube_dia_in = 2.0;       // Inner diameter of inlet tubes for Plate_E
tube_f_dia = 3.0;        // Diameter of fluid flow holes on Plate_F
hole_dia = 4.0;          // Screw hole diameter
hole_margin = 6.0;       // Screw hole distance from edge

hex_radius = 20.0;       // Radius of the hexagonal center in Plate E
gasket_h = 1.0;          // Rubber gasket thickness
membrane_h = 0.5;        // Membrane thickness

z_step = 25;             // Spacing for exploded view assembly

// Compliance: SOP-Section-2.1
// Module for 3D Text Annotation
module Annotation_Text(txt, size_val=4) {
    linear_extrude(1) text(txt, size=size_val, halign="center", valign="center");
}

// Compliance: SOP-Section-2.2
// Module for precise physical dimension lines and text
module Dimension_Line(start_pt, end_pt, val_str, offset=[0,0,0]) {
    color("blue") {
        translate(start_pt + offset) sphere(r=0.5, $fn=10);
        translate(end_pt + offset) sphere(r=0.5, $fn=10);
        hull() {
            translate(start_pt + offset) sphere(r=0.2, $fn=10);
            translate(end_pt + offset) sphere(r=0.2, $fn=10);
        }
        translate((start_pt + end_pt)/2 + offset + [0, 2, 2]) {
            Annotation_Text(val_str, 3);
        }
    }
}

// Compliance: SOP-Section-2.3
// Base module for the square plate and its 8 perimeter holes
module base_plate(thickness) {
    difference() {
        cube([plate_w, plate_l, thickness], center=true);
        // 8 perimeter holes for screw-based clamping
        for(x = [-1, 0, 1]) {
            for(y = [-1, 0, 1]) {
                if(x != 0 || y != 0) {
                    translate([x * (plate_w/2 - hole_margin), y * (plate_l/2 - hole_margin), 0])
                        cylinder(r=hole_dia/2, h=thickness+2, center=true, $fn=20);
                }
            }
        }
    }
}

// Compliance: SOP-Section-2.4
// Plate_E: Square plate with hollow hexagonal center and opposing fluid tubes
module Plate_E() {
    union() {
        difference() {
            base_plate(plate_h);
            // Hollow hexagonal center
            cylinder(r=hex_radius, h=plate_h+2, center=true, $fn=6);
            // Inner tunnel for fluid introduction
            rotate([0, 90, 0]) cylinder(r=tube_dia_in/2, h=plate_w+2, center=true, $fn=20);
        }
        // Extended inlet tubes on opposing sides
        difference() {
            rotate([0, 90, 0]) cylinder(r=tube_dia_out/2, h=tube_length_E, center=true, $fn=20);
            rotate([0, 90, 0]) cylinder(r=tube_dia_in/2, h=tube_length_E+2, center=true, $fn=20);
            // Remove the intersection area to keep the center hexagon clear
            cube([plate_w-1, tube_dia_out+2, tube_dia_out+2], center=true);
        }
    }
}

// Compliance: SOP-Section-2.5
// Plate_F: Square plate with open serpentine flow channel and fluid ports
module Plate_F() {
    difference() {
        base_plate(plate_h);
        // Central shallow pocket for serpentine channel
        translate([0, 0, plate_h/2 - 1]) cube([35, 35, 2.1], center=true);
        // Emulated serpentine deep channels
        for(x = [-8, 0, 8]) {
            translate([x, 0, plate_h/2 - 2]) cube([4, 25, 4.1], center=true);
        }
        translate([-4, 10, plate_h/2 - 2]) cube([12, 4, 4.1], center=true);
        translate([4, -10, plate_h/2 - 2]) cube([12, 4, 4.1], center=true);
        
        // Fluid flow holes (3.0 mm diameter)
        translate([-8, -10, 0]) cylinder(r=tube_f_dia/2, h=plate_h+2, center=true, $fn=20);
        translate([8, 10, 0]) cylinder(r=tube_f_dia/2, h=plate_h+2, center=true, $fn=20);
    }
    // External tubes bridging the holes on the backside
    translate([-8, -10, -plate_h/2 - 3]) difference() {
        cylinder(r=tube_f_dia/2 + 1, h=6, center=true, $fn=20);
        cylinder(r=tube_f_dia/2, h=6.2, center=true, $fn=20);
    }
    translate([8, 10, -plate_h/2 - 3]) difference() {
        cylinder(r=tube_f_dia/2 + 1, h=6, center=true, $fn=20);
        cylinder(r=tube_f_dia/2, h=6.2, center=true, $fn=20);
    }
}

// Compliance: SOP-Section-2.6
// Gasket & Cathode (Rubber gasket holding cathode with copper tape tag)
module Part2_Gasket_Cathode() {
    union() {
        difference() {
            base_plate(gasket_h);
            cube([35, 35, gasket_h+2], center=true); // Hollow center for electrode
        }
        color("darkgray") cube([35, 35, gasket_h], center=true); // Cathode material
        // Copper tape tag sticking outside
        translate([30, 0, 0]) color("orange") cube([25, 10, gasket_h+0.2], center=true);
    }
}

// Compliance: SOP-Section-2.7
// Membrane
module Part4_Membrane() {
    color("white", 0.6) base_plate(membrane_h);
}

// Compliance: SOP-Section-2.8
// Gasket with center square removed
module Part5_Gasket_SquareCut() {
    difference() {
        base_plate(gasket_h);
        cube([35, 35, gasket_h+2], center=true); // Center square removed
    }
}

// Compliance: SOP-Section-2.9
// Gasket & Anode (Rubber gasket holding anode with copper tape tag)
module Part6_Gasket_Anode() {
    union() {
        difference() {
            base_plate(gasket_h);
            cube([35, 35, gasket_h+2], center=true); 
        }
        color("dimgray") cube([35, 35, gasket_h], center=true); // Anode material
        // Copper tape tag sticking outside (opposite side)
        translate([-30, 0, 0]) color("orange") cube([25, 10, gasket_h+0.2], center=true);
    }
}

// Compliance: SOP-Section-3.0
// Decoupled Assembly & Annotations
union() {
    // ---------------------------------------------------------
    // Part 1: Plate_F (Top)
    // ---------------------------------------------------------
    translate([0, 0, 6 * z_step]) {
        color("gold") Plate_F();
        translate([plate_w/2 + 40, 0, 0]) color("red") Annotation_Text("Part 1: Plate_F (Top)");
        
        // Accurate localized physical dimension markings
        Dimension_Line([-plate_w/2, plate_l/2, 0], [plate_w/2, plate_l/2, 0], "75 mm", offset=[0, 8, 0]);
        Dimension_Line([plate_w/2, -plate_l/2, -plate_h/2], [plate_w/2, -plate_l/2, plate_h/2], "6 mm", offset=[8, 0, 0]);
    }

    // ---------------------------------------------------------
    // Part 2: Rubber gasket + Cathode
    // ---------------------------------------------------------
    translate([0, 0, 5 * z_step]) {
        color("black") Part2_Gasket_Cathode();
        translate([plate_w/2 + 40, 0, 0]) color("red") Annotation_Text("Part 2: Gasket + Cathode");
        Dimension_Line([-plate_w/2, -plate_l/2, 0], [-plate_w/2, plate_l/2, 0], "75 mm", offset=[-8, 0, 0]);
    }

    // ---------------------------------------------------------
    // Part 3: Plate_E
    // ---------------------------------------------------------
    translate([0, 0, 4 * z_step]) {
        color("gold") Plate_E();
        translate([plate_w/2 + 40, 0, 0]) color("red") Annotation_Text("Part 3: Plate_E");
        
        // Annotation for 95 mm total length due to tubes
        Dimension_Line([-tube_length_E/2, 0, 0], [tube_length_E/2, 0, 0], "95 mm (w/ Tubes)", offset=[0, 15, 0]);
    }

    // ---------------------------------------------------------
    // Part 4: Membrane
    // ---------------------------------------------------------
    translate([0, 0, 3 * z_step]) {
        Part4_Membrane();
        translate([plate_w/2 + 40, 0, 0]) color("red") Annotation_Text("Part 4: Membrane");
    }

    // ---------------------------------------------------------
    // Part 5: Rubber gasket (Center Cutout)
    // ---------------------------------------------------------
    translate([0, 0, 2 * z_step]) {
        color("black") Part5_Gasket_SquareCut();
        translate([plate_w/2 + 40, 0, 0]) color("red") Annotation_Text("Part 5: Gasket (Cutout)");
    }

    // ---------------------------------------------------------
    // Part 6: Rubber gasket + Anode
    // ---------------------------------------------------------
    translate([0, 0, 1 * z_step]) {
        color("black") Part6_Gasket_Anode();
        translate([plate_w/2 + 40, 0, 0]) color("red") Annotation_Text("Part 6: Gasket + Anode");
    }

    // ---------------------------------------------------------
    // Part 7: Plate_F (Bottom)
    // ---------------------------------------------------------
    translate([0, 0, 0]) {
        // Bottom plate is flipped 180 degrees so the inner channel faces up to the reactor core
        rotate([180, 0, 0]) color("gold") Plate_F();
        translate([plate_w/2 + 40, 0, 0]) color("red") Annotation_Text("Part 7: Plate_F (Bottom)");
        
        // Hole diameter dimension localized at fluid port
        Dimension_Line([-8-tube_f_dia/2, -10, plate_h/2+3], [-8+tube_f_dia/2, -10, plate_h/2+3], "Dia: 3.0 mm", offset=[0, -8, 0]);
    }
}