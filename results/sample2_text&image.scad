// =====================================================================
// GLOBAL PARAMETERS (Parametric Definitions)
// =====================================================================
$fn = 60; // Render resolution

// 1. Micromonolithic Cell Parameters (from Text & Fig 2)
cell_od = 2.6;                 // Cell diameter approximately 2.6 mm
channel_d = 0.85;              // Channel diameter approximately 0.85 mm
channel_offset = 0.65;         // Radial distance for the 6 bores
active_length = 20.0;          // Active area length is 20 mm (2 cm)
inactive_length = 20.0;        // Inactive ends length (assumed 20 mm each side for practical sealing)
total_cell_length = active_length + (inactive_length * 2);

// 2. Multi-layer Membrane Parameters (from Fig 2C)
// Note: 15 um (0.015mm) is too small to render at this scale, modeled slightly thicker (0.05) for 3D visibility, but annotated as 15 um.
ysz8_thickness = 0.05;         

// 3. Packed Bed Reactor Parameters (from Text & Fig 2D)
catalyst_radial_depth = 3.0;   // 3-mm radial depth of the SiC-diluted catalyst bed
reactor_id = cell_od + (2 * catalyst_radial_depth); // approx 8.6 mm
tube_wall_thickness = 1.0;
reactor_od = reactor_id + (tube_wall_thickness * 2);
sic_packing_length = 15.0;
quartz_wool_length = 5.0;

// =====================================================================
// MODULE DEFINITIONS (Strict Modularity)
// =====================================================================

// Compliance: SOP-Section-2.1
// Module: Hex-bore Micromonolith Support Frame (Ni-YSZ8 Negtrode Body)
module micromonolith_base(len) {
    difference() {
        cylinder(h=len, d=cell_od, center=true);
        // Custom-designed six-bore tube-in-orifice spinneret channels
        for(i = [0:5]) {
            rotate([0, 0, i * 60])
            translate([channel_offset, 0, 0])
            cylinder(h=len + 0.1, d=channel_d, center=true);
        }
    }
}

// Compliance: SOP-Section-2.2
// Module: Active Area Coated Section (Three-layer structure)
module reactor_active_core() {
    union() {
        // Core body (Negtrode)
        color("darkslategray") 
        micromonolith_base(active_length);
        
        // Middle layer (Dense YSZ8 electrolyte membrane, 15um)
        color("silver")
        difference() {
            cylinder(h=active_length, d=cell_od + (ysz8_thickness*2), center=true);
            cylinder(h=active_length+0.1, d=cell_od, center=true);
        }
        
        // Outer layer (Positrode, LSM-YSZ8)
        color("midnightblue")
        difference() {
            cylinder(h=active_length, d=cell_od + (ysz8_thickness*4), center=true);
            cylinder(h=active_length+0.1, d=cell_od + (ysz8_thickness*2), center=true);
        }
    }
}

// Compliance: SOP-Section-2.3
// Module: Inactive End Caps of the Cell
module cell_inactive_ends() {
    color("darkolivegreen") // Greenish color from Fig 2A
    micromonolith_base(inactive_length);
}

// Compliance: SOP-Section-2.4
// Module: Complete Bare Micromonolithic Cell
module assembled_micromonolith_cell() {
    union() {
        // Top inactive end
        translate([0, 0, active_length/2 + inactive_length/2])
        cell_inactive_ends();
        
        // Middle active core
        reactor_active_core();
        
        // Bottom inactive end
        translate([0, 0, -(active_length/2 + inactive_length/2)])
        cell_inactive_ends();
    }
}

// Compliance: SOP-Section-2.5
// Module: SiC-diluted OCM Catalyst Bed (Packed around active area)
module catalyst_bed() {
    color("deepskyblue", 0.4) // Semi-transparent to show inner cell
    difference() {
        cylinder(h=active_length, d=reactor_id, center=true);
        cylinder(h=active_length+0.1, d=cell_od + (ysz8_thickness*4), center=true);
    }
}

