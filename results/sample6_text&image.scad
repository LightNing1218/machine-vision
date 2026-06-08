// =========================================================================
// Global Parameters (参数化定义)
// =========================================================================

// Reactor A (Atobe Laminar Flow) Parameters
rA_width = 30;              // Ag/ITO electrode width (3cm -> 30mm)
rA_electrode_len = 30;      // Ag/ITO electrode length (3cm -> 30mm)
rA_total_length = 80;       // Total distance/length set to 80mm (Ref 4)
rA_glass_thick = 4;         // Glass plate thickness
rA_electrode_thick = 1.5;   // Electrode thickness
rA_spacer_thick = 1.0;      // Channel/Spacer thickness
rA_channel_width = 10;      // Fluid channel width
rA_tube_dia = 3;            // Teflon tube diameter

// Reactor B (Parallel Plate Stack) Parameters
rB_width = 40;
rB_length = 50;
rB_chassis_thick = 6;
rB_electrode_thick = 2;
rB_gasket_thick = 1;

// Annotation Parameters
text_size_part = 2.5;
text_size_dim = 2.0;

// =========================================================================
// Helper Modules (辅助文本标注模块)
// =========================================================================

// Compliance: SOP-Section-1.1
module tag_label(text_str, px, py, pz, col="black") {
    translate([px, py, pz])
        color(col)
        linear_extrude(0.5)
        text(text_str, size=text_size_part, valign="center");
}

// Compliance: SOP-Section-1.2
module dim_label(text_str, px, py, pz, col="red") {
    translate([px, py, pz])
        color(col)
        linear_extrude(0.5)
        text(text_str, size=text_size_dim, valign="center");
}

// =========================================================================
// Modules for Reactor A: Atobe's Laminar Flow Reactor
// =========================================================================

// Compliance: SOP-Section-2.1
module rA_part1_glass_bottom() {
    color([0.6, 0.8, 0.9, 0.5]) 
    cube([rA_width, rA_total_length, rA_glass_thick]);
}

// Compliance: SOP-Section-2.2
module rA_part2_ag_cathode() {
    // 3cm x 3cm Ag Cathode
    color([0.8, 0.8, 0.8, 1.0])
    cube([rA_width, rA_electrode_len, rA_electrode_thick]);
}

// Compliance: SOP-Section-2.3
module rA_part3_spacer() {
    // Spacer with rectangular liquid flow path
    color([0.9, 0.9, 0.9, 0.8])
    difference() {
        cube([rA_width, rA_total_length, rA_spacer_thick]);
        // Inner flow channel
        translate([(rA_width - rA_channel_width)/2, 5, -0.1])
            cube([rA_channel_width, rA_total_length - 10, rA_spacer_thick + 0.2]);
    }
}

// Compliance: SOP-Section-2.4
module rA_part4_ito_anode() {
    // 3cm x 3cm ITO Anode (Transparentish)
    color([0.8, 0.9, 0.2, 0.6])
    cube([rA_width, rA_electrode_len, rA_electrode_thick]);
}

// Compliance: SOP-Section-2.5
module rA_part5_glass_top() {
    color([0.6, 0.8, 0.9, 0.5])
    difference() {
        cube([rA_width, rA_total_length, rA_glass_thick]);
        // Inlet 1 Hole
        translate([rA_width/2, 10, -0.1]) cylinder(h=rA_glass_thick+0.2, d=rA_tube_dia, $fn=30);
        // Inlet 2 Hole (T-junction slit area)
        translate([rA_width/2, 25, -0.1]) cylinder(h=rA_glass_thick+0.2, d=rA_tube_dia, $fn=30);
        // Outlet Hole
        translate([rA_width/2, rA_total_length-10, -0.1]) cylinder(h=rA_glass_thick+0.2, d=rA_tube_dia, $fn=30);
    }
}

// Compliance: SOP-Section-2.6
module rA_part6_tubing() {
    color([1, 1, 1, 1]) {
        translate([rA_width/2, 10, 0]) cylinder(h=10, d=rA_tube_dia, $fn=30);
        translate([rA_width/2, 25, 0]) cylinder(h=10, d=rA_tube_dia, $fn=30);
        translate([rA_width/2, rA_total_length-10, 0]) cylinder(h=10, d=rA_tube_dia, $fn=30);
    }
}

// =========================================================================
// Modules for Reactor B: Parallel Plate Flow Cell (Image 2b)
// =========================================================================

// Compliance: SOP-Section-3.1
module rB_part1_chassis_bottom() {
    color([0.6, 0.6, 0.7, 1.0])
    cube([rB_width, rB_length, rB_chassis_thick]);
}

// Compliance: SOP-Section-3.2
module rB_part2_glassy_carbon() {
    color([0.2, 0.2, 0.2, 1.0])
    cube([rB_width-10, rB_length-10, rB_electrode_thick]);
}

