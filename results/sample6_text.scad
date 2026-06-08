// =====================================================================
// Global Parameters (参数化定义)
// =====================================================================

// Base geometric parameters
reactor_width = 60;          // 反应器外部聚合物块的宽度
reactor_length = 60;         // 反应器外部聚合物块的长度
plate_thickness = 10;        // 上下夹具板的厚度

// Electrode parameters (文献指定：3 cm wide, 3 cm long)
electrode_width = 30;        
electrode_length = 30;       
electrode_thickness = 2;     

// Flow path and spacer parameters (文献指定：electrode distance 80 mm)
spacer_thickness = 80;       
channel_width = 10;          
channel_length = 40;         

// Fluidic connections
inlet_diameter = 2;          
outlet_diameter = 2;         

// Fasteners
screw_diameter = 4;          
hole_offset = 22;            

// =====================================================================
// Modules Definitions (完全模块化)
// =====================================================================

// Helper module: Centered XY, base at Z=0
module centered_block(w, l, h) {
    translate([0, 0, h/2])
        cube([w, l, h], center=true);
}

// Compliance: Ref-9 (Screws, bolts for reactor reinforcement)
module screw_hole(h) {
    cylinder(h=h+2, d=screw_diameter, center=false, $fn=30);
}

// Compliance: Ref-5, Ref-6, Ref-7 (T-junction, Teflon tubing, inlets)
module t_junction_channels() {
    // Main vertical channel feeding reactor
    cylinder(h=plate_thickness+2, d=inlet_diameter, $fn=20);
    // Two horizontal inlet channels meeting at T-junction
    translate([-15, 0, plate_thickness/2])
        rotate([0, 90, 0])
        cylinder(h=30, d=inlet_diameter, $fn=20);
    // Two inlet ports at the ends
    translate([-15, 0, plate_thickness/2])
        rotate([0, -90, 0])
        cylinder(h=5, d=inlet_diameter*2, $fn=20);
    translate([15, 0, plate_thickness/2])
        rotate([0, 90, 0])
        cylinder(h=5, d=inlet_diameter*2, $fn=20);
}

// Compliance: Ref-2, Ref-5 (Polymer block, Teflon/PEEK)
module top_plate() {
    difference() {
        centered_block(reactor_width, reactor_length, plate_thickness);
        
        // Subtract T-Junction
        t_junction_channels();
        
        // Subtract screw holes
        translate([hole_offset, hole_offset, -1]) screw_hole(plate_thickness);
        translate([-hole_offset, hole_offset, -1]) screw_hole(plate_thickness);
        translate([hole_offset, -hole_offset, -1]) screw_hole(plate_thickness);
        translate([-hole_offset, -hole_offset, -1]) screw_hole(plate_thickness);
    }
}

// Compliance: Ref-1, Ref-14 (ITO anode, 3 cm wide, 3 cm long)
module anode() {
    difference() {
        centered_block(electrode_width, electrode_length, electrode_thickness);
        // Central hole for flow
        translate([0, 0, -1]) cylinder(h=electrode_thickness+2, d=inlet_diameter, $fn=20);
    }
}

// Compliance: Ref-3, Ref-4, Ref-10 (Spacer, 80 mm distance, rectangular flow path)
module spacer() {
    difference() {
        centered_block(reactor_width, reactor_length, spacer_thickness);
        
        // Rectangular liquid flow path (channel)
        centered_block(channel_width, channel_length, spacer_thickness+2);
        
        // Subtract screw holes
        translate([hole_offset, hole_offset, -1]) screw_hole(spacer_thickness);
        translate([-hole_offset, hole_offset, -1]) screw_hole(spacer_thickness);
        translate([hole_offset, -hole_offset, -1]) screw_hole(spacer_thickness);
        translate([-hole_offset, -hole_offset, -1]) screw_hole(spacer_thickness);
    }
}

// Compliance: Ref-1, Ref-14 (Ag cathode, 3 cm wide, 3 cm long)
module cathode() {
    difference() {
        centered_block(electrode_width, electrode_length, electrode_thickness);
        // Central hole for flow
        translate([0, 0, -1]) cylinder(h=electrode_thickness+2, d=outlet_diameter, $fn=20);
    }
}

