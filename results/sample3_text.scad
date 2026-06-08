// ==========================================
// GLOBAL PARAMETERS (Global Parameterization)
// ==========================================
$fn = 60; // Render resolution

// --- Pulsator Parameters ---
pulsator_outer_diameter = 70; // Assumed for visualization
chamber_height = 15;
rod_diameter = 6;
crank_radius = 20;
fkm_thickness = 1;
epdm_thickness = 3;
hole_diameter = 6;
oring_od = 8;
oring_id = 4;
tube_connector_dia = 6; // DN04/06

// --- Electrochemical Cell Parameters ---
cell_block_width = 70; 
cell_block_length = 80;
cell_block_height = 15;
channel_width = 40.00; // 4.00 cm
channel_length = 50.00; // 5.00 cm
channel_depth = 3.58;
mesh_thickness = 0.5;

// ==========================================
// UTILITY MODULES (Text & Annotations)
// ==========================================

// Compliance: General Annotation SOP
module label_text(txt, size=3) {
    color("black")
    linear_extrude(height = 1)
    text(txt, size=size, font="Arial:style=Bold", valign="center", halign="left");
}

module dimension_text(txt, size=2.5) {
    color("red")
    linear_extrude(height = 0.5)
    text(txt, size=size, font="Arial", valign="center", halign="center");
}

// ==========================================
// SYSTEM 1: DIAPHRAGM PULSATOR MODULES
// ==========================================

// Compliance: Ref 1, Ref 5
module part1_electrolyte_chamber() {
    color("LightGray", 0.8)
    difference() {
        cylinder(d=pulsator_outer_diameter, h=chamber_height);
        // Inlet/Outlet for tube connector
        translate([pulsator_outer_diameter/2, 0, chamber_height/2]) rotate([0, 90, 0]) cylinder(d=tube_connector_dia, h=10);
    }
}

// Compliance: Ref 7, Ref 8
module part2_fkm_diaphragm() {
    color("DarkSlateGray")
    difference() {
        cylinder(d=pulsator_outer_diameter, h=fkm_thickness);
        for(i=[0:7]) {
            rotate([0, 0, i*45]) translate([pulsator_outer_diameter/2 - 10, 0, -1]) 
            cylinder(d=hole_diameter, h=fkm_thickness+2);
        }
    }
}

// Compliance: Ref 1, Ref 6
module part3_working_fluid_chamber() {
    color("Orange", 0.6) // PLA-CF visual rep
    cylinder(d=pulsator_outer_diameter, h=chamber_height);
}

// Compliance: Ref 7
module part4_epdm_diaphragm() {
    color("Black")
    difference() {
        cylinder(d=pulsator_outer_diameter, h=epdm_thickness);
        for(i=[0:7]) {
            rotate([0, 0, i*45]) translate([pulsator_outer_diameter/2 - 10, 0, -1]) 
            cylinder(d=hole_diameter, h=epdm_thickness+2);
        }
    }
}

// Compliance: Ref 1, Ref 6
module part5_top_chamber() {
    color("Orange", 0.6) // PLA-CF visual rep
    difference() {
        cylinder(d=pulsator_outer_diameter, h=chamber_height);
        translate([0, 0, -1]) cylinder(d=rod_diameter+2, h=chamber_height+2); // Rod guide hole
    }
}

// Compliance: Ref 2, Ref 4, Ref 6
module part6_rod_and_crank() {
    color("Silver")
    union() {
        // 6mm Rod
        translate([0,0, -5]) cylinder(d=rod_diameter, h=chamber_height + 25);
        // Crank/Yoke representation
        translate([0,0, chamber_height + 20]) cylinder(d=crank_radius*2, h=5);
    }
}

// ==========================================
// SYSTEM 2: ELECTROCHEMICAL CELL MODULES
// ==========================================

// Compliance: Ref 9, Ref 10
module partA_graphite_cell_body() {
    color("DimGray")
    difference() {
        translate([-cell_block_width/2, -cell_block_length/2, 0])
        cube([cell_block_width, cell_block_length, cell_block_height]);
        
        // Rectangular channel 40 x 50 x 3.58
        translate([-channel_width/2, -channel_length/2, cell_block_height - channel_depth])
        cube([channel_width, channel_length, channel_depth + 1]);
    }
}

