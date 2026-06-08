/* ==========================================================
   Global Parameters (参数化定义)
   ========================================================== */
plate_length = 75.0;            // 反应器板长度 (mm)
plate_width = 75.0;             // 反应器板宽度 (mm)
plate_thickness = 6.0;          // 反应器板厚度 (mm)
tube_length = 10.0;             // 单侧入口管突出长度 (mm)
hole_diameter = 3.0;            // 流体孔直径 (mm)
screw_hole_diameter = 4.0;      // 螺丝孔直径 (mm)
gasket_thickness = 1.0;         // 橡胶垫片及电极层厚度 (mm)
membrane_thickness = 0.5;       // 隔膜厚度 (mm)
hex_radius = 20.0;              // E板中心六边形外接圆半径 (mm)
serpentine_depth = 3.0;         // F板蛇形流道深度 (mm)

/* ==========================================================
   Helper Modules (辅助模块)
   ========================================================== */

// Compliance: Prompt-Annotation
// 生成 3D 文本标签的标准化模块
module text_annotation(text_str, pos, text_color="red") {
    translate(pos)
    color(text_color)
    linear_extrude(1.0)
    text(text_str, size=3, valign="center", halign="left", $fn=16);
}

// Compliance: Ref-1, Ref-6, Ref-7
// 板材周边 8 个用于螺丝固定的孔
module perimeter_holes() {
    holes = [
        [5, 5], [37.5, 5], [75-5, 5],
        [5, 37.5],         [75-5, 37.5],
        [5, 75-5], [37.5, 75-5], [75-5, 75-5]
    ];
    for (pt = holes) {
        translate([pt[0], pt[1], -1])
        cylinder(d=screw_hole_diameter, h=plate_thickness + 2, $fn=16);
    }
}

/* ==========================================================
   Component Modules (物理部件模块 - Strict Modularity)
   ========================================================== */

// Compliance: Ref-7, Ref-8
// Plate_F: 带蛇形流道和首尾开孔的底/顶板
module plate_F_core() {
    difference() {
        // 主体
        cube([plate_width, plate_length, plate_thickness]);
        
        // 周边螺丝孔
        perimeter_holes();
        
        // 蛇形流道槽 (避免复杂循环，直接明确结构)
        translate([20, 20, plate_thickness - serpentine_depth]) cube([5, 35, serpentine_depth + 1]);
        translate([35, 20, plate_thickness - serpentine_depth]) cube([5, 35, serpentine_depth + 1]);
        translate([50, 20, plate_thickness - serpentine_depth]) cube([5, 35, serpentine_depth + 1]);
        translate([20, 50, plate_thickness - serpentine_depth]) cube([20, 5, serpentine_depth + 1]);
        translate([35, 20, plate_thickness - serpentine_depth]) cube([20, 5, serpentine_depth + 1]);
        
        // 流道两端的 3.0mm 流体引入孔
        translate([22.5, 22.5, -1]) cylinder(d=hole_diameter, h=plate_thickness + 2, $fn=20);
        translate([52.5, 52.5, -1]) cylinder(d=hole_diameter, h=plate_thickness + 2, $fn=20);
    }
}

// Compliance: Ref-6, Ref-8
// Plate_E: 带六边形中空区及两侧进液管的中控板
module plate_E_core() {
    difference() {
        cube([plate_width, plate_length, plate_thickness]);
        perimeter_holes();
        // 中空六边形
        translate([plate_width/2, plate_length/2, -1])
        cylinder(r=hex_radius, h=plate_thickness+2, $fn=6);
    }
    
    // 对侧进液管 (总长度增加到 95mm -> 两端各延伸 10mm)
    translate([plate_width/2, 0, plate_thickness/2])
    rotate([-90, 0, 0])
    translate([0, 0, -tube_length])
    difference() {
        cylinder(d=6, h=tube_length, $fn=20);
        translate([0, 0, -1]) cylinder(d=hole_diameter, h=tube_length+2, $fn=20);
    }
    