// Compliance: SOP-Section-2.6
// Module: SiC Packing Zone
module sic_packing() {
    color("gray", 0.5)
    difference() {
        cylinder(h=sic_packing_length, d=reactor_id, center=true);
        cylinder(h=sic_packing_length+0.1, d=cell_od, center=true);
    }
}

// Compliance: SOP-Section-2.7
// Module: Quartz Wool Plug
module quartz_wool() {
    color("white", 0.7)
    difference() {
        cylinder(h=quartz_wool_length, d=reactor_id, center=true);
        cylinder(h=quartz_wool_length+0.1, d=cell_od, center=true);
    }
}

// Compliance: SOP-Section-2.8
// Module: Outer Quartz Tube
module outer_reactor_tube() {
    color("LightCyan", 0.2) // Highly transparent glass
    difference() {
        cylinder(h=total_cell_length, d=reactor_od, center=true);
        cylinder(h=total_cell_length+0.1, d=reactor_id, center=true);
    }
}

// Compliance: SOP-Section-3.0
// Module: 3D Text Annotations and Dimension Markers
module annotation_tag(part_name, dimension, z_offset, radius_offset, pointer_len) {
    translate([0, 0, z_offset]) {
        // Pointer Line
        color("red")
        hull() {
            translate([radius_offset, 0, 0]) sphere(r=0.1);
            translate([radius_offset + pointer_len, 0, 0]) sphere(r=0.1);
        }
        // Text
        color("black")
        translate([radius_offset + pointer_len + 0.5, 0, 0])
        rotate([90, 0, 0])
        linear_extrude(0.2) {
            text(part_name, size=1.2, valign="bottom");
            translate([0, -1.5, 0])
            text(dimension, size=1.0, valign="bottom");
        }
    }
}

// =====================================================================
// MAIN ASSEMBLY (Decoupled Calls)
// =====================================================================

// Scene 1: Bare Micromonolithic Cell (Left side)
translate([-15, 0, 0]) {
    assembled_micromonolith_cell();
    
    // Annotations for Scene 1
    annotation_tag("Part1: Inactive Cell End", "OD: 2.6 mm", 20, cell_od/2, 5);
    annotation_tag("Part2: Active Area (Positrode/Electrolyte/Negtrode)", "Length: 20 mm", 0, cell_od/2, 5);
    annotation_tag("Dimension: 6 Channels", "Dia: 0.85 mm", 30, channel_offset, 4.5);
    annotation_tag("Dimension: YSZ8 Membrane", "Thickness: 15 um", -5, cell_od/2, 5);
}

// Scene 2: Packed Membrane Reactor (Right side, Full Model)
translate([15, 0, 0]) {
    union() {
        // Center: The Cell
        assembled_micromonolith_cell();
        
        // Part3: Catalyst Bed
        catalyst_bed();
        
        // Part4: SiC Packing (Top & Bottom)
        translate([0, 0, active_length/2 + sic_packing_length/2]) sic_packing();
        translate([0, 0, -(active_length/2 + sic_packing_length/2)]) sic_packing();
        
        // Part5: Quartz Wool (Top & Bottom)
        translate([0, 0, active_length/2 + sic_packing_length + quartz_wool_length/2]) quartz_wool();
        translate([0, 0, -(active_length/2 + sic_packing_length + quartz_wool_length/2)]) quartz_wool();
        
        // Part6: Outer Tube
        outer_reactor_tube();
    }
    
    // Annotations for Scene 2
    annotation_tag("Part3: SiC-diluted OCM Catalyst", "Radial depth: 3 mm", 0, reactor_id/2, 6);
    annotation_tag("Part4: SiC Packing", "", 15, reactor_id/2, 6);
    annotation_tag("Part5: Quartz Wool", "", 25, reactor_id/2, 6);
    annotation_tag("Part6: Outer Quartz Tube", "", -15, reactor_od/2, 5);
}

// Base Plate for visualization scale (Optional visual anchor)
color("Gainsboro")
translate([0, 0, -35])
cube([60, 20, 1], center=true);