// ==============================================================================
// Global Parameters (参数化定义)
// ==============================================================================
nominal_coil_radius = 12.5;      // Cr,n: Nominal coil radius (mm)
nominal_pitch = 10.4;            // pn: Nominal pitch (mm)
coil_turns = 2.0;                // Number of coil rotations
tube_radius_min = 2.0;           // Cross-sectional point lower bound (mm)
tube_radius_max = 4.0;           // Cross-sectional point upper bound (mm)
tube_radius_nominal = 3.0;       // Standard tube radius (mm) for R1
inlet_fitting_od = 8.0;          // Inlet fitting outside diameter (mm)
outlet_fitting_od = 10.0;        // Outlet fitting outside diameter (mm)
fitting_length = 5.0;            // Length of the connection fittings (mm)

$fn = 36;                        // Mesh resolution (Keep moderate for static analysis)

// ==============================================================================
// Compliance: SOP-Section-2.2
// Module: 3D Text Annotation (3D标签生成模块)
// ==============================================================================
module annotation_text(label, text_size=1.5) {
    color("black")
    rotate([90, 0, 0]) // Make text stand upright facing the front camera
    linear_extrude(height=0.5)
    text(label, size=text_size, halign="center", valign="center");
}

// ==============================================================================
// Compliance: SOP-Section-2.2
// Module: Physical Dimension Marker (原位物理尺寸标注标尺)
// ==============================================================================
module dimension_marker(start_pt, end_pt, label, offset=[0,-2,0]) {
    color("red") {
        // Draw physical indicator line
        hull() {
            translate(start_pt) sphere(r=0.2);
            translate(end_pt) sphere(r=0.2);
        }
        // Place text strictly at the corresponding physical location
        translate((start_pt + end_pt)/2 + offset)
        annotation_text(label, 1.2);
    }
}

// ==============================================================================
// Compliance: SOP-Section-2.2
// Module: Fitting Unit (接头物理模块)
// ==============================================================================
module fitting_unit(od, h) {
    color("silver")
    cylinder(h=h, r=od/2, center=false);
}

// ==============================================================================
// Compliance: SOP-Section-2.2
// Module: Reactor Core - R1 Standard Coil (名义标准基准反应器)
// ==============================================================================
module reactor_core_r1() {
    steps = coil_turns * 60;
    color("lightblue")
    for(i=[0:steps-1]) {
        t1 = i * 360 / (steps/coil_turns);
        t2 = (i+1) * 360 / (steps/coil_turns);
        hull() {
            translate([nominal_coil_radius*cos(t1), nominal_coil_radius*sin(t1), nominal_pitch*(t1/360)]) 
                sphere(r=tube_radius_nominal);
            translate([nominal_coil_radius*cos(t2), nominal_coil_radius*sin(t2), nominal_pitch*(t2/360)]) 
                sphere(r=tube_radius_nominal);
        }
    }
}

// ==============================================================================
// Compliance: SOP-Section-2.2
// Module: Reactor Core - R2 Variable Cross-Section (可变截面反应器/含Pinches)
// ==============================================================================
module reactor_core_r2() {
    steps = coil_turns * 60;
    color("cyan")
    for(i=[0:steps-1]) {
        t1 = i * 360 / (steps/coil_turns);
        t2 = (i+1) * 360 / (steps/coil_turns);
        // Sinusoidal variation simulating the optimal "pinch" cross-sections
        rad1 = tube_radius_min + (tube_radius_max - tube_radius_min) * (0.5 + 0.5*sin(t1*4));
        rad2 = tube_radius_min + (tube_radius_max - tube_radius_min) * (0.5 + 0.5*sin(t2*4));
        
        hull() {
            translate([nominal_coil_radius*cos(t1), nominal_coil_radius*sin(t1), nominal_pitch*(t1/360)]) 
                sphere(r=rad1);
            translate([nominal_coil_radius*cos(t2), nominal_coil_radius*sin(t2), nominal_pitch*(t2/360)]) 
                sphere(r=rad2);
        }
    }
}

// ==============================================================================
// Compliance: SOP-Section-2.2
// Module: Reactor Core - R3 Variable Path and Cross-Section (可变路径与截面反应器)
// ==============================================================================
module reactor_core_r3() {
    steps = coil_turns * 60;
    color("aquamarine")
    for(i=[0:steps-1]) {
        t1 = i * 360 / (steps/coil_turns);
        t2 = (i+1) * 360 / (steps/coil_turns);
        
        // Cross section variation (Pinch)
        rad1 = tube_radius_min + (tube_radius_max - tube_radius_min) * (0.5 + 0.5*sin(t1*4));
        rad2 = tube_radius_min + (tube_radius_max - tube_radius_min) * (0.5 + 0.5*sin(t2*4));
        
        // Path variation (Radial mismatch Delta_rho up to +/- 3.5mm)
        path_r1 = nominal_coil_radius + 3.0*sin(t1*2);
        path_r2 = nominal_coil_radius + 3.0*sin(t2*2);
        
        // Axial height variation (Delta_z mismatch)
        z1 = nominal_pitch*(t1/360) + 1.0*sin(t1*3);
        z2 = nominal_pitch*(t2/360) + 1.0*sin(t2*3);
        
        hull() {
            translate([path_r1*cos(t1), path_r1*sin(t1), z1]) sphere(r=rad1);
            translate([path_r2*cos(t2), path_r2*sin(t2), z2]) sphere(r=rad2);
        }
    }
}

