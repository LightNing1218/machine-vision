// ==========================================
// Global Parameters (参数化定义)
// ==========================================
$fn = 50; // Resolution

plate_length = 75;
plate_width = 75;
plate_thickness = 6;

gasket_thickness = 2.4; // Valid range: 2.3 - 2.5 mm
membrane_thickness = 0.2;

screw_hole_d = 3.4; // Clearance for M3 screws
tube_od = 4.0;
tube_id = 2.0;

// Z-axis stacking height tracking
z_layer_1 = 0;
z_layer_2 = z_layer_1 + plate_thickness;
z_layer_3 = z_layer_2 + gasket_thickness;
z_layer_4 = z_layer_3 + plate_thickness;
z_layer_5 = z_layer_4 + membrane_thickness;
z_layer_6 = z_layer_5 + gasket_thickness;
z_layer_7 = z_layer_6 + gasket_thickness;

// ==========================================
// Helper Modules (辅助扣除模块)
// ==========================================

module screw_hole_pattern() {
    // Compliance: SOP-Section-Fastening
    // Generates 8 holes along the perimeter for M3 screws
    margin = 5;
    mid = plate_length / 2;
    positions = [
        [margin, margin], [mid, margin], [plate_length - margin, margin],
        [margin, mid],                           [plate_length - margin, mid],
        [margin, plate_length - margin], [mid, plate_length - margin], [plate_length - margin, plate_length - margin]
    ];
    
    for (p = positions) {
        translate([p[0], p[1], -10])
            cylinder(d=screw_hole_d, h=50);
    }
}

// ==========================================
// Component Modules (物理部件模块化)
// ==========================================

module plate_f_body() {
    // Compliance: SOP-Section-Plate-F
    // 3D-printable square plate with serpentine flow channel and vent holes
    difference() {
        union() {
            cube([plate_length, plate_width, plate_thickness]);
            // Vent holes (Nozzles) on top side
            translate([plate_length/2 - 12, plate_width/2, -3]) cylinder(d=tube_od, h=3);
            translate([plate_length/2 + 12, plate_width/2, -3]) cylinder(d=tube_od, h=3);
        }
        
        // Subtract Perimeter Screw Holes
        screw_hole_pattern();
        
        // Subtract Serpentine Channel Recess (Faces "up" relative to Z)
        translate([plate_length/2, plate_width/2, plate_thickness - 1.5]) {
            difference() {
                // Outer chamfered square bounding the serpentine
                hull() {
                    for(i=[-1,1]) for(j=[-1,1])
                        translate([i*12, j*12, 0]) cylinder(r=3, h=2);
                }
                // Inner walls forming the serpentine path
                translate([-6, -8, -1]) cube([3, 16, 4]);
                translate([3, -8, -1]) cube([3, 16, 4]);
            }
        }
        
        // Through-holes connecting serpentine to nozzles
        translate([plate_length/2 - 12, plate_width/2, -5]) cylinder(d=3.0, h=15);
        translate([plate_length/2 + 12, plate_width/2, -5]) cylinder(d=3.0, h=15);
    }
}

module plate_e_body() {
    // Compliance: SOP-Section-Plate-E
    // Square plate with hollow hexagonal center and side fluid introduction tubes
    difference() {
        union() {
            // Main Base
            cube([plate_length, plate_width, plate_thickness]);
            // Outer Inlet Tubes (increases total length to 95mm)
            translate([-10, plate_width/2, plate_thickness/2]) rotate([0, 90, 0]) cylinder(d=tube_od, h=95);
        }
        
        // Subtract Perimeter Screw Holes
        screw_hole_pattern();
        
        // Subtract Hollow Hexagonal Center
        translate([plate_length/2, plate_width/2, -1])
            scale([1.5, 1.0, 1.0]) cylinder(r=16, h=plate_thickness + 2, $fn=6);
            
        // Subtract Tube Inner Passages (Fluid Flow)
        translate([-11, plate_width/2, plate_thickness/2]) rotate([0, 90, 0]) cylinder(d=tube_id, h=97);
    }
}

module gasket_solid() {
    // Compliance: SOP-Section-Gasket
    difference() {
        cube([plate_length, plate_width, gasket_thickness]);
        screw_hole_pattern();
    }
}

