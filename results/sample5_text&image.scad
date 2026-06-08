// ==========================================
// Global Parameters (参数化定义)
// ==========================================
// Common Dimensions
reactor_length = 100;       // Length of the reactor (10 cm)
wall_thickness = 2.5;       // PTFE tube wall thickness

// MER (Mixer Electrode Reactor) Parameters
mer_tube_id = 30;           // Inner diameter 30 mm
mer_we_width = 20;          // WE width 20 mm
mer_we_depth = 1.6;         // WE depth 1.6 mm
mer_we_pitch = 40;          // WE pitch 40 mm
mer_spacer_thick = 2.75;    // Spacer thickness 2.75 mm
// Twist calculation: 360 degrees per pitch
mer_twist = (reactor_length / mer_we_pitch) * 360; 

// SRR (Swiss Roll Reactor) Parameters
srr_tube_id = 20;           // Inner diameter 20 mm
srr_spacer_thick = 0.8;     // Spacer thickness 0.8 mm

// ==========================================
// Utility Modules (辅助模块)
// ==========================================
// Compliance: SOP-Section-0.1
module add_label(string, pos, font_size=3) {
    translate(pos)
    color("black")
    linear_extrude(height=0.5)
    text(string, size=font_size, halign="center", valign="center");
}

// ==========================================
// MER Components (Mixer Electrode Reactor)
// ==========================================
// Compliance: SOP-Section-1.1
module mer_ptfe_housing() {
    color("white", 0.4) // Semi-transparent to visualize placement
    difference() {
        cylinder(h=reactor_length, d=mer_tube_id + wall_thickness*2, $fn=60);
        translate([0, 0, -1])
            cylinder(h=reactor_length + 2, d=mer_tube_id, $fn=60);
    }
}

// Compliance: SOP-Section-1.2
module mer_ce_mesh() {
    color("silver")
    difference() {
        // Diameter fits slightly inside the 30mm PTFE housing
        cylinder(h=reactor_length + 20, d=mer_tube_id - 0.2, $fn=60);
        translate([0, 0, -1])
            cylinder(h=reactor_length + 22, d=mer_tube_id - 1.0, $fn=60);
    }
}

// Compliance: SOP-Section-1.3
module mer_spacer() {
    color("forestgreen", 0.8)
    linear_extrude(height=reactor_length + 40, twist=mer_twist + (40/mer_we_pitch)*360, slices=200)
    union() {
        // Simplified double helix representing the spacer centering the WE
        translate([mer_we_width/2, 0]) circle(d=mer_spacer_thick, $fn=16);
        translate([-mer_we_width/2, 0]) circle(d=mer_spacer_thick, $fn=16);
    }
}

// Compliance: SOP-Section-1.4
module mer_working_electrode() {
    color("darkgray")
    linear_extrude(height=reactor_length + 60, twist=mer_twist + (60/mer_we_pitch)*360, slices=200)
    square([mer_we_width, mer_we_depth], center=true);
}

// ==========================================
// SRR Components (Swiss Roll Reactor)
// ==========================================
// Compliance: SOP-Section-2.1
module srr_ptfe_housing() {
    color("white", 0.4)
    difference() {
        cylinder(h=reactor_length, d=srr_tube_id + wall_thickness*2, $fn=60);
        translate([0, 0, -1])
            cylinder(h=reactor_length + 2, d=srr_tube_id, $fn=60);
    }
}