// ==============================================================================
// Compliance: SOP-Section-2.2
// Module: Independent Full Reactor Assembly (各个反应器完全组装体)
// ==============================================================================
module assembly_reactor_R1() {
    union() {
        // Top label
        translate([0, 0, 35]) annotation_text("Part 1: R1 (Nominal Coil)", 2);
        
        // Main Core
        reactor_core_r1();
        
        // Bottom Inlet Fitting (8mm OD)
        translate([nominal_coil_radius, 0, -fitting_length]) 
            fitting_unit(inlet_fitting_od, fitting_length);
            
        // Top Outlet Fitting (10mm OD)
        translate([nominal_coil_radius, 0, nominal_pitch * coil_turns]) 
            fitting_unit(outlet_fitting_od, fitting_length);
            
        // On-site Dimension Annotations (依据要求原位标注)
        dimension_marker([0,0,0], [nominal_coil_radius,0,0], "r=12.5mm", offset=[0,-2,0]);
        dimension_marker([nominal_coil_radius+4,0,0], [nominal_coil_radius+4,0,nominal_pitch], "Pitch=10.4mm", offset=[4,0,0]);
        dimension_marker([nominal_coil_radius, 0, -fitting_length/2], [nominal_coil_radius+8, 0, -fitting_length/2], "Inlet OD=8mm", offset=[6,0,0]);
    }
}

module assembly_reactor_R2() {
    union() {
        // Top label
        translate([0, 0, 35]) annotation_text("Part 2: R2 (Variable Cross-section)", 2);
        
        // Main Core
        reactor_core_r2();
        
        // Bottom Inlet Fitting
        translate([nominal_coil_radius, 0, -fitting_length]) 
            fitting_unit(inlet_fitting_od, fitting_length);
            
        // Top Outlet Fitting
        translate([nominal_coil_radius, 0, nominal_pitch * coil_turns]) 
            fitting_unit(outlet_fitting_od, fitting_length);
            
        // On-site Dimension Annotations (指出Pinch厚度位置)
        // Upper bound location (approx angle pointing to wide area)
        dimension_marker([-nominal_coil_radius-tube_radius_max,0, nominal_pitch*0.5], [-nominal_coil_radius,0, nominal_pitch*0.5], "r_max=4mm", offset=[-6,0,0]);
        // Lower bound location (approx angle pointing to tight area)
        dimension_marker([0, nominal_coil_radius, nominal_pitch*0.25], [0, nominal_coil_radius+tube_radius_min, nominal_pitch*0.25], "r_min=2mm", offset=[0,4,0]);
    }
}

module assembly_reactor_R3() {
    union() {
        // Top label
        translate([0, 0, 35]) annotation_text("Part 3: R3 (Variable Path & Section)", 2);
        
        // Main Core
        reactor_core_r3();
        
        // Bottom Inlet Fitting
        translate([nominal_coil_radius, 0, -fitting_length]) 
            fitting_unit(inlet_fitting_od, fitting_length);
            
        // Top Outlet Fitting
        translate([nominal_coil_radius, 0, nominal_pitch * coil_turns]) 
            fitting_unit(outlet_fitting_od, fitting_length);
            
        // On-site Dimension Annotations
        dimension_marker([0,0,nominal_pitch], [-nominal_coil_radius-3, 0, nominal_pitch], "Delta_rho = 3.5mm", offset=[0, -4, 0]);
        dimension_marker([nominal_coil_radius, 0, nominal_pitch * coil_turns + fitting_length/2], [nominal_coil_radius+10, 0, nominal_pitch * coil_turns + fitting_length/2], "Outlet OD=10mm", offset=[8,0,0]);
    }
}

// ==============================================================================
// Compliance: SOP-Section-2.2
// Decoupled Assembly (主干调用逻辑，解耦组合上述独立的部件)
// ==============================================================================
union() {
    // Render Part 1
    translate([0, 0, 0]) assembly_reactor_R1();
    
    // Render Part 2 (Offset by 40mm on X axis)
    translate([45, 0, 0]) assembly_reactor_R2();
    
    // Render Part 3 (Offset by 90mm on X axis)
    translate([90, 0, 0]) assembly_reactor_R3();
}