// =====================================================================
// 3D Printable Flow Reactors for Electrochemistry (Lab-Scale)
// Global Parameters Definition
// =====================================================================
plate_l = 75.0;            // Plate length (mm)
plate_w = 75.0;            // Plate width (mm)
plate_t = 6.0;             // Plate thickness (mm)
tube_l = 10.0;             // Inlet tube extra length per side (mm)
tube_od = 4.0;             // Tube outer diameter (mm)
tube_id = 3.175;           // Tube inner diameter (1/8 inch as per literature)
channel_d = 3.0;           // Serpentine channel diameter/width (mm)
hex_r = 20.0;              // Hexagonal center circumradius (mm)
screw_d = 3.2;             // Screw hole diameter (M3 screw clearance)
gasket_t = 1.5;            // Rubber gasket thickness (mm)
ref_hole_d = 0.5;          // Reference electrode opening diameter (mm)
text_clr = "Black";        // Annotation text color
dim_clr = "Red";           // Dimension annotation line color

// =====================================================================
// Utility Modules for Geometry and Annotations
// =====================================================================

// Compliance: SOP-Section-2.2
module Draw_Label(txt_val, z_pos) {
    // 3D Text Annotation for Parts (Layers)
    translate([plate_l/2 + 20, 0, z_pos]) 
        rotate([0, 0, 0]) 
        color(text_clr) 
        text(txt_val, size=3.5, valign="center", halign="left");
}

// Compliance: SOP-Section-2.2
module Draw_Dimension(p1, p2, txt) {
    // 3D Dimension Line and Text Representation
    color(dim_clr) {
        hull() {
            translate(p1) sphere(r=0.5, $fn=15);
            translate(p2) sphere(r=0.5, $fn=15);
        }
        translate([(p1[0]+p2[0])/2, (p1[1]+p2[1])/2 - 6, (p1[2]+p2[2])/2 + 1])
            text(txt, size=3.5, halign="center", valign="bottom");
    }
}

// =====================================================================
// Basic Reactor Features Modules
// =====================================================================

// Compliance: SOP-Section-2.2
module serpentine_geometry() {
    // Serpentine flow channel geometry (3.0mm width)
    depth = 2.1;
    // End points
    translate([-15, 15, 0]) cylinder(h=depth, d=channel_d, $fn=20);
    translate([15, -15, 0]) cylinder(h=depth, d=channel_d, $fn=20);
    // Linear channels
    translate([-15, 15-channel_d/2, -0.1]) cube([30, channel_d, depth]);
    translate([15-channel_d/2, 0, -0.1]) cube([channel_d, 15, depth]);
    translate([-15, -channel_d/2, -0.1]) cube([30, channel_d, depth]);
    translate([-15-channel_d/2, -15, -0.1]) cube([channel_d, 15, depth]);
    translate([-15, -15-channel_d/2, -0.1]) cube([30, channel_d, depth]);
}

// Compliance: SOP-Section-2.2
module vertical_tubes() {
    // Top-facing tube connectors
    translate([-15, 15, plate_t]) cylinder(h=tube_l, d=tube_od, $fn=30);
    translate([15, -15, plate_t]) cylinder(h=tube_l, d=tube_od, $fn=30);
}

// Compliance: SOP-Section-2.2
module vertical_tube_holes() {
    // Hollow paths for top vertical tubes
    translate([-15, 15, -1]) cylinder(h=plate_t+tube_l+2, d=tube_id, $fn=30);
    translate([15, -15, -1]) cylinder(h=plate_t+tube_l+2, d=tube_id, $fn=30);
}

// Compliance: SOP-Section-2.2
module oring_groove() {
    // O-ring groove for sealing the serpentine field
    difference() {
        translate([-21, -21, -0.1]) cube([42, 42, 1.5]);
        translate([-19, -19, -0.2]) cube([38, 38, 2.0]);
    }
}

// Compliance: SOP-Section-2.2
module side_tubes() {
    // Side-facing tube connectors (increases length to 95mm)
    translate([plate_l/2, 0, plate_t/2]) rotate([0, 90, 0]) cylinder(h=tube_l, d=tube_od, $fn=30);
    translate([-plate_l/2 - tube_l, 0, plate_t/2]) rotate([0, 90, 0]) cylinder(h=tube_l, d=tube_od, $fn=30);
}

