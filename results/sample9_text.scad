// ==========================================
// Global Parameters (参数化定义)
// ==========================================
// Compliance: SOP-Global-Parameters

// Explode visualization parameter (set to 0 for closed complete model, >0 for layer viewing)
explode_gap = 60.0; 

// Base Geometry & Reactor Outer Shell
outer_width_x = 160.0;
outer_height_z = 240.0;
shell_thickness = 10.0;

// Electrodes (Cathode and Anode)
// Area = 20 cm^2 = 2000 mm^2. r = sqrt(2000 / PI) ≈ 25.23 mm
electrode_radius = 25.23;
electrode_thickness = 1.0; 
electrode_distance = 24.0; // Distance between electrodes

// Flow Chamber (Rhomboid)
// Volume = 300 mL = 300,000 mm^3. Distance = 24 mm -> Area = 12,500 mm^2
chamber_thickness = electrode_distance / 2; // 12.0 mm per chamber piece
chamber_z_diag = 200.0; // Major diagonal in Z direction
chamber_x_diag = 125.0; // Minor diagonal in X direction

// PEM (Membrane)
pem_thickness = 0.5;

// Circular Covers
cover_radius = 40.0;
cover_thickness = 5.0;

// Port sizes
port_radius = 4.0;


// ==========================================
// Annotation Helper Modules (标注辅助模块)
// ==========================================
// Compliance: SOP-Annotation

module label_text(text_str) {
    color("black")
    rotate([90, 0, 0])
    linear_extrude(1)
    text(text_str, size=8, halign="left", valign="center");
}

module dimension_text(text_str, size_val=6) {
    color("red")
    rotate([90, 0, 0])
    linear_extrude(1.5)
    text(text_str, size=size_val, halign="center", valign="center");
}


// ==========================================
// Component Modules (完全模块化)
// ==========================================
// Compliance: Strict Modularity

// Helper: Internal Rhomboid Cavity
module rhomboid_cavity(th) {
    rotate([90, 0, 0])
    linear_extrude(height=th, center=true)
    polygon(points=[
        [0, chamber_z_diag/2], 
        [chamber_x_diag/2, 0], 
        [0, -chamber_z_diag/2], 
        [-chamber_x_diag/2, 0]
    ]);
}

// Compliance: SOP-Section-Part1
module part1_anode_cover() {
    union() {
        // Main outer shell piece
        cube([outer_width_x, shell_thickness, outer_height_z], center=true);
        // Circular cover for current collector
        translate([0, -shell_thickness/2 - cover_thickness/2, 0])
        rotate([90, 0, 0])
        cylinder(h=cover_thickness, r=cover_radius, center=true, $fn=100);
    }
}

// Compliance: SOP-Section-Part2
module part2_anode() {
    color("silver")
    rotate([90, 0, 0])
    cylinder(h=electrode_thickness, r=electrode_radius, center=true, $fn=100);
}

// Compliance: SOP-Section-Part3
module part3_flow_chamber_anode() {
    difference() {
        // Rectangle piece
        cube([outer_width_x, chamber_thickness, outer_height_z], center=true);
        // Internal Rhomboid Cavity
        rhomboid_cavity(chamber_thickness + 1);
        // Inlet/Outlet ports
        translate([0, 0, outer_height_z/2]) cylinder(h=20, r=port_radius, center=true, $fn=30);
        translate([0, 0, -outer_height_z/2]) cylinder(h=20, r=port_radius, center=true, $fn=30);
    }
}

// Compliance: SOP-Section-Part4
module part4_pem() {
    color("yellow", 0.7)
    cube([outer_width_x, pem_thickness, outer_height_z], center=true);
}

// Compliance: SOP-Section-Part5
module part5_flow_chamber_cathode() {
    difference() {
        // Rectangle piece
        cube([outer_width_x, chamber_thickness, outer_height_z], center=true);
        // Internal Rhomboid Cavity
        rhomboid_cavity(chamber_thickness + 1);
        // Inlet/Outlet ports
        translate([0, 0, outer_height_z/2]) cylinder(h=20, r=port_radius, center=true, $fn=30);
        translate([0, 0, -outer_height_z/2]) cylinder(h=20, r=port_radius, center=true, $fn=30);
    }
}

