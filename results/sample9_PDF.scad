// ==========================================
// Global Parameters (参数化定义)
// ==========================================

// Prototype 1 (Conventional Flow Cell) Parameters
p1_height = 217.6;
p1_width = 100; // Estimated from aspect ratio in Fig 2A
p1_total_thickness = 56.0;
p1_gap_thickness = 24.0;
p1_plate_thickness = (p1_total_thickness - p1_gap_thickness) / 2; // 16.0 mm
p1_hole_distance = 50.0;

// Prototype 2 (Centrifugal Flow Cell) Parameters
p2_width = 58.2;
p2_height = 51.5;
p2_gap_thickness = 24.0;
p2_plate_thickness = 22.2;

// Display & Font Parameters
text_size = 4;
text_thickness = 1;


// ==========================================
// Utility Modules (辅助模块)
// ==========================================

// Compliance: SOP-Section-2.2
module 3d_annotation(txt, pos, rot=[0,0,0], col="red", sz=text_size) {
    translate(pos)
    rotate(rot)
    color(col)
    linear_extrude(text_thickness)
    text(txt, size=sz, valign="center", halign="center");
}

// Compliance: SOP-Section-2.2
module dimension_line(len, pos, rot=[0,0,0]) {
    translate(pos)
    rotate(rot)
    color("black")
    cylinder(h=len, r=0.5, center=true, $fn=12);
}


// ==========================================
// Prototype 1 Modules (图2A: 常规流反应器部件)
// ==========================================

// Compliance: SOP-Section-2.2
module p1_end_plate(is_front=true) {
    color("LightGray")
    difference() {
        // Main body
        cube([p1_width, p1_height, p1_plate_thickness], center=true);
        // Bolt holes distance 50mm
        for(y = [-p1_height/2 + 20 : p1_hole_distance : p1_height/2 - 20]) {
            translate([p1_width/2 - 10, y, 0]) cylinder(h=p1_plate_thickness+2, r=3, center=true, $fn=20);
            translate([-p1_width/2 + 10, y, 0]) cylinder(h=p1_plate_thickness+2, r=3, center=true, $fn=20);
        }
    }
    
    // Outer circular current collector covers
    if(is_front) {
        translate([0, 0, p1_plate_thickness/2 + 2.5])
        color("DimGray")
        cylinder(h=5, r=25, center=true, $fn=50);
        
        translate([0, p1_height/3, p1_plate_thickness/2 + 5])
        color("Silver")
        cylinder(h=10, r=6, center=true, $fn=30);
        
        translate([0, -p1_height/3, p1_plate_thickness/2 + 5])
        color("Silver")
        cylinder(h=10, r=6, center=true, $fn=30);
    }
}

// Compliance: SOP-Section-2.2
module p1_gap_frame() {
    color("Aqua", alpha=0.7)
    difference() {
        cube([p1_width, p1_height, p1_gap_thickness], center=true);
        // Inner flow cavity
        cube([p1_width-30, p1_height-20, p1_gap_thickness+2], center=true);
    }
}


// ==========================================
// Prototype 2 Modules (图2B: 离心流反应器部件)
// ==========================================

// Compliance: SOP-Section-2.2
module p2_end_plate() {
    color("Silver")
    difference() {
        cube([p2_width, p2_height, p2_plate_thickness], center=true);
        // Fastener holes
        translate([p2_width/2 - 5, p2_height/2 - 5, 0]) cylinder(h=50, r=2, center=true, $fn=15);
        translate([-p2_width/2 + 5, p2_height/2 - 5, 0]) cylinder(h=50, r=2, center=true, $fn=15);
        translate([p2_width/2 - 5, -p2_height/2 + 5, 0]) cylinder(h=50, r=2, center=true, $fn=15);
        translate([-p2_width/2 + 5, -p2_height/2 + 5, 0]) cylinder(h=50, r=2, center=true, $fn=15);
    }
    
    // Inlet/Outlet nozzle
    translate([0, p2_height/2 + 5, 0])
    color("DimGray")
    cylinder(h=10, r=4, center=true, $fn=30);
}

// Compliance: SOP-Section-2.2
module p2_gap_frame() {
    color("DeepSkyBlue", alpha=0.7)
    difference() {
        cube([p2_width, p2_height, p2_gap_thickness], center=true);
        // Central centrifugal swirl chamber
        cylinder(h=p2_gap_thickness+2, r=18, center=true, $fn=60);
    }
}