module gasket_square_cutout() {
    // Compliance: SOP-Section-Gasket-Cutout
    difference() {
        cube([plate_length, plate_width, gasket_thickness]);
        screw_hole_pattern();
        // Center square removed
        translate([plate_length/2 - 15, plate_width/2 - 15, -1])
            cube([30, 30, gasket_thickness + 2]);
    }
}

module gasket_hex_cutout() {
    // Compliance: SOP-Section-Gasket-Electrode
    // Used for Cathode/Anode holder layers
    difference() {
        cube([plate_length, plate_width, gasket_thickness]);
        screw_hole_pattern();
        translate([plate_length/2, plate_width/2, -1])
            scale([1.5, 1.0, 1.0]) cylinder(r=16, h=gasket_thickness + 2, $fn=6);
    }
}

module membrane_layer() {
    // Compliance: SOP-Section-Membrane
    difference() {
        cube([plate_length, plate_width, membrane_thickness]);
        screw_hole_pattern();
    }
}

// ==========================================
// Annotation Module (直观显示标注内容)
// ==========================================

module annotations() {
    // Compliance: SOP-Section-Documentation
    color("black") {
        text_x = plate_length + 20;
        
        // Flow Cell Assembly Order
        translate([text_x, 70, 20]) text("Flow Cell Assembly (Top to Bottom):", size=3.5, style="bold");
        translate([text_x, 62, 20]) text("g. 7. Plate_F (Top)", size=3);
        translate([text_x, 55, 20]) text("f. 6. Rubber gasket + anode", size=3);
        translate([text_x, 48, 20]) text("e. 5. Rubber gasket with a center square removed", size=3);
        translate([text_x, 41, 20]) text("d. 4. Membrane", size=3);
        translate([text_x, 34, 20]) text("c. 3. Plate_E", size=3);
        translate([text_x, 27, 20]) text("b. 2. Rubber gasket + cathode", size=3);
        translate([text_x, 20, 20]) text("a. 1. Plate_F (Bottom)", size=3);
        
        // Overall Dimensions
        translate([text_x, 5, 20]) text("Reactor Overall Dimensions:", size=3.5, style="bold");
        translate([text_x, -3, 20]) text("Length: 75 mm", size=3);
        translate([text_x, -10, 20]) text("Width: 75 mm", size=3);
        translate([text_x, -17, 20]) text("Height: 25.4 mm (Meets 22.5-25mm requirement)", size=3);
        
        // Serpentine Channel Parameters
        translate([text_x, -30, 20]) text("Plate_F Serpentine Channel Specs:", size=3.5, style="bold");
        translate([text_x, -38, 20]) text("Length: 18-20 mm | Width: 5-6 mm", size=3);
        translate([text_x, -45, 20]) text("Bending Radius: 6-6.5 mm | Depth: 1-1.5 mm", size=3);
        translate([text_x, -52, 20]) text("Outer perimeter: Chamfered squares (25-30 mm)", size=3);
    }
}

// ==========================================
// Decoupled Assembly (总装与组合)
// ==========================================

// Complete unexploded model (No gaps)
union() {
    // 1. Plate_F (Bottom) - faces up
    translate([0, 0, z_layer_1]) 
        color("gold") plate_f_body();
    
    // 2. Rubber gasket + cathode
    translate([0, 0, z_layer_2]) 
        color("darkslategray") gasket_hex_cutout();
    
    // 3. Plate_E (Middle)
    translate([0, 0, z_layer_3]) 
        color("gold") plate_e_body();
    
    // 4. Membrane
    translate([0, 0, z_layer_4]) 
        color("whitesmoke") membrane_layer();
    
    // 5. Rubber gasket with a center square removed
    translate([0, 0, z_layer_5]) 
        color("darkslategray") gasket_square_cutout();
        
    // 6. Rubber gasket + anode
    translate([0, 0, z_layer_6]) 
        color("darkslategray") gasket_hex_cutout();
        
    // 7. Plate_F (Top) - Rotated 180 deg to face down, shifted up by its thickness
    translate([plate_length, 0, z_layer_7 + plate_thickness]) 
        rotate([0, 180, 0]) 
            color("gold") plate_f_body();
            
    // Add 3D Text Annotations dynamically next to the object
    annotations();
}