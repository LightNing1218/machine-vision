// ==========================================
// Global Parameters (物理参数定义)
// ==========================================

// Dimensions in mm
flange_od = 80;                 // Outer diameter of main chambers
flange_id = 45;                 // Inner diameter of fluid cavity
bolt_circle_d = 65;             // Bolt hole circle diameter
bolt_d = 6;                     // Bolt hole diameter for M6
num_bolts = 8;                  // Number of bolt holes

h_electrolyte_chamber = 20;     // Height of electrolyte chamber
h_working_fluid = 15;           // Height of working fluid chamber
t_diaphragm_1 = 1;              // Thickness of lower FKM diaphragm
t_diaphragm_2 = 3;              // Thickness of upper EPDM diaphragm

h_top_chamber_flange = 10;      // Flange thickness of top chamber
h_top_chamber_cyl = 60;         // Cylindrical body height of top chamber
top_chamber_od = 42;            // Outer diameter of top chamber body
top_chamber_id = 36;            // Inner diameter of top chamber body

rod_d = 6;                      // Actuator rod diameter
rod_h = 130;                    // Actuator rod length

cell_length = 50.00;            // Electrochemical cell inner length
cell_width = 40.00;             // Electrochemical cell inner width
cell_depth = 3.58;              // Electrochemical cell inner depth
cell_wall_thickness = 10;       // Cell outer wall thickness

// ==========================================
// Annotation Modules (标注系统模块)
// ==========================================

// Compliance: SOP-Section-1.1
module dimension_annotation(val_str, pos1, pos2, text_pos) {
    color("black") {
        // Drawing leader line
        hull() {
            translate(pos1) sphere(0.5, $fn=8);
            translate(pos2) sphere(0.5, $fn=8);
        }
        // Placing floating dimension value
        translate(text_pos) 
            linear_extrude(0.1) text(val_str, size=3, halign="center", valign="center");
    }
}

// Compliance: SOP-Section-1.2
module part_annotation(part_name, start_pos, end_pos) {
    color("blue") {
        // Drawing structural pointer
        hull() {
            translate(start_pos) sphere(0.5, $fn=8);
            translate(end_pos) sphere(0.5, $fn=8);
        }
        // Adding Part naming text
        translate([end_pos[0] + (end_pos[0]>start_pos[0]? 2:-2), end_pos[1], end_pos[2]]) 
            linear_extrude(0.1) text(part_name, size=3.5, halign=(end_pos[0]>start_pos[0]?"left":"right"), valign="center");
    }
}

// ==========================================
// Structural Modules (完全模块化的物理部件)
// ==========================================

// Compliance: SOP-Section-2.0
module bolt_holes(h_depth) {
    for(i = [0 : num_bolts - 1]) {
        angle = i * (360 / num_bolts);
        translate([bolt_circle_d/2 * cos(angle), bolt_circle_d/2 * sin(angle), -1])
            cylinder(h=h_depth, d=bolt_d, $fn=16);
    }
}

// Compliance: SOP-Section-2.1
module part1_electrolyte_chamber() {
    color("lightcoral")
    difference() {
        union() {
            // Main cylindrical base
            cylinder(h=h_electrolyte_chamber, d=flange_od, $fn=64);
            // Side mounting tabs
            translate([-65, -15, 0]) cube([130, 30, 10]);
        }
        // Inner cavity acting as pulse generator bowl
        translate([0, 0, h_electrolyte_chamber]) 
            scale([1, 1, 0.6]) sphere(d=flange_id, $fn=64);
        // Through holes
        bolt_holes(h_electrolyte_chamber+5);
        // Mounting tab fixation holes
        translate([-50, 0, -1]) cylinder(h=15, d=8, $fn=32);
        translate([50, 0, -1]) cylinder(h=15, d=8, $fn=32);
        // Liquid in/out ports
        translate([0, 0, h_electrolyte_chamber/2]) 
            rotate([90, 0, 0]) cylinder(h=flange_od+10, d=4, center=true, $fn=32);
    }
}

// Compliance: SOP-Section-2.2
module part2_electrolyte_diaphragm() {
    color("seagreen")
    difference() {
        cylinder(h=t_diaphragm_1, d=flange_od, $fn=64);
        bolt_holes(t_diaphragm_1+2);
    }
}