// Compliance: SOP-Section-2.2
module srr_jelly_roll_assembly() {
    // Modeled as simplified concentric cylinders to avoid complex spiral boolean failures
    // Represents approx 2.5 windings of WE, CE, and Spacers
    for(i=[0:1:2]) {
        r_base = 1 + i*3.5;
        // Layer 1: Inner Spacer (Polymeric mesh)
        color("forestgreen", 0.8) difference() { 
            cylinder(h=reactor_length + 20 + i*10, r=r_base + srr_spacer_thick, $fn=50); 
            cylinder(h=reactor_length + 22 + i*10, r=r_base, $fn=50); 
        }
        // Layer 2: WE (Nickel Foam)
        color("darkgray") difference() { 
            cylinder(h=reactor_length + 20 + i*10, r=r_base + srr_spacer_thick + 1.0, $fn=50); 
            cylinder(h=reactor_length + 22 + i*10, r=r_base + srr_spacer_thick, $fn=50); 
        }
        // Layer 3: Outer Spacer (Polymeric mesh)
        color("forestgreen", 0.8) difference() { 
            cylinder(h=reactor_length + 20 + i*10, r=r_base + srr_spacer_thick*2 + 1.0, $fn=50); 
            cylinder(h=reactor_length + 22 + i*10, r=r_base + srr_spacer_thick + 1.0, $fn=50); 
        }
        // Layer 4: CE (Pt-Coated Mesh)
        color("silver") difference() { 
            cylinder(h=reactor_length + 20 + i*10, r=r_base + srr_spacer_thick*2 + 1.5, $fn=50); 
            cylinder(h=reactor_length + 22 + i*10, r=r_base + srr_spacer_thick*2 + 1.0, $fn=50); 
        }
    }
}


// ==========================================
// Decoupled Assembly & Annotations (组合与标注)
// ==========================================
// Compliance: SOP-Section-3.1
module assemble_MER() {
    union() {
        // Physical Assembly (Staggered to reveal complete inner structures)
        translate([0, 0, 0]) mer_ptfe_housing();
        translate([0, 0, -20]) mer_ce_mesh();
        translate([0, 0, -40]) mer_spacer();
        translate([0, 0, -60]) mer_working_electrode();

        // Part Names Annotation (Component Labeling)
        add_label("Mixer Electrode Reactor (MER)", [0, 40, 110], 5);
        add_label("Part1: PTFE Housing", [0, 30, 50]);
        add_label("Part2: Pt-Coated Mesh (CE)", [0, 30, -10]);
        add_label("Part3: Polymer Spacer", [0, 30, -30]);
        add_label("Part4: Twisted Tape (WE)", [0, 30, -50]);

        // Dimension Annotation (Accurate Placement based on Text/Images)
        // Tube ID
        add_label("30 mm", [20, 0, 100]); 
        color("red") translate([15, 0, 100]) sphere(r=0.5); // Marker
        // Pitch
        add_label("40 mm (Pitch)", [15, 0, -40]); 
        // Width
        add_label("20 mm", [0, 15, -60]); 
        color("red") translate([0, 10, -60]) sphere(r=0.5); // Marker
        // Depth
        add_label("1.6 mm", [-15, 0, -60]); 
        color("red") translate([-5, 0, -60]) sphere(r=0.5); // Marker
        // Spacer Thickness
        add_label("2.75 mm", [15, 0, -30]); 
    }
}

// Compliance: SOP-Section-3.2
module assemble_SRR() {
    union() {
        // Physical Assembly (Staggered)
        translate([0, 0, 0]) srr_ptfe_housing();
        translate([0, 0, -40]) srr_jelly_roll_assembly();

        // Part Names Annotation (Component Labeling)
        add_label("Swiss Roll Reactor (SRR)", [0, 40, 110], 5);
        add_label("Part1: PTFE Housing", [0, 30, 50]);
        add_label("Part2: PTFE Spacer", [0, 30, -10]);
        add_label("Part3: Nickel Foam (WE)", [0, 30, -20]);
        add_label("Part4: Pt-Coated Mesh (CE)", [0, 30, -30]);

        // Dimension Annotation (Accurate Placement)
        // Tube ID
        add_label("20 mm", [15, 0, 100]); 
        color("red") translate([10, 0, 100]) sphere(r=0.5); // Marker
        // Spacer Thickness
        add_label("0.8 mm", [15, 0, -20]); 
        // Total Length indication (Both)
        add_label("Length: 10 cm", [-20, 0, 50]);
    }
}

// Compliance: SOP-Section-4.0 (Main Instantiation)
// Renders both reactors side-by-side in the same viewport
union() {
    // Render MER on the left
    translate([-40, 0, 0]) 
        rotate([-90, 0, 0]) // Lay flat to mimic document diagrams
            assemble_MER();
            
    // Render SRR on the right
    translate([40, 0, 0]) 
        rotate([-90, 0, 0]) 
            assemble_SRR();
}