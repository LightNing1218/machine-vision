// ============================================================================
// Global Parameters (参数化定义)
// ============================================================================
plate_length = 75;         // Base plate length (mm)
plate_width = 75;          // Base plate width (mm)
plate_thickness = 6;       // Base plate thickness (mm)
total_length_hex = 95;     // Total length with tubes for Plate B/D/E (mm)

channel_depth = 2;         // Depth of flow channels (mm)
channel_width = 3;         // Width of flow channels (mm)
tube_inner_dia = 3;        // Inlet/Outlet inner diameter (mm)
tube_outer_dia = 5.5;      // Tube fitting outer diameter (mm)
tube_height = 10;          // Tube protrusion length (mm)

hex_radius = 20;           // Hexagonal center cutout radius (mm)
ref_hole_dia = 0.5;        // Reference electrode hole diameter (mm)
screw_hole_dia = 3.2;      // M3 screw holes (mm)

gasket_thickness = 1.5;    // Rubber gasket thickness (mm)
membrane_thickness = 0.5;  // Membrane thickness (mm)
layer_spacing = 20;        // Spacing for expanded assembly view (mm)

// ============================================================================
// Helper Modules (辅助工具模块)
// ============================================================================

// Compliance: SOP-Section-1.1
// Module: 3D Text Annotation
module draw_annotation(text_str, size=3, thickness=1) {
    color("red")
    linear_extrude(height = thickness)
    text(text_str, size=size, font="Arial:style=Bold", halign="left", valign="center");
}

// ============================================================================
// Component Modules (完全模块化物理部件)
// ============================================================================

// Compliance: SOP-Section-2.1
// Module: Plate_A (Serpentine flow field, Top/Bottom inlet)
module plate_A() {
    color("Silver", 0.9)
    difference() {
        // Main body
        translate([-plate_length/2, -plate_width/2, 0])
            cube([plate_length, plate_width, plate_thickness]);
        
        // Serpentine flow channel (Simplified non-loop geometry for static analysis)
        translate([-15, -15, plate_thickness - channel_depth])
            cube([30, channel_width, channel_depth+1]);
        translate([-15, -15, plate_thickness - channel_depth])
            cube([channel_width, 30, channel_depth+1]);
        translate([-15, 15 - channel_width, plate_thickness - channel_depth])
            cube([30, channel_width, channel_depth+1]);
        translate([15 - channel_width, -15, plate_thickness - channel_depth])
            cube([channel_width, 30, channel_depth+1]);
            
        // Fluid holes
        translate([-10, -10, -1]) cylinder(d=tube_inner_dia, h=plate_thickness+2, $fn=20);
        translate([10, 10, -1]) cylinder(d=tube_inner_dia, h=plate_thickness+2, $fn=20);
    }
    
    // Inlet/Outlet Tubes on top surface
    color("Silver", 0.9) {
        translate([-10, -10, plate_thickness])
            difference() {
                cylinder(d=tube_outer_dia, h=tube_height, $fn=30);
                translate([0,0,-1]) cylinder(d=tube_inner_dia, h=tube_height+2, $fn=20);
            }
        translate([10, 10, plate_thickness])
            difference() {
                cylinder(d=tube_outer_dia, h=tube_height, $fn=30);
                translate([0,0,-1]) cylinder(d=tube_inner_dia, h=tube_height+2, $fn=20);
            }
    }
    
    // Physical Dimensions Annotation
    translate([plate_length/2 + 2, 0, plate_thickness/2]) draw_annotation("75mm", 4);
    translate([0, plate_width/2 + 2, plate_thickness/2]) draw_annotation("75mm", 4);
    translate([-plate_length/2 - 15, -plate_width/2, plate_thickness/2]) draw_annotation("6mm", 3);
    translate([-10, -10, plate_thickness + tube_height + 2]) draw_annotation("3.0mm (ID)", 2);
}

