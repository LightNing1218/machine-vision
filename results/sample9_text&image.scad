// ==========================================
// Global Parameters (参数化定义)
// ==========================================
// Dimensions based on Figure 2 (in mm)
reactor_width = 110;                 // Estimated from aspect ratio
reactor_height = 260;                // Derived from 217.6 port distance + margins
total_thickness = 56;                // Explicit from Fig 2
inner_thickness = 24;                // Explicit from Fig 2

// Calculated thicknesses
outer_plate_thickness = (total_thickness - inner_thickness) / 2; // 16 mm
spacer_thickness = inner_thickness / 2;                          // 12 mm
membrane_thickness = 1;              // Visualization thickness for PEM

// Components Dimensions
electrode_diameter = 50;             // Explicit from Fig 2
port_distance = 217.6;               // Explicit from Fig 2
port_diameter = 12;                  // Estimated tube diameter
bolt_hole_diameter = 6;              // Bolt channel diameter

// Inner Rhomboid/Hexagonal Flow Cavity Parameters
rhomboid_width = 70;
rhomboid_height = 180;
chamfer = 20;

$fn = 60; // Curve resolution

// ==========================================
// Strict Modularity (完全模块化)
// ==========================================

// Compliance: SOP-Section-2.1 - Helper module for bolt hole arrays
module bolt_pattern() {
    hole_dist_x = reactor_width/2 - 10;
    hole_dist_y = reactor_height/2 - 10;
    for(x = [-hole_dist_x, hole_dist_x]) {
        for(y = [-hole_dist_y, 0, hole_dist_y]) {
            translate([x, y, -50]) 
                cylinder(h=100, d=bolt_hole_diameter);
        }
    }
}

// Compliance: SOP-Section-2.2 - Helper module for inner flow cavity
module rhomboid_profile() {
    polygon(points=[
        [-rhomboid_width/2, rhomboid_height/2 - chamfer],
        [-rhomboid_width/2 + chamfer, rhomboid_height/2],
        [rhomboid_width/2 - chamfer, rhomboid_height/2],
        [rhomboid_width/2, rhomboid_height/2 - chamfer],
        [rhomboid_width/2, -rhomboid_height/2 + chamfer],
        [rhomboid_width/2 - chamfer, -rhomboid_height/2],
        [-rhomboid_width/2 + chamfer, -rhomboid_height/2],
        [-rhomboid_width/2, -rhomboid_height/2 + chamfer]
    ]);
}

// Compliance: SOP-Section-2.3 - Part 1 & Part 5: Outer Plates
module outer_plate() {
    difference() {
        translate([-reactor_width/2, -reactor_height/2, 0])
            cube([reactor_width, reactor_height, outer_plate_thickness]);
        
        bolt_pattern();
        
        // Central hole for electrode access
        translate([0, 0, -1]) 
            cylinder(h=outer_plate_thickness+2, d=electrode_diameter);
            
        // Fluid inlet/outlet holes
        translate([0, port_distance/2, -1]) 
            cylinder(h=outer_plate_thickness+2, d=port_diameter);
        translate([0, -port_distance/2, -1]) 
            cylinder(h=outer_plate_thickness+2, d=port_diameter);
    }
}

// Compliance: SOP-Section-2.4 - Part 2 & Part 4: Inner Spacers/Gaskets
module spacer_plate() {
    difference() {
        translate([-reactor_width/2, -reactor_height/2, 0])
            cube([reactor_width, reactor_height, spacer_thickness]);
        
        bolt_pattern();
        
        // Elongated hexagonal internal flow cavity
        translate([0, 0, -1]) 
            linear_extrude(spacer_thickness + 2) 
                rhomboid_profile();
    }
}

// Compliance: SOP-Section-2.5 - Part 3: PEM Membrane
module membrane() {
    difference() {
        translate([-reactor_width/2, -reactor_height/2, 0])
            cube([reactor_width, reactor_height, membrane_thickness]);
        bolt_pattern();
    }
}

// Compliance: SOP-Section-2.6 - External Flow Connectors
module port_connector() {
    union() {
        cylinder(h=10, d=port_diameter+8);
        translate([0, 0, 10]) cylinder(h=15, d=port_diameter);
    }
}

// Compliance: SOP-Section-2.7 - External Electrode Cover
module electrode_cover() {
    cylinder(h=6, d=electrode_diameter + 6);
    translate([0,0,6]) cylinder(h=4, d=electrode_diameter);
}

// ==========================================
// Annotations (组件及尺寸标注)
// ==========================================

// Compliance: SOP-Section-3.1 - Helper for 3D Dimension Lines
module dim_line(p1, p2, text_str, text_rot, offset) {
    color("red") {
        hull() {
            translate(p1) sphere(0.8);
            translate(p2) sphere(0.8);
        }
        translate(p1) rotate(text_rot) cylinder(h=15, d=1.5, center=true);
        translate(p2) rotate(text_rot) cylinder(h=15, d=1.5, center=true);
        translate((p1+p2)/2 + offset)
            rotate(text_rot)
                linear_extrude(1.5) 
                    text(text_str, size=6, halign="center", valign="center");
    }
}

