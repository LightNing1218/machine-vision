// ==============================================================================
// 实验室规模 (Lab-scale) H型电解反应器与3D打印电极模型
// Role: Senior CAD Engineer
// Description: Automated generation script for H-type electrolytic cell & Electrodes
// ==============================================================================

// ================= Global Parameters (全局参数定义) =================
// Geometry precision
$fn = 60; 

// H-Cell Parameters (Based on Ref 2: 80 mL per compartment)
// Volume = pi * r^2 * h. For ~80,000 mm^3 (80mL), if inner_radius = 20mm, h = 63.6mm.
cell_inner_radius = 20;      
cell_wall_thickness = 2;     
cell_outer_radius = cell_inner_radius + cell_wall_thickness;
cell_inner_height = 65;      
cell_outer_height = cell_inner_height + cell_wall_thickness;

// Bridge & Frit Parameters (Based on Ref 1)
bridge_length = 30;          
bridge_outer_radius = 8;     
bridge_inner_radius = 6;     
bridge_z_offset = 20;        // Height of the bridge from the bottom
frit_thickness = 4;          

// Electrode Parameters (Based on Ref 3, 4, 5, 6)
electrode_square_l = 10;     // Main active area length
electrode_square_w = 10;     // Main active area width
electrode_stem_l = 20;       // Electrical connector length
electrode_stem_w = 2;        // Electrical connector width
electrode_thickness = 1;     // Assumption based on typical 0.1mm layer height AM builds

// Assembly positioning
left_cell_x = -(cell_outer_radius + bridge_length/2);
right_cell_x = (cell_outer_radius + bridge_length/2);

// ================= Standardized Modules (完全模块化定义) =================

// Compliance: Ref-1, Ref-2 (Cathode/Anode compartment with 80mL capacity)
module reaction_chamber() {
    // Standardized Tagging: SOP-Section-Reaction-Vessel
    difference() {
        // Outer body
        cylinder(h=cell_outer_height, r=cell_outer_radius, center=false);
        // Inner void (80 mL volume)
        translate([0, 0, cell_wall_thickness])
            cylinder(h=cell_inner_height + 1, r=cell_inner_radius, center=false);
        // Cutout for bridge connection
        translate([0, 0, bridge_z_offset])
            rotate([0, 90, 0])
                cylinder(h=cell_outer_radius + 5, r=bridge_inner_radius, center=false);
    }
}

// Compliance: Ref-1 (Frit separation / H-cell bridge)
module frit_bridge() {
    // Standardized Tagging: SOP-Section-Separator
    difference() {
        // Outer tube
        rotate([0, 90, 0])
            cylinder(h=bridge_length, r=bridge_outer_radius, center=true);
        // Inner channel
        rotate([0, 90, 0])
            cylinder(h=bridge_length + 2, r=bridge_inner_radius, center=true);
    }
    // Frit (Porous separator) in the middle
    color("white", 0.8)
    rotate([0, 90, 0])
        cylinder(h=frit_thickness, r=bridge_inner_radius, center=true);
}

// Compliance: Ref-3, Ref-4, Ref-5, Ref-6 (Cu-based printed electrode 10x10 + 20x2)
module printed_electrode() {
    // Standardized Tagging: SOP-Section-AM-Electrode
    union() {
        // Active Area: 10 x 10 mm square
        translate([0, 0, electrode_square_l/2])
            cube([electrode_square_w, electrode_thickness, electrode_square_l], center=true);
        
        // Connector: 20 x 2 mm rectangle
        translate([0, 0, electrode_square_l + electrode_stem_l/2])
            cube([electrode_stem_w, electrode_thickness, electrode_stem_l], center=true);
    }
}

// ================= 3D Annotation Modules (组件与尺寸标注) =================
// Standardized Tagging: SOP-Section-Annotations
module text_label(txt, size=4) {
    rotate([90, 0, 0])
        linear_extrude(1)
            text(txt, size=size, font="Liberation Sans:style=Bold", halign="left", valign="center");
}

module apply_annotations() {
    color("black") {
        // Part 1 Annotation
        translate([left_cell_x - cell_outer_radius - 60, -cell_outer_radius, 50])
            text_label("Part 1: Anode Compartment", 4);
        translate([left_cell_x - cell_outer_radius - 60, -cell_outer_radius, 40])
            text_label("Volume: 80 mL (1 M KOH + 0.1 M KNO3)", 3);

        // Part 2 Annotation
        translate([right_cell_x + cell_outer_radius + 5, -cell_outer_radius, 50])
            text_label("Part 2: Cathode Compartment", 4);
        translate([right_cell_x + cell_outer_radius + 5, -cell_outer_radius, 40])
            text_label("Volume: 80 mL", 3);

        // Part 3 Annotation
        translate([-20, -bridge_outer_radius - 15, bridge_z_offset])
            text_label("Part 3: Frit Separation Bridge", 3);

        // Part 4 Annotation (Left Electrode)
        translate([left_cell_x - 45, 0, cell_outer_height + 30])
            text_label("Part 4: Printed Electrode", 3);
        translate([left_cell_x - 45, 0, cell_outer_height + 20])
            text_label("Dim: 20x2 mm (Connector)", 3);
        translate([left_cell_x - 45, 0, cell_outer_height + 10])
            text_label("Dim: 10x10 mm (Active Sq)", 3);

        // Part 5 Annotation (Right Electrode)
        translate([right_cell_x + 5, 0, cell_outer_height + 30])
            text_label("Part 5: Printed Electrode", 3);
    }
}

// ================= Decoupled Assembly (解耦调用与组装) =================
// Standardized Tagging: SOP-Section-Final-Assembly

module final_reactor_assembly() {
    union() {
        // Part 1: Anode Chamber (Left)
        color("LightBlue", 0.5)
        translate([left_cell_x, 0, 0])
            reaction_chamber();
            
        // Part 2: Cathode Chamber (Right)
        color("LightBlue", 0.5)
        translate([right_cell_x, 0, 0])
            rotate([0, 0, 180]) // Align bridge cutout
                reaction_chamber();
                
        // Part 3: Bridge & Frit Separation
        color("Clear", 0.6)
        translate([0, 0, bridge_z_offset])
            frit_bridge();
            
        // Part 4: Anode Electrode (3D Printed Cu)
        color("Coral")
        translate([left_cell_x, 0, cell_outer_height - 10])
            printed_electrode();
            
        // Part 5: Cathode Electrode (3D Printed Cu)
        color("Coral")
        translate([right_cell_x, 0, cell_outer_height - 10])
            printed_electrode();
            
        // Add 3D Annotations globally
        apply_annotations();
    }
}

// Instantiate the final assembly
final_reactor_assembly();