// Compliance: SOP-Section-2.2
module side_tube_holes() {
    // Hollow paths for side tubes into hex center
    translate([-plate_l/2 - tube_l - 1, 0, plate_t/2]) rotate([0, 90, 0]) cylinder(h=plate_l + 2*tube_l + 2, d=tube_id, $fn=30);
}

// Compliance: SOP-Section-2.2
module hex_center_hole() {
    // Central hexagonal cutout
    translate([0, 0, -1]) cylinder(h=plate_t+2, r=hex_r, $fn=6);
}

// Compliance: SOP-Section-2.2
module screw_holes() {
    // 8 perimeter holes for external screw-based clamping (avoiding nested loops)
    o = 32;
    h = plate_t + 2;
    translate([ o,  o, -1]) cylinder(h=h, d=screw_d, $fn=20);
    translate([-o,  o, -1]) cylinder(h=h, d=screw_d, $fn=20);
    translate([ o, -o, -1]) cylinder(h=h, d=screw_d, $fn=20);
    translate([-o, -o, -1]) cylinder(h=h, d=screw_d, $fn=20);
    translate([ o,  0, -1]) cylinder(h=h, d=screw_d, $fn=20);
    translate([-o,  0, -1]) cylinder(h=h, d=screw_d, $fn=20);
    translate([ 0,  o, -1]) cylinder(h=h, d=screw_d, $fn=20);
    translate([ 0, -o, -1]) cylinder(h=h, d=screw_d, $fn=20);
}

// =====================================================================
// Main Physical Component Modules (Strict Modularity)
// =====================================================================

// Compliance: SOP-Section-2.2
module Plate_A() {
    difference() {
        union() {
            translate([0, 0, plate_t/2]) cube([plate_l, plate_w, plate_t], center=true);
            vertical_tubes();
        }
        vertical_tube_holes();
        serpentine_geometry();
        oring_groove();
    }
}

// Compliance: SOP-Section-2.2
module Plate_B() {
    difference() {
        union() {
            translate([0, 0, plate_t/2]) cube([plate_l, plate_w, plate_t], center=true);
            side_tubes();
        }
        hex_center_hole();
        side_tube_holes();
        // 0.5 mm Reference electrode opening near inlet
        translate([-18, 12, -1]) cylinder(h=plate_t+2, d=ref_hole_d, $fn=15);
    }
}

// Compliance: SOP-Section-2.2
module Plate_C() {
    // Flat supportive plate
    translate([0, 0, plate_t/2]) cube([plate_l, plate_w, plate_t], center=true);
}

// Compliance: SOP-Section-2.2
module Plate_D() {
    // Same as B but without reference electrode hole
    difference() {
        union() {
            translate([0, 0, plate_t/2]) cube([plate_l, plate_w, plate_t], center=true);
            side_tubes();
        }
        hex_center_hole();
        side_tube_holes();
    }
}

// Compliance: SOP-Section-2.2
module Plate_E() {
    // Plate D with 8 screw holes
    difference() {
        Plate_D();
        screw_holes();
    }
}

// Compliance: SOP-Section-2.2
module Plate_F() {
    // Plate A with 8 screw holes
    difference() {
        Plate_A();
        screw_holes();
    }
}

// Compliance: SOP-Section-2.2
module Gasket_Full() {
    // Rubber gasket adapted to fit the flow geometry
    color("DarkSlateGray")
    difference() {
        translate([0, 0, gasket_t/2]) cube([plate_l, plate_w, gasket_t], center=true);
        hex_center_hole();
    }
}

// =====================================================================
// Decoupled Assemblies & Real-Scale Annotations
// =====================================================================

// Compliance: SOP-Section-2.2
module Reactor_Fig2b_Assembly() {
    // Layout for 3-Phase Electrolysis (A + B + A) as per Fig 2.b
    
    // Part 1: Bottom Plate A (Rotated to expose serpentine upwards)
    translate([0, 0, 0]) {
        rotate([180, 0, 0]) translate([0, 0, -plate_t]) color("Ivory") Plate_A();
        Draw_Label("Part 1: Plate_A (Bottom)", plate_t/2);
    }
    
    // Part 2: Gasket 1
    translate([0, 0, plate_t]) {
        Gasket_Full();
        Draw_Label("Part 2: Gasket 1", gasket_t/2);
    }
    
    // Part 3: Gasket 2 (Holds the membrane)
    translate([0, 0, plate_t + gasket_t]) {
        Gasket_Full();
        Draw_Label("Part 3: Gasket 2", gasket_t/2);
    }
    
