// Compliance: SOP-Section-2.2
// Global Parameters Definition
box_size = 70.0;                 // Overall square outer size (assumed based on cavity)
total_length = 58.2;             // Total thickness of the reactor (from literature drawing)
gap = 24.0;                      // Interelectrode gap (from literature)
chamber_dia = 51.5;              // Main internal cavity diameter (from literature)
tube_pitch = 22.2;               // Distance between the two inlet/outlet tubes
tube_dia = 6.0;                  // External diameter of tubes
tube_len = 15.0;                 // Length of external tubes
electrode_dia = 50.46;           // Diameter of 20 cm^2 electrodes
electrode_thick = 1.0;           // Thickness of the electrodes (GDE/Anode)
membrane_thick = 0.1;            // Thickness of the PEM membrane

// Derived parameters to exactly match the 58.2 mm total thickness and 24mm gap
chamber_thick = gap / 2;         // 12.0 mm per chamber block
end_plate_thick = (total_length - gap - 2 * electrode_thick) / 2; // 16.1 mm per end plate

// Compliance: SOP-Section-2.2
module end_plate() {
    // End block with an external protruding cap and inlet/outlet pipes
    difference() {
        union() {
            // Main square base
            translate([end_plate_thick/2, 0, 0])
                cube([end_plate_thick, box_size, box_size], center=true);
            
            // Outer round cap
            translate([0, 0, 0])
                rotate([0, -90, 0])
                    cylinder(h=10, d=50, $fn=50);
            
            // Gas/Liquid tubes
            translate([-10, 0, -8])
                rotate([0, -90, 0])
                    cylinder(h=tube_len, d=tube_dia, $fn=20);
            translate([-10, 0, 8])
                rotate([0, -90, 0])
                    cylinder(h=tube_len, d=tube_dia, $fn=20);
        }
        // Hollow pathways for the tubes
        translate([-26, 0, -8])
            rotate([0, -90, 0])
                cylinder(h=tube_len + 20, d=tube_dia - 2, $fn=20);
        translate([-26, 0, 8])
            rotate([0, -90, 0])
                cylinder(h=tube_len + 20, d=tube_dia - 2, $fn=20);
    }
}

// Compliance: SOP-Section-2.2
module electrode_unit() {
    // Plate anodes and GDE cathode (Thickness: 1.0 mm)
    translate([electrode_thick/2, 0, 0])
        rotate([0, 90, 0])
            cylinder(h=electrode_thick, d=electrode_dia, center=true, $fn=60);
}

// Compliance: SOP-Section-2.2
module flow_chamber() {
    // Chamber block accommodating the centrifugal flow pattern
    difference() {
        union() {
            // Main square base
            translate([chamber_thick/2, 0, 0])
                cube([chamber_thick, box_size, box_size], center=true);
            
            // Top fluid flow tubes
            translate([chamber_thick/2, box_size/2, tube_pitch/2])
                rotate([-90, 0, 0])
                    cylinder(h=tube_len, d=tube_dia, $fn=20);
            translate([chamber_thick/2, box_size/2, -tube_pitch/2])
                rotate([-90, 0, 0])
                    cylinder(h=tube_len, d=tube_dia, $fn=20);
        }
        // Main internal centrifugal cavity
        translate([chamber_thick/2, 0, 0])
            rotate([0, 90, 0])
                cylinder(h=chamber_thick + 2, d=chamber_dia, center=true, $fn=60);
        
        // Hollow pathways extending to the inner cavity
        translate([chamber_thick/2, box_size/2 - 10, tube_pitch/2])
            rotate([-90, 0, 0])
                cylinder(h=tube_len + 20, d=tube_dia - 2, $fn=20);
        translate([chamber_thick/2, box_size/2 - 10, -tube_pitch/2])
            rotate([-90, 0, 0])
                cylinder(h=tube_len + 20, d=tube_dia - 2, $fn=20);
    }
}

// Compliance: SOP-Section-2.2
module membrane_unit() {
    // Proton Exchange Membrane (PEM) centered in the reactor
    translate([membrane_thick/2, 0, 0])
        cube([membrane_thick, box_size, box_size], center=true);
}

// Compliance: SOP-Section-2.2
module dim_line(start_pt, end_pt, label_text, offset_vec, rot_vec) {
    // Helper module to draw dimensioning lines and measurements texts
    len_vec = norm([end_pt[0]-start_pt[0], end_pt[1]-start_pt[1], end_pt[2]-start_pt[2]]);
    
