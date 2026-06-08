// ==============================================================================
// Global Parameters (物理参数定义)
// 根据文献第8页: "circles with a diameter of 80 mm", "eight 6 mm diameter holes"
// "1 mm thick FKM diaphragm", "3 mm thick EPDM diaphragm", "rod_6mm"
// ==============================================================================

flange_od = 80;             // 反应器腔体及隔膜的外径 (Outer diameter)
bolt_circle_d = 65;         // 螺栓孔分布的圆直径 (Bolt circle diameter)
bolt_hole_d = 6;            // 螺栓孔直径 (Bolt hole diameter)
inner_cavity_d = 50;        // 内部流体腔室直径 (Inner cavity diameter)
chamber_thickness = 15;     // 3D打印主腔室的厚度 (Chamber thickness)
top_chamber_h = 40;         // 顶部腔室高度 (Top chamber height)

ed_thickness = 1;           // 电解液隔膜厚度 (Electrolyte diaphragm thickness, 1mm FKM)
wfd_thickness = 3;          // 工作液隔膜厚度 (Working fluid diaphragm thickness, 3mm EPDM)

rod_d = 6;                  // 连杆直径 (Rod diameter, 6mm)
rod_l = 100;                // 连杆展示长度 (截取展示，文献实际为375mm)

text_size = 3.5;            // 标注字体大小 (Annotation text size)
text_thickness = 1;         // 标注字体厚度 (Annotation text extrusion)

$fn = 60;                   // 圆柱体平滑度控制

// ==============================================================================
// Helper Modules (辅助模块)
// ==============================================================================

// Compliance: SOP-Section-1.1
module bolt_holes(thickness) {
    // 生成8个6mm直径的圆孔 (按照文献第8页描述)
    for(i = [0 : 45 : 359]) {
        rotate([0, 0, i])
        translate([bolt_circle_d/2, 0, -1])
        cylinder(d=bolt_hole_d, h=thickness+2);
    }
}

// Compliance: SOP-Section-1.2
module annotation_label(text_str, pos) {
    // 在指定坐标生成3D文本标注
    translate(pos)
    color("red")
    linear_extrude(height=text_thickness)
    text(text_str, size=text_size, valign="center", halign="left");
}

// ==============================================================================
// Core Component Modules (核心部件模块)
// ==============================================================================

// Compliance: SOP-Section-2.1
module electrolyte_chamber() {
    // Part1: 底部的电解液腔室 (Electrolyte Chamber)
    color("lightgray")
    difference() {
        union() {
            cylinder(d=flange_od, h=chamber_thickness);
            // 进出口连接管底座
            translate([0, -flange_od/2, chamber_thickness/2])
                rotate([90, 0, 0]) cylinder(d=12, h=10);
        }
        // 内部流体空间
        translate([0, 0, chamber_thickness/2])
            cylinder(d=inner_cavity_d, h=chamber_thickness/2 + 1);
        bolt_holes(chamber_thickness);
    }
}

// Compliance: SOP-Section-2.2
module electrolyte_diaphragm() {
    // Part2: 电解液隔膜 (1mm FKM, 无中心孔)
    color("darkslategray")
    difference() {
        cylinder(d=flange_od, h=ed_thickness);
        bolt_holes(ed_thickness);
    }
}

// Compliance: SOP-Section-2.3
module working_fluid_chamber() {
    // Part3: 工作液腔室 (Working Fluid Chamber)
    color("lightgray")
    difference() {
        union() {
            cylinder(d=flange_od, h=chamber_thickness);
            // 工作液充注口
            translate([flange_od/2, 0, chamber_thickness/2])
                rotate([0, 90, 0]) cylinder(d=12, h=10);
        }
        // 贯穿的内部空腔
        translate([0, 0, -1]) 
            cylinder(d=inner_cavity_d, h=chamber_thickness + 2);
        bolt_holes(chamber_thickness);
    }
}