// ==========================================
// Assembly Modules (组装与标注解耦)
// ==========================================

// Compliance: SOP-Section-2.2
module assemble_prototype_1() {
    z_offset_p1 = (p1_plate_thickness/2 + p1_gap_thickness/2);
    
    union() {
        // Part 1: Front Plate
        translate([0, 0, z_offset_p1]) p1_end_plate(is_front=true);
        3d_annotation("Part 1: Front Plate", [p1_width/2 + 25, 0, z_offset_p1], col="blue");
        
        // Part 2: Inner Gap Frame
        translate([0, 0, 0]) p1_gap_frame();
        3d_annotation("Part 2: Membrane/Gap", [p1_width/2 + 25, 0, 0], col="blue");
        
        // Part 3: Back Plate
        translate([0, 0, -z_offset_p1]) p1_end_plate(is_front=false);
        3d_annotation("Part 3: Back Plate", [p1_width/2 + 25, 0, -z_offset_p1], col="blue");
        
        // --- 物理尺寸标注 (按图2A) ---
        // 1. 高度 217.6
        dimension_line(p1_height, [-p1_width/2 - 10, 0, 0]);
        3d_annotation("217.6 mm", [-p1_width/2 - 25, 0, 0], rot=[0, 0, 90]);
        
        // 2. 总厚度 56
        dimension_line(p1_total_thickness, [0, -p1_height/2 - 15, 0], rot=[0, 90, 0]);
        3d_annotation("56 mm", [0, -p1_height/2 - 25, 0]);
        
        // 3. 内部间隙厚度 24
        3d_annotation("24 mm", [-p1_width/2 + 15, -p1_height/2 - 10, 0]);
        
        // 4. 孔距 50
        dimension_line(p1_hole_distance, [p1_width/2 - 10, 0, z_offset_p1 + 10]);
        3d_annotation("50 mm", [p1_width/2 - 20, 0, z_offset_p1 + 10], rot=[0, 0, 90]);
        
        // Reactor Title
        3d_annotation("Prototype 1: Conventional Flow Cell", [0, p1_height/2 + 30, 0], col="black", sz=6);
    }
}

// Compliance: SOP-Section-2.2
module assemble_prototype_2() {
    z_offset_p2 = (p2_plate_thickness/2 + p2_gap_thickness/2);
    
    union() {
        // Part 1: Front Plate
        translate([0, 0, z_offset_p2]) p2_end_plate();
        3d_annotation("Part 1: Front Body", [p2_width/2 + 25, 0, z_offset_p2], col="darkgreen");
        
        // Part 2: Inner Gap Frame
        translate([0, 0, 0]) p2_gap_frame();
        3d_annotation("Part 2: GDE/Gap", [p2_width/2 + 25, 0, 0], col="darkgreen");
        
        // Part 3: Back Plate
        translate([0, 0, -z_offset_p2]) p2_end_plate();
        3d_annotation("Part 3: Back Body", [p2_width/2 + 25, 0, -z_offset_p2], col="darkgreen");
        
        // --- 物理尺寸标注 (按图2B) ---
        // 1. 宽度 58.2
        dimension_line(p2_width, [0, p2_height/2 + 15, z_offset_p2], rot=[0, 0, 90]);
        3d_annotation("58.2 mm", [0, p2_height/2 + 22, z_offset_p2]);
        
        // 2. 高度 51.5
        dimension_line(p2_height, [-p2_width/2 - 15, 0, z_offset_p2]);
        3d_annotation("51.5 mm", [-p2_width/2 - 25, 0, z_offset_p2], rot=[0, 0, 90]);
        
        // 3. 夹板厚度 22.2
        3d_annotation("22.2 mm", [-p2_width/2 + 10, -p2_height/2 - 15, z_offset_p2]);
        
        // 4. 间隙厚度 24
        3d_annotation("24 mm", [-p2_width/2 + 10, -p2_height/2 - 15, 0]);
        
        // Reactor Title
        3d_annotation("Prototype 2: Centrifugal Flow Cell", [0, p2_height/2 + 45, 0], col="black", sz=6);
    }
}


// ==========================================
// Final Decoupled Assembly (主场景组合)
// ==========================================

// Compliance: SOP-Section-2.2
module main_scene() {
    union() {
        // Prototype 1 placed on the left
        translate([-150, 0, 0])
        assemble_prototype_1();
        
        // Prototype 2 placed on the right
        translate([150, 0, 0])
        assemble_prototype_2();
    }
}

// Render the entire scene
main_scene();