// Compliance: SOP-Section-2.2
// Module: Plate_B (Hexagonal center, Side inlets, Ref electrode hole)
module plate_B() {
    color("Beige", 0.9)
    difference() {
        // Main body
        translate([-plate_length/2, -plate_width/2, 0])
            cube([plate_length, plate_width, plate_thickness]);
        // Center Hexagon Cutout
        translate([0, 0, -1])
            cylinder(r=hex_radius, h=plate_thickness+2, $fn=6);
        // Side inlet holes passing through to hex
        translate([-50, 0, plate_thickness/2]) rotate([0, 90, 0])
            cylinder(d=tube_inner_dia, h=100, $fn=20);
        // Reference electrode hole
        translate([-hex_radius-5, 10, -1])
            cylinder(d=ref_hole_dia, h=plate_thickness+2, $fn=10);
    }
    
    // Side Tubes (Total span = 95mm)
    color("Beige", 0.9) {
        translate([-total_length_hex/2, 0, plate_thickness/2]) rotate([0, 90, 0])
            difference() {
                cylinder(d=tube_outer_dia, h=tube_height, $fn=30);
                translate([0,0,-1]) cylinder(d=tube_inner_dia, h=tube_height+2, $fn=20);
            }
        translate([plate_length/2, 0, plate_thickness/2]) rotate([0, 90, 0])
            difference() {
                cylinder(d=tube_outer_dia, h=tube_height, $fn=30);
                translate([0,0,-1]) cylinder(d=tube_inner_dia, h=tube_height+2, $fn=20);
            }
    }
    
    // Physical Dimensions Annotation
    translate([0, -plate_width/2 - 10, plate_thickness/2]) draw_annotation("95mm (Total Length)", 3);
    translate([-hex_radius-15, 15, plate_thickness]) draw_annotation("0.5mm Ref Hole", 2);
}

// Compliance: SOP-Section-2.3
// Module: Gasket (Square flat sheet with center cutouts)
module rubber_gasket(cutout_type="square") {
    color("DarkSlateGray", 0.95)
    difference() {
        translate([-plate_length/2, -plate_width/2, 0])
            cube([plate_length, plate_width, gasket_thickness]);
        
        if (cutout_type == "square") {
            translate([-15, -15, -1]) cube([30, 30, gasket_thickness+2]);
        }
        if (cutout_type == "hex") {
            translate([0, 0, -1]) cylinder(r=hex_radius, h=gasket_thickness+2, $fn=6);
        }
    }
}

// Compliance: SOP-Section-2.4
// Module: Membrane
module membrane_layer() {
    color("White", 0.7)
    translate([-25, -25, 0])
        cube([50, 50, membrane_thickness]);
}

// Compliance: SOP-Section-2.5
// Module: Plate_E (Like D/B but with 8 screw holes)
module plate_E() {
    color("LightBlue", 0.9)
    difference() {
        plate_B();
        // 8 Perimeter screw holes (M3 -> 3.2mm)
        translate([30, 30, -1]) cylinder(d=screw_hole_dia, h=20, $fn=15);
        translate([30, -30, -1]) cylinder(d=screw_hole_dia, h=20, $fn=15);
        translate([-30, 30, -1]) cylinder(d=screw_hole_dia, h=20, $fn=15);
        translate([-30, -30, -1]) cylinder(d=screw_hole_dia, h=20, $fn=15);
        translate([30, 0, -1]) cylinder(d=screw_hole_dia, h=20, $fn=15);
        translate([-30, 0, -1]) cylinder(d=screw_hole_dia, h=20, $fn=15);
        translate([0, 30, -1]) cylinder(d=screw_hole_dia, h=20, $fn=15);
        translate([0, -30, -1]) cylinder(d=screw_hole_dia, h=20, $fn=15);
    }
}

