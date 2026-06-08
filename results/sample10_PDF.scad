// ==============================================================================
// Global Parameters (参数化定义)
// ==============================================================================
// Prototype 1 (P1) Parameters - based on Fig 2A
p1_height = 217.6;          // Overall height
p1_width = 100.0;           // Approximated width for realistic proportion
p1_total_thick = 56.0;      // Total assembly thickness
p1_gap = 24.0;              // Interelectrode gap (inner thickness)
p1_port_dist = 50.0;        // Distance between fluid ports
p1_t_outer = (p1_total_thick - p1_gap) / 2; // Outer plate thickness (16mm)
p1_t_inner = p1_gap / 2;    // Inner frame thickness (12mm)

// Prototype 2 (P2) Parameters - based on Fig 2B
p2_size = 80.0;             // Square dimension 
p2_total_thick = 58.2;      // Total assembly thickness
p2_gap = 24.0;              // Interelectrode gap
p2_dim_51_5 = 51.5;         // Inner chamber/port spacing dimension shown in paper
p2_dim_22_2 = 22.2;         // Specific part dimension shown in Fig 2B
p2_t_outer = (p2_total_thick - p2_gap) / 2; // Outer plate thickness (17.1mm)
p2_t_inner = p2_gap / 2;    // Inner frame thickness (12mm)

// Membrane/Electrode general parameter
membrane_thick = 1.0;

// ==============================================================================
// Helper Modules
// ==============================================================================
// Compliance: SOP-Section-1.1 (Standardized Text Annotation)
module label_text(text_str) {
    color("black")
    rotate([90, 0, 0])
    linear_extrude(1.5)
    text(text_str, size=4.5, valign="center", halign="left");
}

// Compliance: SOP-Section-1.2 (Standardized Dimension Line)
module dimension_line(length, rot=[0,0,0]) {
    color("red")
    rotate(rot)
    cylinder(h=length, r=0.5, $fn=10, center=true);
}

// ==============================================================================
// Prototype 1 Modules (Strict Modularity)
// ==============================================================================
// Compliance: SOP-Section-2.1
module p1_part1_left_plate() {
    color("LightGray", 0.9)
    cube([p1_width, p1_t_outer, p1_height], center=true);
    // Inlet/Outlet ports
    translate([0, -p1_t_outer/2 - 5, p1_port_dist/2]) rotate([90, 0, 0]) cylinder(h=10, r=5, $fn=30, center=true);
    translate([0, -p1_t_outer/2 - 5, -p1_port_dist/2]) rotate([90, 0, 0]) cylinder(h=10, r=5, $fn=30, center=true);
}

// Compliance: SOP-Section-2.2
module p1_part2_left_inner_frame() {
    color("SlateGray", 0.9)
    difference() {
        cube([p1_width, p1_t_inner, p1_height], center=true);
        // Rhomboid/internal volume approximation
        cube([p1_width-30, p1_t_inner+2, p1_height-40], center=true);
    }
}

// Compliance: SOP-Section-2.3
module p1_part3_membrane_gde() {
    color("Gold", 0.9)
    cube([p1_width-28, membrane_thick, p1_height-38], center=true);
}

// Compliance: SOP-Section-2.4
module p1_part4_right_inner_frame() {
    color("SlateGray", 0.9)
    difference() {
        cube([p1_width, p1_t_inner, p1_height], center=true);
        cube([p1_width-30, p1_t_inner+2, p1_height-40], center=true);
    }
}

// Compliance: SOP-Section-2.5
module p1_part5_right_plate() {
    color("LightGray", 0.9)
    cube([p1_width, p1_t_outer, p1_height], center=true);
}

// Compliance: SOP-Section-2.6 (Annotations for P1)
module p1_annotations() {
    // 217.6mm Dimension
    translate([p1_width/2 + 10, 0, 0]) dimension_line(p1_height);
    translate([p1_width/2 + 15, 0, 0]) label_text("217.6 mm");
    
    // 56mm Dimension
    translate([p1_width/2 + 30, 0, p1_height/2 + 5]) dimension_line(p1_total_thick, [90,0,0]);
    translate([p1_width/2 + 25, 0, p1_height/2 + 10]) label_text("56 mm");
    
    // 24mm Dimension
    translate([p1_width/2 + 30, 0, p1_height/2 - 10]) dimension_line(p1_gap, [90,0,0]);
    translate([p1_width/2 + 25, 0, p1_height/2 - 5]) label_text("24 mm");
    
    // 50mm Dimension
    translate([-p1_width/2 - 15, -p1_t_outer, 0]) dimension_line(p1_port_dist);
    translate([-p1_width/2 - 35, -p1_t_outer, 0]) label_text("50 mm");

    // Part Labels (Assembly Order)
    y_start = -p1_total_thick/2;
    translate([-p1_width/2 - 35, y_start + p1_t_outer/2, p1_height/2 - 20]) label_text("Part1 (Outer Plate)");
    translate([-p1_width/2 - 35, y_start + p1_t_outer + p1_t_inner/2, p1_height/2 - 30]) label_text("Part2 (Inner Frame)");
    translate([-p1_width/2 - 35, 0, p1_height/2 - 40]) label_text("Part3 (Membrane/GDE)");
    translate([-p1_width/2 - 35, y_start + p1_t_outer + p1_t_inner*1.5, p1_height/2 - 50]) label_text("Part4 (Inner Frame)");
    translate([-p1_width/2 - 35, y_start + p1_t_outer*1.5 + p1_t_inner*2, p1_height/2 - 60]) label_text("Part5 (Outer Plate)");
    