// Compliance: SOP-Section-2.4
module working_fluid_diaphragm() {
    // Part4: 工作液隔膜 (3mm EPDM, 带中心连杆孔)
    color("black")
    difference() {
        cylinder(d=flange_od, h=wfd_thickness);
        bolt_holes(wfd_thickness);
        // 中心孔用于穿过rod_6mm
        translate([0, 0, -1]) 
            cylinder(d=rod_d, h=wfd_thickness + 2);
    }
}

// Compliance: SOP-Section-2.5
module top_chamber() {
    // Part5: 顶部腔室 (Top Chamber, 起导向和密封作用)
    color("lightgray")
    difference() {
        union() {
            cylinder(d=flange_od, h=10);
            translate([0, 0, 10]) 
                cylinder(d1=flange_od, d2=30, h=top_chamber_h - 10);
        }
        // 内部空腔与中心孔
        translate([0, 0, -1]) 
            cylinder(d1=inner_cavity_d, d2=rod_d + 4, h=top_chamber_h - 5);
        translate([0, 0, -1]) 
            cylinder(d=rod_d + 1, h=top_chamber_h + 2);
        bolt_holes(10);
    }
}

// Compliance: SOP-Section-2.6
module driving_rod() {
    // Part6: 驱动连杆
    color("silver")
    cylinder(d=rod_d, h=rod_l);
}

// ==============================================================================
// Decoupled Assembly Module (解耦装配与标注模块)
// ==============================================================================

// Compliance: SOP-Section-3.1
module reactor_assembly() {
    // 计算每层的Z轴高度 (无间隙贴合装配)
    z1 = 0;
    z2 = z1 + chamber_thickness;
    z3 = z2 + ed_thickness;
    z4 = z3 + chamber_thickness;
    z5 = z4 + wfd_thickness;
    
    // Y轴方向的标注偏移量
    label_offset_y = 0;
    label_offset_x = flange_od/2 + 15;

    // --- Part 1: Electrolyte Chamber ---
    translate([0, 0, z1]) {
        electrolyte_chamber();
        annotation_label("Part1: electrolyte_chamber", [label_offset_x, label_offset_y, chamber_thickness/2]);
        annotation_label("Dia: 80mm", [label_offset_x, label_offset_y - 5, chamber_thickness/2]);
    }
    
    // --- Part 2: Electrolyte Diaphragm ---
    translate([0, 0, z2]) {
        electrolyte_diaphragm();
        annotation_label("Part2: electrolyte_diaphragm", [label_offset_x, label_offset_y, ed_thickness/2]);
        annotation_label("Thickness: 1mm (FKM)", [label_offset_x, label_offset_y - 5, ed_thickness/2]);
    }
    
    // --- Part 3: Working Fluid Chamber ---
    translate([0, 0, z3]) {
        working_fluid_chamber();
        annotation_label("Part3: working_fluid_chamber", [label_offset_x, label_offset_y, chamber_thickness/2]);
    }
    
    // --- Part 4: Working Fluid Diaphragm ---
    translate([0, 0, z4]) {
        working_fluid_diaphragm();
        annotation_label("Part4: working_fluid_diaphragm", [label_offset_x, label_offset_y, wfd_thickness/2]);
        annotation_label("Thickness: 3mm (EPDM)", [label_offset_x, label_offset_y - 5, wfd_thickness/2]);
    }
    
    // --- Part 5: Top Chamber ---
    translate([0, 0, z5]) {
        top_chamber();
        annotation_label("Part5: top_chamber", [label_offset_x, label_offset_y, 10]);
    }
    
    // --- Part 6: Driving Rod ---
    translate([0, 0, z4]) { // 连杆固定在工作液隔膜(Part4)处向上延伸
        driving_rod();
        annotation_label("Part6: rod_6mm", [-label_offset_x - 10, label_offset_y, rod_l/2]);
        annotation_label("Dia: 6mm", [-label_offset_x - 10, label_offset_y - 5, rod_l/2]);
    }
}

// ==============================================================================
// Execution (执行调用)
// ==============================================================================

// 渲染完整反应器模型及旁边对应的文献尺寸和零件组装标注
reactor_assembly();