// Compliance: Ref-2 (Polymer block bottom)
module bottom_plate() {
    difference() {
        centered_block(reactor_width, reactor_length, plate_thickness);
        
        // Outlet channel
        translate([0, 0, -1]) cylinder(h=plate_thickness+2, d=outlet_diameter, $fn=20);
        
        // Subtract screw holes
        translate([hole_offset, hole_offset, -1]) screw_hole(plate_thickness);
        translate([-hole_offset, hole_offset, -1]) screw_hole(plate_thickness);
        translate([hole_offset, -hole_offset, -1]) screw_hole(plate_thickness);
        translate([-hole_offset, -hole_offset, -1]) screw_hole(plate_thickness);
    }
}

// Compliance: Ref-9 (Screws / Fasteners reinforcement)
module fasteners(total_height) {
    color("Silver") {
        translate([hole_offset, hole_offset, 0]) cylinder(h=total_height, d=screw_diameter-0.5, $fn=20);
        translate([-hole_offset, hole_offset, 0]) cylinder(h=total_height, d=screw_diameter-0.5, $fn=20);
        translate([hole_offset, -hole_offset, 0]) cylinder(h=total_height, d=screw_diameter-0.5, $fn=20);
        translate([-hole_offset, -hole_offset, 0]) cylinder(h=total_height, d=screw_diameter-0.5, $fn=20);
    }
}

// =====================================================================
// Annotation & Dimensioning (组件标注)
// =====================================================================

module 3d_text_label(txt, x, y, z) {
    translate([x, y, z])
    rotate([90, 0, 0])
    linear_extrude(1)
    text(txt, size=4, valign="center", halign="left");
}

module 3d_dimension_label(txt, x, y, z, rot=[90,0,0]) {
    color("Red")
    translate([x, y, z])
    rotate(rot)
    linear_extrude(1)
    text(txt, size=4, valign="center", halign="center");
}

module annotations() {
    // 按照文献逻辑，从上到下或者从底到顶标注。这里从上到下进行组件标注。
    
    // Part 1
    color("Black") 3d_text_label("Part 1: Top PEEK Block (Inlets & T-Junction)", 35, 0, plate_thickness*1.5 + electrode_thickness*2 + spacer_thickness);
    
    // Part 2
    color("Black") 3d_text_label("Part 2: ITO Anode", 35, 0, plate_thickness + spacer_thickness + electrode_thickness*1.5);
    
    // Part 3
    color("Black") 3d_text_label("Part 3: FEP Spacer / Flow Path", 35, 0, plate_thickness + electrode_thickness + spacer_thickness/2);
    
    // Part 4
    color("Black") 3d_text_label("Part 4: Ag Cathode", 35, 0, plate_thickness + electrode_thickness/2);
    
    // Part 5
    color("Black") 3d_text_label("Part 5: Bottom PEEK Block", 35, 0, plate_thickness/2);
    
    // 物理尺寸标注 (Dimensions based on excerpts)
    
    // Anode Width Dimension (3 cm -> 30 mm)
    3d_dimension_label("30 mm", 0, -20, plate_thickness + spacer_thickness + electrode_thickness*1.5);
    
    // Cathode Width Dimension (3 cm -> 30 mm)
    3d_dimension_label("30 mm", 0, -20, plate_thickness + electrode_thickness/2);
    
    // Spacer / Electrode Distance (80 mm)
    3d_dimension_label("80 mm Gap", -40, 0, plate_thickness + electrode_thickness + spacer_thickness/2, [90, 0, 90]);
}

// =====================================================================
// Decoupled Assembly (解耦调用与组装)
// =====================================================================

module reactor_assembly() {
    // Z-level tracking
    z_bottom = 0;
    z_cathode = z_bottom + plate_thickness;
    z_spacer = z_cathode + electrode_thickness;
    z_anode = z_spacer + spacer_thickness;
    z_top = z_anode + electrode_thickness;
    
    total_h = z_top + plate_thickness;

    // Assembling components with strict alignment
    union() {
        // Part 5
        translate([0, 0, z_bottom])
            color("DarkSlateGray") bottom_plate();
            
        // Part 4
        translate([0, 0, z_cathode])
            color("Silver") cathode();
            
        // Part 3
        translate([0, 0, z_spacer])
            color("White", alpha=0.9) spacer();
            
        // Part 2
        translate([0, 0, z_anode])
            color("LightBlue", alpha=0.8) anode();
            
        // Part 1
        translate([0, 0, z_top])
            color("DarkSlateGray") top_plate();
            
        // Fasteners
        fasteners(total_h);
        
        // Annotations
        annotations();
    }
}

// Render the final assembly
reactor_assembly();