    // Part 4: Plate B (Middle)
    translate([0, 0, plate_t + 2*gasket_t]) {
        color("WhiteSmoke") Plate_B();
        Draw_Label("Part 4: Plate_B (Middle)", plate_t/2);
    }
    
    // Part 5: Gasket 3
    translate([0, 0, 2*plate_t + 2*gasket_t]) {
        Gasket_Full();
        Draw_Label("Part 5: Gasket 3", gasket_t/2);
    }
    
    // Part 6: Top Plate A (Standard orientation)
    translate([0, 0, 2*plate_t + 3*gasket_t]) {
        color("Ivory") Plate_A();
        Draw_Label("Part 6: Plate_A (Top)", plate_t/2);
    }
    
    // ---- Spatial Dimensions Annotations corresponding to specific locations ----
    // 75mm plate width dimension
    Draw_Dimension([-37.5, -37.5, 0], [37.5, -37.5, 0], "75 mm");
    // 6mm plate thickness dimension
    Draw_Dimension([-37.5, 37.5, 0], [-37.5, 37.5, 6], "6 mm");
    // 95mm total length with tubes dimension (On Plate_B)
    Draw_Dimension([-47.5, 0, plate_t + 2*gasket_t + plate_t/2], [47.5, 0, plate_t + 2*gasket_t + plate_t/2], "95 mm");
    // 3.0mm channel / tube dimension
    Draw_Dimension([-15, 15, 2*plate_t + 3*gasket_t + plate_t + tube_l], [-11, 15, 2*plate_t + 3*gasket_t + plate_t + tube_l], "3.0 mm");
    // 0.5mm Reference electrode hole dimension
    Draw_Dimension([-20, 10, plate_t + 2*gasket_t], [-20, 10, plate_t + 2*gasket_t + 6], "0.5 mm");
}

// Compliance: SOP-Section-2.2
module Reactor_Fig9_Assembly() {
    // Layout for Electrochemical Characterization (F + E + F analog) as per Fig 9
    
    // Part 1: Bottom Plate F
    translate([0, 0, 0]) {
        rotate([180, 0, 0]) translate([0, 0, -plate_t]) color("Silver") Plate_F();
        Draw_Label("Part 1: Plate_F (Bottom)", plate_t/2);
    }
    
    // Part 2: Gasket + Cathode
    translate([0, 0, plate_t]) {
        Gasket_Full();
        Draw_Label("Part 2: Gasket + Cathode", gasket_t/2);
    }
    
    // Part 3: Middle Plate E
    translate([0, 0, plate_t + gasket_t]) {
        color("Gainsboro") Plate_E();
        Draw_Label("Part 3: Plate_E (Middle)", plate_t/2);
    }
    
    // Part 4: Membrane (Thin visual separator)
    translate([0, 0, 2*plate_t + gasket_t]) {
        color("MediumSeaGreen") cube([plate_l-5, plate_w-5, 0.5], center=true);
        Draw_Label("Part 4: Membrane", 0.25);
    }
    
    // Part 5: Gasket (Square cutout variation modeled natively here as identical bounds)
    translate([0, 0, 2*plate_t + gasket_t + 0.5]) {
        Gasket_Full();
        Draw_Label("Part 5: Rubber Gasket", gasket_t/2);
    }
    
    // Part 6: Gasket + Anode
    translate([0, 0, 2*plate_t + 2*gasket_t + 0.5]) {
        Gasket_Full();
        Draw_Label("Part 6: Gasket + Anode", gasket_t/2);
    }
    
    // Part 7: Top Plate F
    translate([0, 0, 2*plate_t + 3*gasket_t + 0.5]) {
        color("Silver") Plate_F();
        Draw_Label("Part 7: Plate_F (Top)", plate_t/2);
    }
}

// =====================================================================
// Decoupled Main Invocation
// =====================================================================

// Compliance: SOP-Section-2.2
module Assembly_All() {
    union() {
        // Instantiate the Gas/Liquid Phase Reactor (Fig 2.b)
        translate([-100, 0, 0]) Reactor_Fig2b_Assembly();
        
        // Instantiate the Complete Commercial Electrolyzer Analog (Fig 9)
        translate([100, 0, 0]) Reactor_Fig9_Assembly();
        
        // Header Text
        translate([0, 80, 0]) 
            color(text_clr) 
            text("Left: Flow Cell (Fig 2.b) | Right: Electrolyzer Analog (Fig 9)", size=6, halign="center");
    }
}

// Render the final assembly
Assembly_All();