    color("black") {
        // Main structural line
        hull() {
            translate(start_pt) sphere(r=0.4, $fn=10);
            translate(end_pt) sphere(r=0.4, $fn=10);
        }
        // Border tick markings
        hull() {
            translate(start_pt - offset_vec*1.5) sphere(r=0.4, $fn=10);
            translate(start_pt + offset_vec*1.5) sphere(r=0.4, $fn=10);
        }
        hull() {
            translate(end_pt - offset_vec*1.5) sphere(r=0.4, $fn=10);
            translate(end_pt + offset_vec*1.5) sphere(r=0.4, $fn=10);
        }
    }
    
    // Label
    mid_pt = [ (start_pt[0]+end_pt[0])/2, (start_pt[1]+end_pt[1])/2, (start_pt[2]+end_pt[2])/2 ];
    translate(mid_pt + offset_vec * 3) {
        rotate(rot_vec) {
            color("black")
            linear_extrude(0.5)
                text(label_text, size=3.5, halign="center", valign="center");
        }
    }
}

// Compliance: SOP-Section-2.2
module part_label(x_pos, z_start, z_end, label_text) {
    // Helper module to tag each sequential part with a pointing line
    color("gray") hull() {
        translate([x_pos, 0, z_start]) sphere(r=0.4, $fn=10);
        translate([x_pos, 0, z_end]) sphere(r=0.4, $fn=10);
    }
    translate([x_pos, 0, z_end - 2]) {
        rotate([90, 0, 0]) {
            color("blue")
            linear_extrude(0.5)
                text(label_text, size=3, halign="center", valign="top");
        }
    }
}

// Compliance: SOP-Section-2.2
module all_dimensions() {
    // 58.2 mm Total Width
    dim_line([0, -42, 0], [total_length, -42, 0], "58.2 mm", [0, -1, 0], [90, 0, 0]);
    
    // 24 mm Interelectrode Gap
    dim_line([end_plate_thick + electrode_thick, 42, 0], [end_plate_thick + electrode_thick + gap, 42, 0], "24 mm", [0, 1, 0], [90, 0, 0]);
    
    // 51.5 mm Internal Cavity Dia
    dim_line([17.1, -chamber_dia/2, 40], [17.1, chamber_dia/2, 40], "51.5 mm", [0, 0, 1], [90, 0, 0]);
    
    // 22.2 mm Tube Pitch
    dim_line([23.1, 40, -tube_pitch/2], [23.1, 40, tube_pitch/2], "22.2 mm", [0, 1, 0], [90, 0, 0]);
}

// Compliance: SOP-Section-2.2
module all_labels() {
    part_label(8.05, -35, -55, "Part1: Left End Plate");
    part_label(16.60, -35, -65, "Part2: Left Electrode");
    part_label(23.10, -35, -55, "Part3: Left Chamber");
    part_label(29.15, -35, -65, "Part4: Membrane");
    part_label(35.10, -35, -55, "Part5: Right Chamber");
    part_label(41.60, -35, -65, "Part6: Right Electrode");
    part_label(50.15, -35, -55, "Part7: Right End Plate");
}

// Compliance: SOP-Section-2.2
// Decoupled Main Assembly Sequence
union() {
    // Part 1: Left End Plate
    translate([0, 0, 0]) 
        color("Silver") end_plate();
        
    // Part 2: Left Electrode (Cathode/GDE)
    translate([end_plate_thick, 0, 0]) 
        color("DimGray") electrode_unit();
        
    // Part 3: Left Flow Chamber (Provides 12mm of the gap)
    translate([end_plate_thick + electrode_thick, 0, 0]) 
        color("WhiteSmoke") flow_chamber();
        
    // Part 4: Central PEM Membrane
    translate([end_plate_thick + electrode_thick + chamber_thick, 0, 0]) 
        color("LightGoldenrodYellow", 0.8) membrane_unit();
        
    // Part 5: Right Flow Chamber (Provides 12mm of the gap)
    translate([end_plate_thick + electrode_thick + chamber_thick, 0, 0]) 
        color("WhiteSmoke") flow_chamber();
        
    // Part 6: Right Electrode (Anode)
    translate([end_plate_thick + electrode_thick + 2*chamber_thick, 0, 0]) 
        color("DimGray") electrode_unit();
        
    // Part 7: Right End Plate (Mirrored correctly at the total thickness bound)
    translate([total_length, 0, 0]) 
        mirror([1, 0, 0]) 
        color("Silver") end_plate();

    // Contextual annotations & 3D measurements
    all_dimensions();
    all_labels();
}