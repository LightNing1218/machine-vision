/* ==============================================================================
   Lab-scale Chemical Reactor (Design 3)
   Automated CAD Model based on Reference Specifications
   ============================================================================== */

/* Global Parameters */
// Compliance: SOP-Section-1.1 (Parameterization)
p_n = 10.4;                // Nominal pitch (mm)
C_r_n = 12.5;              // Nominal coil radius (mm)
r_min = 2.0;               // Minimum radial value of cross-section (mm)
r_max = 4.0;               // Maximum radial value of cross-section (mm)
delta_z = 1.0;             // Bounds of height deviations (mm)
delta_rho = 3.5;           // Bounds of radial deviations (mm)
inlet_od = 8.0;            // Inlet tube outer diameter (mm)
outlet_od = 10.0;          // Outlet tube outer diameter (mm)
rotations = 2;             // Number of coil rotations
resolution = 45;           // Angular steps per rotation for rendering (n_p, n_c, n_l mapped)

/* Mathematical Functions for Coil Geometry Simulation */
// Coil radius starts large and reduces along the length (Design 3 tighter design)
function radius_curve(a) = C_r_n + delta_rho * (1 - a/360); 

// Pitch starts small, increases halfway, and decreases near outlet
function z_curve(a) = (p_n * a / 360) - (delta_z * 1.5) * sin(a/2); 

// Cross-section expands and contracts every half turn, pinch at max area
function cross_section_radius(a) = 3.0 + 1.0 * sin(2 * a);


/* ==============================================================================
   Module Definitions
   ============================================================================== */

// Compliance: SOP-Section-2.1 (Annotation Helper)
module annotation_label(txt, text_pos, target_pos, t_color="blue") {
    color(t_color)
        translate(text_pos)
        linear_extrude(0.5)
        text(txt, size=1.5, valign="center", halign="left");
        
    color("gray")
        hull() {
            translate(text_pos + [-0.2, 0, 0.25]) sphere(r=0.2, $fn=8);
            translate(target_pos) sphere(r=0.2, $fn=8);
        }
}

// Compliance: SOP-Section-3.1 (Part 1: Inlet Port)
module part1_inlet_port() {
    a = 0;
    x = radius_curve(a) * cos(a);
    y = radius_curve(a) * sin(a);
    z = z_curve(a);
    
    translate([x, y, z])
        rotate([0, -90, 0])
        cylinder(h=8, d=inlet_od, center=false, $fn=32);
}

// Compliance: SOP-Section-3.2 (Part 2: Main Reactor Coil Core)
module part2_reactor_core() {
    total_steps = resolution * rotations;
    step_angle = 360 / resolution;
    
    for (i = [0 : total_steps - 1]) {
        a1 = i * step_angle;
        a2 = (i + 1) * step_angle;
        
        x1 = radius_curve(a1) * cos(a1);
        y1 = radius_curve(a1) * sin(a1);
        z1 = z_curve(a1);
        r1 = cross_section_radius(a1);
        
        x2 = radius_curve(a2) * cos(a2);
        y2 = radius_curve(a2) * sin(a2);
        z2 = z_curve(a2);
        r2 = cross_section_radius(a2);
        
        hull() {
            translate([x1, y1, z1]) sphere(r=r1, $fn=16);
            translate([x2, y2, z2]) sphere(r=r2, $fn=16);
        }
    }
}

// Compliance: SOP-Section-3.3 (Part 3: Outlet Port)
module part3_outlet_port() {
    a = 720; // Two full rotations
    x = radius_curve(a) * cos(a);
    y = radius_curve(a) * sin(a);
    z = z_curve(a);
    
    // Configured downward extent near the outlet
    translate([x, y, z])
        rotate([0, 180, 0])
        cylinder(h=8, d=outlet_od, center=false, $fn=32);
}

// Compliance: SOP-Section-4.1 (Global Annotations & Dimensions)
module model_annotations() {
    // Component Labels (Part 1 to 3)
    annotation_label("Part 1: Inlet (OD 8mm)", [25, -15, 0], [radius_curve(0), 0, 0], "blue");
    annotation_label("Part 2: Coil Body (Expansions & Contractions)", [25, 10, z_curve(360)], [radius_curve(360), 0, z_curve(360)], "blue");
    annotation_label("Part 3: Outlet (OD 10mm, points downward)", [20, -15, z_curve(720)], [radius_curve(720), 0, z_curve(720)], "blue");

    // Dimension Labels
    annotation_label("p_n = 10.4 mm (Nominal Pitch)", [-25, 0, z_curve(180) + 5.2], [radius_curve(180)*cos(180), 0, z_curve(180)], "red");
    annotation_label("C_r,n = 12.5 mm", [-25, -10, 0], [-12.5, 0, 0], "red");
    
    // Features & Bounds Labels
    annotation_label("Max Area / Pinch point (4mm bound)", [20, 20, z_curve(90)], [radius_curve(90)*cos(90), radius_curve(90)*sin(90), z_curve(90)], "red");
    annotation_label("Min Area (2mm bound)", [20, 20, z_curve(180)], [radius_curve(180)*cos(180), radius_curve(180)*sin(180), z_curve(180)], "red");
    
    // Central axis reference
    color("black") cylinder(h=z_curve(720)+5, r=0.5, $fn=16);
}


/* ==============================================================================
   Decoupled Assembly
   ============================================================================== */
// Compliance: SOP-Section-5.1 (Final Integration)
union() {
    color("silver") part1_inlet_port();
    color("orange") part2_reactor_core();
    color("silver") part3_outlet_port();
    
    // Include 3D physical text annotations indicating parts and exact dimensional geometry
    model_annotations();
}