// Compliance: SOP-Section-2.3
module part3_working_fluid_chamber() {
    color("silver")
    difference() {
        cylinder(h=h_working_fluid, d=flange_od, $fn=64);
        // Central hollow for working fluid volume displacement
        translate([0, 0, -1]) cylinder(h=h_working_fluid+2, d=flange_id, $fn=64);
        bolt_holes(h_working_fluid+2);
        // Straight tube connection ports (G1/8 representation)
        translate([0, 0, h_working_fluid/2]) rotate([90, 0, 0]) 
            cylinder(h=flange_od+5, d=9.7, center=true, $fn=32);
    }
}

// Compliance: SOP-Section-2.4
module part4_working_fluid_diaphragm() {
    color("purple")
    difference() {
        cylinder(h=t_diaphragm_2, d=flange_od, $fn=64);
        bolt_holes(t_diaphragm_2+2);
        // Central penetration for rod_6mm
        translate([0, 0, -1]) cylinder(h=t_diaphragm_2+2, d=rod_d, $fn=32);
    }
}

// Compliance: SOP-Section-2.5
module part5_top_chamber() {
    color("skyblue")
    difference() {
        union() {
            cylinder(h=h_top_chamber_flange, d=flange_od, $fn=64);
            translate([0, 0, h_top_chamber_flange])
                cylinder(h=h_top_chamber_cyl, d=top_chamber_od, $fn=64);
            translate([0, 0, h_top_chamber_flange + h_top_chamber_cyl])
                cylinder(h=15, d1=top_chamber_od, d2=top_chamber_od-15, $fn=64);
        }
        // Inner containment volume
        translate([0, 0, -1]) cylinder(h=h_top_chamber_flange+h_top_chamber_cyl+2, d=top_chamber_id, $fn=64);
        translate([0, 0, h_top_chamber_flange+h_top_chamber_cyl])
            cylinder(h=16, d1=top_chamber_id, d2=top_chamber_id-15, $fn=64);
        bolt_holes(h_top_chamber_flange+2);
        // Top guide hole for rod
        translate([0, 0, h_top_chamber_flange+h_top_chamber_cyl+10])
            cylinder(h=10, d=rod_d+2, $fn=32);
    }
}

// Compliance: SOP-Section-2.6
module part6_rod() {
    color("gold")
    cylinder(h=rod_h, d=rod_d, $fn=32);
}

// Compliance: SOP-Section-2.7
module part7_electrochemical_cell() {
    color("dimgray")
    difference() {
        cube([cell_length + cell_wall_thickness*2, cell_width + cell_wall_thickness*2, 20], center=true);
        // Embedded 20 cm^2 inner rectangular channel compartment
        translate([0, 0, 10 - cell_depth/2]) 
            cube([cell_length, cell_width, cell_depth + 1], center=true);
        // Fluid transport routing
        rotate([0, 90, 0]) cylinder(h=100, d=4, center=true, $fn=32);
    }
}

// Compliance: SOP-Section-2.8
module part8_yoke() {
    color("orange")
    difference() {
        union() {
            cube([40, 20, 30], center=true);
            translate([15, 0, 0]) cube([20, 20, 15], center=true);
        }
        translate([-10, 0, 0]) cube([15, 25, 12], center=true);
        cylinder(h=40, d=rod_d, center=true, $fn=32);
    }
}

// Compliance: SOP-Section-2.9
module part9_rod_guide() {
    color("khaki")
    difference() {
        cube([25, 25, 25], center=true);
        cylinder(h=30, d=rod_d+1, center=true, $fn=32);
    }
}

// Compliance: SOP-Section-2.10
module part10_adjustable_crank() {
    color("cyan")
    difference() {
        cube([50, 20, 20], center=true);
        // Slider slot for crank radius configuration (0-20mm)
        translate([10, 0, 0]) cube([30, 25, 8], center=true);
    }
}

// Compliance: SOP-Section-2.11
module part11_motor_coupler() {
    color("magenta")
    difference() {
        cylinder(h=25, d=20, center=true, $fn=32);
        cylinder(h=30, d=5, center=true, $fn=32);
    }
}

// ==========================================
// Decoupled Assembly (模块组装与标注呈现)
// ==========================================