// Compliance: SOP-Section-3.2 - Helper for Part Name Labels
module part_label(pos, text_str) {
    color("blue") {
        translate(pos) {
            rotate([0, 0, 0])
                linear_extrude(1) 
                    text(text_str, size=5, halign="left", valign="center");
        }
        // Leader line pointing to the edge of the part
        hull() {
            translate(pos + [-1, 0, 0]) sphere(0.5);
            translate([reactor_width/2, pos[1], pos[2]]) sphere(0.5);
        }
    }
}

// Compliance: SOP-Section-3.3 - Consolidated Annotation Engine
module all_annotations() {
    z_center = 0;
    z_outer_front = total_thickness/2;
    z_outer_back = -total_thickness/2;
    z_inner_front = inner_thickness/2;
    z_inner_back = -inner_thickness/2;

    // --- Dimension Annotations (Based on Fig 2) ---
    
    // Total Thickness: 56 mm
    dim_line(
        [0, reactor_height/2 + 15, z_outer_front], 
        [0, reactor_height/2 + 15, z_outer_back], 
        "56 mm", [90, 0, 90], [0, 8, 0]
    );

    // Inner Thickness: 24 mm
    dim_line(
        [20, reactor_height/2 + 15, z_inner_front], 
        [20, reactor_height/2 + 15, z_inner_back], 
        "24 mm", [90, 0, 90], [0, 8, 0]
    );

    // Port Distance: 217.6 mm
    dim_line(
        [-reactor_width/2 - 20, port_distance/2, z_outer_front], 
        [-reactor_width/2 - 20, -port_distance/2, z_outer_front], 
        "217.6 mm", [0, 0, 90], [0, 8, 0]
    );

    // Electrode Cover Diameter: 50 mm
    dim_line(
        [-electrode_diameter/2, 0, z_outer_front + 15], 
        [electrode_diameter/2, 0, z_outer_front + 15], 
        "50 mm", [0, 0, 0], [0, 8, 0]
    );

    // --- Part Name Annotations ---
    label_x = reactor_width/2 + 15;
    
    part_label([label_x, 60, z_outer_front - outer_plate_thickness/2], "Part 1 (Outer Plate)");
    part_label([label_x, 30, z_inner_front - spacer_thickness/2], "Part 2 (Spacer Gasket)");
    part_label([label_x, 0, z_center], "Part 3 (Membrane)");
    part_label([label_x, -30, z_inner_back + spacer_thickness/2], "Part 4 (Spacer Gasket)");
    part_label([label_x, -60, z_outer_back + outer_plate_thickness/2], "Part 5 (Outer Plate)");
}

// ==========================================
// Decoupled Assembly (解耦调用与最终装配)
// ==========================================

// Compliance: SOP-Section-4.1 - Main Assembly Module
module reactor_core() {
    z_center = 0;
    
    // Part 5: Bottom/Back Outer Plate
    color("LightGray") 
        translate([0, 0, z_center - membrane_thickness/2 - spacer_thickness - outer_plate_thickness])
            outer_plate();
            
    // Part 4: Bottom/Back Spacer
    color("DarkGray") 
        translate([0, 0, z_center - membrane_thickness/2 - spacer_thickness])
            spacer_plate();
            
    // Part 3: Membrane
    color("Orange", 0.7) 
        translate([0, 0, z_center - membrane_thickness/2])
            membrane();
            
    // Part 2: Top/Front Spacer
    color("DarkGray") 
        translate([0, 0, z_center + membrane_thickness/2])
            spacer_plate();
            
    // Part 1: Top/Front Outer Plate
    #color("LightGray") 
        translate([0, 0, z_center + membrane_thickness/2 + spacer_thickness])
            outer_plate();

    // Front Add-ons (Connectors and Cover)
    z_front_face = z_center + membrane_thickness/2 + spacer_thickness + outer_plate_thickness;
    color("Silver") translate([0, 0, z_front_face]) electrode_cover();
    color("DimGray") translate([0, port_distance/2, z_front_face]) port_connector();
    color("DimGray") translate([0, -port_distance/2, z_front_face]) port_connector();

    // Back Add-ons (Connectors and Cover)
    z_back_face = z_center - membrane_thickness/2 - spacer_thickness - outer_plate_thickness;
    color("Silver") translate([0, 0, z_back_face]) rotate([180,0,0]) electrode_cover();
    color("DimGray") translate([0, port_distance/2, z_back_face]) rotate([180,0,0]) port_connector();
    color("DimGray") translate([0, -port_distance/2, z_back_face]) rotate([180,0,0]) port_connector();
}

// ------------------------------------------
// Final Execution
// ------------------------------------------
union() {
    // Render the physical geometry
    reactor_core();
    
    // Render all physical dimension markers and part tags strictly overlaid on the model
    all_annotations();
}