// Compliance: SOP-Section-2.6
// Module: Plate_F (Like A but with 8 screw holes)
module plate_F() {
    color("LightGrey", 0.9)
    difference() {
        plate_A();
        // 8 Perimeter screw holes (M3 -> 3.2mm)
        translate([30, 30, -1]) cylinder(d=screw_hole_dia, h=20, $fn=15);
        translate([30, -30, -1]) cylinder(d=screw_hole_dia, h=20, $fn=15);
        translate([-30, 30, -1]) cylinder(d=screw_hole_dia, h=20, $fn=15);
        translate([-30, -30, -1]) cylinder(d=screw_hole_dia, h=20, $fn=15);
        translate([30, 0, -1]) cylinder(d=screw_hole_dia, h=20, $fn=15);
        translate([-30, 0, -1]) cylinder(d=screw_hole_dia, h=20, $fn=15);
        translate([0, 30, -1]) cylinder(d=screw_hole_dia, h=20, $fn=15);
        translate([0, -30, -1]) cylinder(d=screw_hole_dia, h=20, $fn=15);
    }
}


// ============================================================================
// Decoupled Assembly (解耦调用与组装)
// ============================================================================

// Compliance: SOP-Section-3.1
// Assembly 1: Basic Flow Cell (Ref: Fig 2.b)
module Reactor1_Basic_FlowCell() {
    translate([0, 0, 0]) {
        translate([-60, 0, 0]) draw_annotation("Part 1: Plate_A (Bottom)", 3);
        plate_A();
    }
    
    translate([0, 0, layer_spacing * 1]) {
        translate([-60, 0, 0]) draw_annotation("Part 2: Gasket 1", 3);
        rubber_gasket("square");
    }
    
    translate([0, 0, layer_spacing * 2]) {
        translate([-60, 0, 0]) draw_annotation("Part 3: Plate_B", 3);
        plate_B();
    }
    
    translate([0, 0, layer_spacing * 3]) {
        translate([-60, 0, 0]) draw_annotation("Part 4: Gasket 2", 3);
        rubber_gasket("hex");
    }
    
    translate([0, 0, layer_spacing * 4]) {
        translate([-60, 0, 0]) draw_annotation("Part 5: Plate_A (Top)", 3);
        // Flip top plate to face inwards
        translate([0, 0, plate_thickness]) rotate([180, 0, 0]) plate_A();
    }
    
    translate([0, -60, layer_spacing*4.5]) 
        draw_annotation("== Reactor 1: Basic Flow Cell (Fig 2.b) ==", 5);
}

// Compliance: SOP-Section-3.2
// Assembly 2: Electrolyzer Layout (Ref: Fig 9)
module Reactor2_Electrolyzer() {
    translate([0, 0, 0]) {
        translate([-60, 0, 0]) draw_annotation("Part 7: Plate_E (Anode side)", 3);
        plate_E();
    }
    
    translate([0, 0, layer_spacing * 1]) {
        translate([-60, 0, 0]) draw_annotation("Part 6: Gasket + Anode", 3);
        rubber_gasket("square");
    }
    
    translate([0, 0, layer_spacing * 2]) {
        translate([-60, 0, 0]) draw_annotation("Part 5: Gasket (Square cutout)", 3);
        rubber_gasket("square");
    }
    
    translate([0, 0, layer_spacing * 2.5]) {
        translate([-60, 0, 0]) draw_annotation("Part 4: Membrane", 3);
        membrane_layer();
    }
    
    translate([0, 0, layer_spacing * 3]) {
        translate([-60, 0, 0]) draw_annotation("Part 3: Plate_E", 3);
        plate_E();
    }
    
    translate([0, 0, layer_spacing * 4]) {
        translate([-60, 0, 0]) draw_annotation("Part 2: Gasket + Cathode", 3);
        rubber_gasket("square");
    }
    
    translate([0, 0, layer_spacing * 5]) {
        translate([-60, 0, 0]) draw_annotation("Part 1: Plate_F (Top)", 3);
        translate([0, 0, plate_thickness]) rotate([180, 0, 0]) plate_F();
    }
    
    translate([0, -60, layer_spacing*5.5]) 
        draw_annotation("== Reactor 2: Electrolyzer Layout (Fig 9) ==", 5);
}

// ============================================================================
// Final Instantiation (最终实例组合调用)
// ============================================================================

union() {
    // Generate Reactor 1 on the Left
    translate([-100, 0, 0]) Reactor1_Basic_FlowCell();
    
    // Generate Reactor 2 on the Right
    translate([100, 0, 0]) Reactor2_Electrolyzer();
}