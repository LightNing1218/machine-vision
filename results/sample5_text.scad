// ==========================================
// Global Parameters (参数化定义)
// ==========================================

// --- MER (Macroscopic Electrode Reactor) Parameters ---
mer_tube_id = 30;         // Inner diameter of PTFE tube (mm)
mer_tube_wall = 3;        // Assumed wall thickness (mm)
mer_tube_od = mer_tube_id + 2 * mer_tube_wall;
mer_length = 100;         // Length of PTFE tube (mm)

mer_we_width = 20;        // Twisted-tape width (mm)
mer_we_depth = 1.6;       // Twisted-tape depth/thickness (mm)
mer_we_pitch = 40;        // Twisted-tape pitch length (mm)
mer_we_twist_deg = (mer_length / mer_we_pitch) * 360; // Total twist degrees (900 deg)

mer_spacer_thick = 2.75;  // Polymer spacer thickness (mm)

// --- SRR (Spiral Rolled Reactor) Parameters ---
srr_tube_id = 20;         // Inner diameter of PTFE tube (mm)
srr_tube_wall = 3;        // Assumed wall thickness (mm)
srr_tube_od = srr_tube_id + 2 * srr_tube_wall;
srr_length = 100;         // Length of PTFE tube (mm)

srr_we_length = 96;       // Ni foam electrode cut length (mm)
srr_spacer_thick = 0.8;   // Polymeric mesh spacer thickness (mm)


// ==========================================
// Strict Modularity: MER Components
// ==========================================

// Compliance: Ref-1
module mer_ptfe_housing() {
    color("white", 0.2) // Highly transparent to show internal structure
    difference() {
        cylinder(h=mer_length, d=mer_tube_od, center=true, $fn=60);
        cylinder(h=mer_length+2, d=mer_tube_id, center=true, $fn=60);
    }
}

// Compliance: Ref-3, Ref-6
module mer_counter_electrode() {
    color("silver", 0.6)
    difference() {
        cylinder(h=mer_length-2, d=mer_tube_id - 0.5, center=true, $fn=60);
        cylinder(h=mer_length, d=mer_tube_id - 1.5, center=true, $fn=60);
    }
}

// Compliance: Ref-6, Ref-10
module mer_polymer_spacer() {
    color("yellow", 0.5)
    difference() {
        cylinder(h=mer_length-4, d=mer_we_width + 2*mer_spacer_thick, center=true, $fn=60);
        cylinder(h=mer_length-2, d=mer_we_width, center=true, $fn=60);
    }
}

// Compliance: Ref-6, Ref-7, Ref-8
module mer_working_electrode() {
    color("dimgray")
    linear_extrude(height=mer_length, twist=mer_we_twist_deg, center=true, slices=150)
    square([mer_we_width, mer_we_depth], center=true);
}

// ==========================================
// Strict Modularity: SRR Components
// ==========================================

// Compliance: Ref-2, Ref-12
module srr_ptfe_housing() {
    color("white", 0.2)
    difference() {
        cylinder(h=srr_length, d=srr_tube_od, center=true, $fn=60);
        cylinder(h=srr_length+2, d=srr_tube_id, center=true, $fn=60);
    }
}

// Compliance: Ref-12, Ref-13, Ref-14, Ref-15
// Note: Kept simplified via concentric cylinders to satisfy "avoid complex nested loops" for static analysis
module srr_rolled_assembly() {
    color("steelblue", 0.8)
    // Simulating 2.5 windings of the rolled assembly (WE + CE + Spacer)
    for(i=[1:3]) {
        difference() {
            cylinder(h=srr_we_length, d=4 + i*5.5, center=true, $fn=60);
            cylinder(h=srr_we_length+2, d=4 + i*5.5 - 1.2, center=true, $fn=60);
        }
    }
}

// ==========================================
// Standardized Tagging & Annotation Modules
// ==========================================

module text_label(txt, size=2.5) {
    color("black")
    text(txt, size=size, valign="center", halign="left");
}

module dimension_label(txt, size=2.5) {
    color("red")
    text(txt, size=size, valign="center", halign="center");
}

// Compliance: Prompt Annotation Rules
module mer_annotations() {
    // Part Tags
    translate([22, 0, 40]) text_label("MER Reactor (Twisted-Tape)");
    translate([22, 0, 20]) text_label("Part1: PTFE Housing");
    translate([22, 0, 0]) text_label("Part2: Cylindrical CE (Pt-Ti Mesh)");
    translate([22, 0, -20]) text_label("Part3: Polymer Spacer");
    translate([22, 0, -40]) text_label("Part4: WE Twisted Tape");
    
    // Spatial Dimension Markers (Red)
    // Length
    translate([mer_tube_od/2 + 2, 0, 0]) rotate([90,0,90]) dimension_label("10 cm");
    // Inner Diameter
    translate([0, 0, mer_length/2 + 5]) dimension_label("ID: 30 mm");
    // Spacer Thickness
    translate([0, mer_tube_id/2 + 5, -20]) dimension_label("Spacer Thickness: 2.75 mm");
    // Pitch & Depth
    translate([0, mer_tube_id/2 + 5, -40]) dimension_label("WE W:20mm, D:1.6mm, Pitch:40mm");
}

// Compliance: Prompt Annotation Rules
module srr_annotations() {
    // Part Tags
    translate([20, 0, 40]) text_label("SRR Reactor (Rolled-up)");
    translate([20, 0, 20]) text_label("Part1: PTFE Housing");
    translate([20, 0, 0]) text_label("Part2: Rolled Assembly (WE+Spacer+CE)");
    translate([20, 0, -20]) text_label("Structure: ~2.5 windings");
    
    // Spatial Dimension Markers (Red)
    // Length
    translate([srr_tube_od/2 + 2, 0, 0]) rotate([90,0,90]) dimension_label("10 cm");
    // Inner Diameter
    translate([0, 0, srr_length/2 + 5]) dimension_label("ID: 20 mm");
    // WE Length
    translate([0, srr_tube_id/2 + 5, 0]) dimension_label("WE Cut Length: 96 mm");
    // Spacer Thickness
    translate([0, srr_tube_id/2 + 5, -20]) dimension_label("Mesh Spacer Thick: 0.8 mm");
}

// ==========================================
// Decoupled Assembly
// ==========================================

module reactor_core_mer() {
    union() {
        mer_ptfe_housing();
        mer_counter_electrode();
        mer_polymer_spacer();
        mer_working_electrode();
        mer_annotations();
    }
}

module reactor_core_srr() {
    union() {
        srr_ptfe_housing();
        srr_rolled_assembly();
        srr_annotations();
    }
}

// ==========================================
// Final Model Instantiation
// ==========================================
// Arranged side-by-side for isolated extraction and visualization

translate([-40, 0, 0]) reactor_core_mer();
translate([60, 0, 0]) reactor_core_srr();