    translate([plate_width/2, plate_length, plate_thickness/2])
    rotate([-90, 0, 0])
    difference() {
        cylinder(d=6, h=tube_length, $fn=20);
        translate([0, 0, -1]) cylinder(d=hole_diameter, h=tube_length+2, $fn=20);
    }
}

// Compliance: Ref-2, Ref-3, Ref-9
// 橡胶垫片(含电极层)，支持选择是否挖空中心
module gasket_layer(cutout=false) {
    color("darkslategray")
    difference() {
        cube([plate_width, plate_length, gasket_thickness]);
        if(cutout) {
            // 中心切除方形
            translate([plate_width/2 - 15, plate_length/2 - 15, -1])
            cube([30, 30, gasket_thickness + 2]);
        }
    }
}

// Compliance: Ref-9
// 铜箔胶带延伸出的"Tag"，用于连接外部
module copper_tape_tag() {
    color("orange")
    translate([-15, 30, 0])
    cube([15, 15, 0.2]); // 伸出反应器外部的铜箔
}

// Compliance: Ref-9
// 离子交换膜层
module membrane_layer() {
    color("yellow", 0.7)
    cube([plate_width, plate_length, membrane_thickness]);
}


/* ==========================================================
   Assembly & Annotation (解耦组装与文本标注)
   ========================================================== */

// Compliance: Ref-9, Prompt-Annotation
// 将各层堆叠组合，同时打上尺寸与部件信息的 3D Label
module reactor_assembly() {
    
    // a. Part 1: Plate_F
    color("lightgrey") plate_F_core();
    text_annotation("Part1: Plate_F", [85, 37.5, plate_thickness/2]);
    // 标注 F板孔径
    text_annotation("3.0 mm", [22.5, 10, plate_thickness/2], "blue"); 
    
    // b. Part 2: Rubber gasket + cathode + copper tape
    translate([0, 0, plate_thickness]) {
        gasket_layer(cutout=false);
        copper_tape_tag();
        text_annotation("Part2: Rubber gasket + cathode", [85, 37.5, gasket_thickness/2]);
    }
    
    // c. Part 3: Plate_E
    translate([0, 0, plate_thickness + gasket_thickness]) {
        color("silver") plate_E_core();
        text_annotation("Part3: Plate_E", [85, 37.5, plate_thickness/2]);
        // 标注 Plate E 带管总长 95mm (管子在 Y 轴上)
        text_annotation("95 mm", [plate_width/2 + 10, -5, plate_thickness/2], "blue");
    }
    
    // d. Part 4: Membrane
    translate([0, 0, plate_thickness*2 + gasket_thickness]) {
        membrane_layer();
        text_annotation("Part4: Membrane", [85, 37.5, membrane_thickness/2]);
    }
    
    // e. Part 5: Rubber gasket with center square removed
    translate([0, 0, plate_thickness*2 + gasket_thickness + membrane_thickness]) {
        gasket_layer(cutout=true);
        text_annotation("Part5: Rubber gasket (square cut)", [85, 37.5, gasket_thickness/2]);
    }
    
    // f. Part 6: Rubber gasket + anode + copper tape
    translate([0, 0, plate_thickness*2 + gasket_thickness*2 + membrane_thickness]) {
        gasket_layer(cutout=false);
        copper_tape_tag();
        text_annotation("Part6: Rubber gasket + anode", [85, 37.5, gasket_thickness/2]);
    }
    
    // g. Part 7: Plate_F
    translate([0, 0, plate_thickness*2 + gasket_thickness*3 + membrane_thickness]) {
        color("lightgrey") plate_F_core();
        text_annotation("Part7: Plate_F", [85, 37.5, plate_thickness/2]);
        // 标注 反应板基础厚度 6mm
        text_annotation("6 mm", [-15, 60, plate_thickness/2], "blue");
        // 标注 反应板长宽 75mm x 75mm
        text_annotation("75 mm", [37.5, 80, plate_thickness/2], "blue");
        text_annotation("75 mm", [-15, 37.5, plate_thickness/2], "blue");
    }
}

// 实例化最终模型 (Decoupled execution)
union() {
    reactor_assembly();
}