    // Title
    translate([-20, -50, p1_height/2 + 25]) label_text("Prototype 1 (Fig 2A)");
}

// ==============================================================================
// Prototype 2 Modules (Strict Modularity)
// ==============================================================================
// Compliance: SOP-Section-3.1
module p2_part1_left_plate() {
    color("LightGray", 0.9)
    cube([p2_size, p2_t_outer, p2_size], center=true);
}

// Compliance: SOP-Section-3.2
module p2_part2_left_inner_frame() {
    color("SteelBlue", 0.9)
    difference() {
        cube([p2_size, p2_t_inner, p2_size], center=true);
        rotate([90, 0, 0]) cylinder(h=p2_t_inner+2, r=p2_size*0.35, $fn=50, center=true);
    }
    // Top Port
    translate([0, 0, p2_size/2 + 5]) cylinder(h=10, r=4, $fn=30, center=true);
}

// Compliance: SOP-Section-3.3
module p2_part3_membrane_gde() {
    color("Gold", 0.9)
    cube([p2_size-10, membrane_thick, p2_size-10], center=true);
}

// Compliance: SOP-Section-3.4
module p2_part4_right_inner_frame() {
    color("SteelBlue", 0.9)
    difference() {
        cube([p2_size, p2_t_inner, p2_size], center=true);
        rotate([90, 0, 0]) cylinder(h=p2_t_inner+2, r=p2_size*0.35, $fn=50, center=true);
    }
    // Top Port
    translate([15, 0, p2_size/2 + 5]) cylinder(h=10, r=4, $fn=30, center=true);
}

// Compliance: SOP-Section-3.5
module p2_part5_right_plate() {
    color("LightGray", 0.9)
    cube([p2_size, p2_t_outer, p2_size], center=true);
}

// Compliance: SOP-Section-3.6 (Annotations for P2)
module p2_annotations() {
    // 58.2mm Dimension
    translate([p2_size/2 + 25, 0, -p2_size/2 - 10]) dimension_line(p2_total_thick, [90,0,0]);
    translate([p2_size/2 + 10, 0, -p2_size/2 - 20]) label_text("58.2 mm");
    
    // 24mm Dimension (Inner gap)
    translate([p2_size/2 + 25, 0, p2_size/2 + 15]) dimension_line(p2_gap, [90,0,0]);
    translate([p2_size/2 + 20, 0, p2_size/2 + 25]) label_text("24 mm");
    
    // 22.2mm Dimension (Specific block width)
    translate([p2_size/2 + 25, p2_t_outer/2, p2_size/2 + 5]) dimension_line(p2_dim_22_2, [90,0,0]);
    translate([p2_size/2 + 20, p2_t_outer/2, p2_size/2 + 12]) label_text("22.2 mm");

    // 51.5mm Dimension
    translate([-p2_size/2 - 10, -p2_total_thick/2, 0]) dimension_line(p2_dim_51_5);
    translate([-p2_size/2 - 35, -p2_total_thick/2, 0]) label_text("51.5 mm");

    // Part Labels (Assembly Order)
    y_start = -p2_total_thick/2;
    translate([p2_size/2 + 10, y_start + p2_t_outer/2, p2_size/2 - 10]) label_text("Part1 (Outer)");
    translate([p2_size/2 + 10, y_start + p2_t_outer + p2_t_inner/2, p2_size/2 - 20]) label_text("Part2 (Inner)");
    translate([p2_size/2 + 10, 0, p2_size/2 - 30]) label_text("Part3 (Membrane)");
    translate([p2_size/2 + 10, y_start + p2_t_outer + p2_t_inner*1.5, p2_size/2 - 40]) label_text("Part4 (Inner)");
    translate([p2_size/2 + 10, y_start + p2_t_outer*1.5 + p2_t_inner*2, p2_size/2 - 50]) label_text("Part5 (Outer)");
    
    // Title
    translate([-20, -40, p2_size/2 + 30]) label_text("Prototype 2 (Fig 2B)");
}


// ==============================================================================
// Decoupled Assembly (解耦调用组合)
// ==============================================================================

// Compile Prototype 1
module build_prototype_1() {
    y_start = -p1_total_thick / 2;
    
    union() {
        translate([0, y_start + p1_t_outer/2, 0]) p1_part1_left_plate();
        translate([0, y_start + p1_t_outer + p1_t_inner/2, 0]) p1_part2_left_inner_frame();
        translate([0, 0, 0]) p1_part3_membrane_gde();
        translate([0, y_start + p1_t_outer + p1_t_inner*1.5, 0]) p1_part4_right_inner_frame();
        translate([0, y_start + p1_t_outer*1.5 + p1_t_inner*2, 0]) p1_part5_right_plate();
        
        p1_annotations();
    }
}

// Compile Prototype 2
module build_prototype_2() {
    y_start = -p2_total_thick / 2;
    
    union() {
        translate([0, y_start + p2_t_outer/2, 0]) p2_part1_left_plate();
        translate([0, y_start + p2_t_outer + p2_t_inner/2, 0]) p2_part2_left_inner_frame();
        translate([0, 0, 0]) p2_part3_membrane_gde();
        translate([0, y_start + p2_t_outer + p2_t_inner*1.5, 0]) p2_part4_right_inner_frame();
        translate([0, y_start + p2_t_outer*1.5 + p2_t_inner*2, 0]) p2_part5_right_plate();
        
        p2_annotations();
    }
}

// Render Both Reactors side-by-side in the scene
union() {
    translate([-120, 0, 0]) build_prototype_1();
    translate([120, 0, 0]) build_prototype_2();
}