// Compliance: Ref 11
module partB_pp_mesh_promoters() {
    color("White", 0.7)
    // Two pieces of 4x5 cm mesh stacked
    translate([-channel_width/2, -channel_length/2, 0])
    cube([channel_width, channel_length, mesh_thickness * 2]);
}

// ==========================================
// DECOUPLED ASSEMBLY & ANNOTATION LOGIC
// ==========================================

module assemble_pulsator() {
    union() {
        // Part 1
        part1_electrolyte_chamber();
        translate([pulsator_outer_diameter/2 + 10, 0, chamber_height/2]) label_text("Part1: Electrolyte Chamber");
        
        // Part 2
        translate([0, 0, chamber_height]) {
            part2_fkm_diaphragm();
            translate([pulsator_outer_diameter/2 + 10, 0, 0]) label_text("Part2: 1mm FKM Diaphragm");
            // Dimension Tag
            translate([-pulsator_outer_diameter/2 - 15, 0, fkm_thickness/2]) dimension_text("1.0 mm");
        }
        
        // Part 3
        translate([0, 0, chamber_height + fkm_thickness]) {
            part3_working_fluid_chamber();
            translate([pulsator_outer_diameter/2 + 10, 0, chamber_height/2]) label_text("Part3: Working Fluid Chamber");
        }
        
        // Part 4
        translate([0, 0, chamber_height*2 + fkm_thickness]) {
            part4_epdm_diaphragm();
            translate([pulsator_outer_diameter/2 + 10, 0, 0]) label_text("Part4: 3mm EPDM Diaphragm");
            // Dimension Tag
            translate([-pulsator_outer_diameter/2 - 15, 0, epdm_thickness/2]) dimension_text("3.0 mm");
        }
        
        // Part 5
        translate([0, 0, chamber_height*2 + fkm_thickness + epdm_thickness]) {
            part5_top_chamber();
            translate([pulsator_outer_diameter/2 + 10, 0, chamber_height/2]) label_text("Part5: Top Chamber (PLA-CF)");
        }
        
        // Part 6
        translate([0, 0, chamber_height*2 + fkm_thickness + epdm_thickness]) {
            part6_rod_and_crank();
            translate([pulsator_outer_diameter/2 + 10, 0, chamber_height + 20]) label_text("Part6: Rod (6mm) & Crank (r=0-20mm)");
            // Dimension Tag
            translate([-crank_radius - 15, 0, chamber_height + 22]) dimension_text("r = 20 mm");
            translate([0, -15, chamber_height + 10]) dimension_text("dia = 6 mm");
        }
        
        // Title
        translate([0, pulsator_outer_diameter/2 + 20, 0]) label_text("Diaphragm Pulsator Assembly", 5);
    }
}

module assemble_electrochemical_cell() {
    union() {
        // Part A: Graphite Body
        partA_graphite_cell_body();
        translate([cell_block_width/2 + 5, 0, cell_block_height/2]) label_text("Part1: Graphite Cell Body");
        
        // Channel Dimensions explicitly marked at exact locations
        // Width
        translate([0, -channel_length/2 - 10, cell_block_height]) dimension_text("40.00 mm");
        // Length
        translate([-channel_width/2 - 20, 0, cell_block_height]) dimension_text("50.00 mm");
        // Depth
        translate([channel_width/2 + 5, 0, cell_block_height - channel_depth/2]) dimension_text("Depth: 3.58 mm");
        
        // Part B: PP Mesh
        translate([0, 0, cell_block_height - channel_depth]) {
            partB_pp_mesh_promoters();
            translate([cell_block_width/2 + 5, channel_length/4, mesh_thickness]) label_text("Part2: Two PP Mesh (porosity 0.72)");
        }
        
        // Title
        translate([0, cell_block_length/2 + 20, 0]) label_text("Electrochemical Cell Assembly", 5);
    }
}

// ==========================================
// MAIN EXECUTION (Workspace Layout)
// ==========================================

// Render Pulsator on the left
assemble_pulsator();

// Render Electrochemical Cell on the right
translate([200, 0, 0]) {
    assemble_electrochemical_cell();
}