// Compliance: SOP-Section-Part6
module part6_cathode_gde() {
    color("darkgrey")
    rotate([90, 0, 0])
    cylinder(h=electrode_thickness, r=electrode_radius, center=true, $fn=100);
}

// Compliance: SOP-Section-Part7
module part7_cathode_cover() {
    union() {
        // Main outer shell piece
        cube([outer_width_x, shell_thickness, outer_height_z], center=true);
        // Circular cover for current collector
        translate([0, shell_thickness/2 + cover_thickness/2, 0])
        rotate([90, 0, 0])
        cylinder(h=cover_thickness, r=cover_radius, center=true, $fn=100);
    }
}


// ==========================================
// Assembly and Decoupled Invocation (解耦调用与组装)
// ==========================================
// Compliance: Decoupled Assembly

module reactor_assembly() {
    
    // Y-axis positions based on gap and thickness
    y1 = 0;
    y2 = y1 + explode_gap + shell_thickness/2 + electrode_thickness/2;
    y3 = y2 + explode_gap + electrode_thickness/2 + chamber_thickness/2;
    y4 = y3 + explode_gap + chamber_thickness/2 + pem_thickness/2;
    y5 = y4 + explode_gap + pem_thickness/2 + chamber_thickness/2;
    y6 = y5 + explode_gap + chamber_thickness/2 + electrode_thickness/2;
    y7 = y6 + explode_gap + electrode_thickness/2 + shell_thickness/2;

    union() {
        // --- Layer 1: Anode Cover ---
        translate([0, y1, 0]) {
            part1_anode_cover();
            translate([outer_width_x/2 + 20, 0, 0]) label_text("Part 1: Anode Cover");
        }

        // --- Layer 2: Plate Anode ---
        translate([0, y2, 0]) {
            part2_anode();
            translate([outer_width_x/2 + 20, 0, 0]) label_text("Part 2: Plate Anode");
            // Dimension Annotations on Anode
            translate([0, 0, 0]) dimension_text("Area: 20 cm^2");
            translate([0, -10, electrode_radius + 5]) dimension_text("Thickness: 1.0 mm", 5);
        }

        // --- Layer 3: Flow Chamber Anode Side ---
        translate([0, y3, 0]) {
            part3_flow_chamber_anode();
            translate([outer_width_x/2 + 20, 0, 0]) label_text("Part 3: Flow Chamber (Anode)");
        }

        // --- Layer 4: PEM Membrane ---
        translate([0, y4, 0]) {
            part4_pem();
            translate([outer_width_x/2 + 20, 0, 0]) label_text("Part 4: PEM");
        }

        // --- Distance Annotation between electrodes (spans Layer 3 & 5) ---
        // Places the 24mm dimension text precisely at the PEM layer indicating the total chamber gap
        translate([0, y4, chamber_z_diag/2 + 20]) {
            dimension_text("<--- Distance between electrodes: 24 mm --->", 6);
        }

        // --- Layer 5: Flow Chamber Cathode Side ---
        translate([0, y5, 0]) {
            part5_flow_chamber_cathode();
            translate([outer_width_x/2 + 20, 0, 0]) label_text("Part 5: Flow Chamber (Cathode)");
        }

        // --- Layer 6: Cathode GDE ---
        translate([0, y6, 0]) {
            part6_cathode_gde();
            translate([outer_width_x/2 + 20, 0, 0]) label_text("Part 6: GDE Cathode");
            // Dimension Annotations on Cathode
            translate([0, 0, 0]) dimension_text("Area: 20 cm^2");
            translate([0, 10, electrode_radius + 5]) dimension_text("Thickness: 1.0 mm", 5);
        }

        // --- Layer 7: Cathode Cover ---
        translate([0, y7, 0]) {
            part7_cathode_cover();
            translate([outer_width_x/2 + 20, 0, 0]) label_text("Part 7: Cathode Cover");
            
            // Note: Rhomboid total volume annotation
            translate([0, 0, -outer_height_z/2 - 30]) dimension_text("Total internal volume: 300 mL (Rhomboid)", 7);
        }
    }
}

// Execute Assembly
reactor_assembly();