// Compliance: SOP-Section-3.3
module rB_part3_fep_spacer() {
    color([0.8, 0.9, 1.0, 0.6])
    difference() {
        cube([rB_width, rB_length, rB_gasket_thick]);
        translate([(rB_width-10)/2, 5, -0.1])
            cube([10, rB_length-10, rB_gasket_thick+0.2]);
    }
}

// Compliance: SOP-Section-3.4
module rB_part4_chassis_top() {
    color([0.6, 0.6, 0.7, 1.0])
    difference() {
        cube([rB_width, rB_length, rB_chassis_thick]);
        translate([rB_width/2, 10, -0.1]) cylinder(h=rB_chassis_thick+0.2, d=3, $fn=30);
        translate([rB_width/2, rB_length-10, -0.1]) cylinder(h=rB_chassis_thick+0.2, d=3, $fn=30);
    }
}

// =========================================================================
// Assembly and Decoupled Calling (解耦调用与组合)
// =========================================================================

// Compliance: SOP-Section-4.1
module build_reactor_A() {
    union() {
        // Z-level definitions to stack components perfectly tight
        z1 = 0;
        z2 = z1 + rA_glass_thick;
        z3 = z2 + rA_electrode_thick;
        z4 = z3 + rA_spacer_thick;
        z5 = z4 + rA_electrode_thick;
        z6 = z5 + rA_glass_thick;

        // Assembly
        translate([0, 0, z1]) rA_part1_glass_bottom();
        translate([0, 25, z2]) rA_part2_ag_cathode(); // Positioned for T-junction
        translate([0, 0, z3]) rA_part3_spacer();
        translate([0, 25, z4]) rA_part4_ito_anode();
        translate([0, 0, z5]) rA_part5_glass_top();
        translate([0, 0, z6]) rA_part6_tubing();

        // Part Annotations (Right side of Reactor A)
        tag_label("Part1: Glass Plate Bottom", rA_width + 5, 10, z1 + rA_glass_thick/2, "blue");
        tag_label("Part2: Ag Cathode (3cm x 3cm)", rA_width + 5, 35, z2 + rA_electrode_thick/2, "black");
        tag_label("Part3: Spacer (Laminar Flow Path)", rA_width + 5, 60, z3 + rA_spacer_thick/2, "black");
        tag_label("Part4: ITO Anode (3cm x 3cm)", rA_width + 5, 45, z4 + rA_electrode_thick/2, "black");
        tag_label("Part5: Glass Plate Top", rA_width + 5, 20, z5 + rA_glass_thick/2, "blue");
        tag_label("Part6: Teflon Tubing (Inlet/Outlet)", rA_width + 5, 75, z6 + 5, "black");

        // Dimension Annotations (Left and Front sides)
        dim_label("<- 30mm Width ->", 0, -5, z2, "red");
        dim_label("<- 30mm Length ->", -25, 40, z2, "red");
        dim_label("80mm Electrode Dist. (Ref 4) ->", -35, rA_total_length/2, z4, "red");
    }
}

// Compliance: SOP-Section-4.2
module build_reactor_B() {
    union() {
        z1 = 0;
        z2 = z1 + rB_chassis_thick;
        z3 = z2 + rB_electrode_thick;
        z4 = z3 + rB_gasket_thick;
        z5 = z4 + rB_electrode_thick;
        
        translate([0, 0, z1]) rB_part1_chassis_bottom();
        translate([5, 5, z2]) rB_part2_glassy_carbon();
        translate([0, 0, z3]) rB_part3_fep_spacer();
        translate([5, 5, z4]) rB_part2_glassy_carbon(); // Top electrode
        translate([0, 0, z5]) rB_part4_chassis_top();

        // Part Annotations (Right side of Reactor B)
        tag_label("Part1: Aluminum Chassis Bottom", rB_width + 5, 10, z1 + rB_chassis_thick/2, "black");
        tag_label("Part2: Glassy Carbon Electrode", rB_width + 5, 20, z2 + rB_electrode_thick/2, "black");
        tag_label("Part3: FEP Spacer", rB_width + 5, 30, z3 + rB_gasket_thick/2, "black");
        tag_label("Part4: Top Electrode", rB_width + 5, 40, z4 + rB_electrode_thick/2, "black");
        tag_label("Part5: Aluminum Chassis Top", rB_width + 5, 45, z5 + rB_chassis_thick/2, "black");
    }
}

// Compliance: SOP-Section-4.3 (Main Execution)
union() {
    // Render Reactor A
    build_reactor_A();
    
    // Render Reactor B (Offset by 120mm on the X axis)
    translate([150, 0, 0]) {
        build_reactor_B();
        // Title for Reactor B
        tag_label("Reactor B: typical uRN-eChem cell (Image 2b)", 0, -15, 0, "blue");
    }
    
    // Title for Reactor A
    tag_label("Reactor A: Atobe's Laminar Flow (Ref 1-15, Img 1)", 0, -15, 0, "blue");
}