union() {
    // ---- Z-Axis Elevation Calculation ----
    z0 = 0;
    z1 = z0 + h_electrolyte_chamber;
    z2 = z1 + t_diaphragm_1;
    z3 = z2 + h_working_fluid;
    z4 = z3 + t_diaphragm_2;
    z_drive = z4 + 115;
    
    // ---------------- Diaphragm Pulsator Components ----------------
    
    translate([0, 0, z0]) {
        part1_electrolyte_chamber();
        part_annotation("Part1: electrolyte_chamber", [40, 0, 10], [70, 0, 10]);
        dimension_annotation("20mm Height", [42, 0, 0], [42, 0, h_electrolyte_chamber], [48, 0, 10]);
        dimension_annotation("DN04/06 Tube", [0, -40, 10], [0, -60, 10], [0, -65, 10]);
    }
    
    translate([0, 0, z1]) {
        part2_electrolyte_diaphragm();
        part_annotation("Part2: electrolyte_diaphragm", [40, 0, 0.5], [80, 20, 0.5]);
        dimension_annotation("1mm FKM Thickness", [-40, 0, 0.5], [-60, 0, 0.5], [-75, 0, 0.5]);
        dimension_annotation("8x 6mm Holes", [20, 20, 0.5], [40, 40, 10], [45, 45, 15]);
    }
    
    translate([0, 0, z2]) {
        part3_working_fluid_chamber();
        part_annotation("Part3: working_fluid_chamber", [40, 0, 7.5], [70, -20, 7.5]);
        dimension_annotation("15mm Height", [42, 0, 0], [42, 0, h_working_fluid], [48, 0, 7.5]);
    }
    
    translate([0, 0, z3]) {
        part4_working_fluid_diaphragm();
        part_annotation("Part4: working_fluid_diaphragm", [40, 0, 1.5], [80, -20, 1.5]);
        dimension_annotation("3mm EPDM Thickness", [-40, 0, 1.5], [-60, 0, 1.5], [-75, 0, 1.5]);
    }
    
    translate([0, 0, z4]) {
        part5_top_chamber();
        part_annotation("Part5: top_chamber", [20, 0, 30], [60, 20, 30]);
        dimension_annotation("40mm OD", [-21, 0, 20], [21, 0, 20], [0, 0, 23]);
    }
    
    // Actuator Rod placement
    translate([0, 0, z3]) {
        part6_rod();
        part_annotation("Part6: rod_6mm", [3, 0, 60], [30, 0, 60]);
        dimension_annotation("Diameter: 6mm", [-3, 0, 80], [3, 0, 80], [0, 0, 83]);
    }

    // ---------------- Drive Components ----------------
    
    translate([0, 0, z4 + 85]) {
        part9_rod_guide();
        part_annotation("Part9: Rod Guide", [10, 0, 0], [50, -20, 0]);
    }
    
    translate([0, 0, z_drive]) {
        part8_yoke();
        part_annotation("Part8: Yoke", [15, 0, 0], [45, 15, 0]);
    }
    
    translate([30, 0, z_drive]) {
        part10_adjustable_crank();
        part_annotation("Part10: Adjustable Crank", [0, 10, 0], [20, 30, 15]);
        dimension_annotation("Crank radius adjust: 0-20mm", [0, 0, 0], [0, 0, 15], [0, 0, 18]);
    }
    
    translate([65, 0, z_drive]) {
        part11_motor_coupler();
        part_annotation("Part11: Motor Coupler", [0, 10, 0], [20, 20, 15]);
    }

    // ---------------- Electrochemical Cell Components ----------------
    
    translate([160, 0, 10]) {
        part7_electrochemical_cell();
        part_annotation("Part7: Electrochemical cell", [0, 0, 15], [30, 40, 15]);
        // Bounding dimension specific drawing on the surface of cell
        dimension_annotation("40mm Width", [-cell_length/2, -cell_width/2, 10], [-cell_length/2, cell_width/2, 10], [-cell_length/2 - 15, 0, 10]);
        dimension_annotation("50mm Length", [-cell_length/2, -cell_width/2, 10], [cell_length/2, -cell_width/2, 10], [0, -cell_width/2 - 5, 10]);
        dimension_annotation("Depth: 3.58mm", [0, 0, 10], [0, 0, 10-cell_depth], [15, 0, 10]);
    }
}