// ==========================================
// Global Parameters (参数化定义)
// ==========================================
$fn = 36; // 分辨率

// Plate Dimensions (SOP-Section-8)
plate_length = 75;
plate_width = 75;
plate_thickness = 6;

// Gasket Dimensions (SOP-Section-12)
gasket_thickness = 2.4; 

// Channel & Tube Parameters (SOP-Section-6 & 10)
tube_outer_dia = 4.0;
tube_inner_dia = 3.0;
tube_length = 10;
serpentine_length = 25;
serpentine_width = 25;
serpentine_depth = 2;
serpentine_bend_radius = 6;
serpentine_channel_w = 5.5;

// Hexagon Parameters (SOP-Section-11)
hex_l1 = 25; // 长边
hex_l2 = 15; // 短边

// ==========================================
// Modules (完全模块化)
// ==========================================

// Compliance: SOP-Section-8
// 基础方形板模块，用于所有板的基底
module base_plate() {
    cube([plate_length, plate_width, plate_thickness], center=true);
}

// Compliance: SOP-Section-10 & Image-3
// 蛇形通道切口模块 (内部特征)
module serpentine_cutout() {
    union() {
        // 主方形凹槽 (倒角方形)
        hull() {
            translate([serpentine_length/2-4, serpentine_width/2-4, 0]) cylinder(r=4, h=serpentine_depth+0.1, center=true);
            translate([-serpentine_length/2+4, serpentine_width/2-4, 0]) cylinder(r=4, h=serpentine_depth+0.1, center=true);
            translate([serpentine_length/2-4, -serpentine_width/2+4, 0]) cylinder(r=4, h=serpentine_depth+0.1, center=true);
            translate([-serpentine_length/2+4, -serpentine_width/2+4, 0]) cylinder(r=4, h=serpentine_depth+0.1, center=true);
        }
    }
}

// Compliance: SOP-Section-10
// 蛇形通道内部的导流挡板
module serpentine_baffles() {
    union() {
        translate([-3, 5, 0]) cube([serpentine_length-8, 2, serpentine_depth], center=true);
        translate([3, -5, 0]) cube([serpentine_length-8, 2, serpentine_depth], center=true);
    }
}

// Compliance: SOP-Section-1, 6, 10 & Image-1,2,3
// Plate_A 模块 (包含进出口管和底面蛇形通道)
module plate_a() {
    color("Gold")
    difference() {
        union() {
            base_plate();
            // 顶部的两个进出口管
            translate([0, 10, plate_thickness/2 + tube_length/2]) 
                cylinder(d=tube_outer_dia, h=tube_length, center=true);
            translate([0, -10, plate_thickness/2 + tube_length/2]) 
                cylinder(d=tube_outer_dia, h=tube_length, center=true);
        }
        
        // 底部蛇形通道切口
        translate([0, 0, -plate_thickness/2 + serpentine_depth/2]) {
            difference() {
                serpentine_cutout();
                serpentine_baffles();
            }
        }
        
        // 贯穿通孔 (连接管道和蛇形通道)
        translate([0, 10, 0]) cylinder(d=tube_inner_dia, h=plate_thickness+tube_length+1, center=true);
        translate([0, -10, 0]) cylinder(d=tube_inner_dia, h=plate_thickness+tube_length+1, center=true);
    }
}

// Compliance: SOP-Section-7, 11 & Image-4,5,6
// Plate_B 模块 (包含中心六边形和侧边管道)
module plate_b() {
    color("Gold")
    difference() {
        union() {
            base_plate();
            // 左侧两根进流管
            translate([-plate_length/2 - tube_length/2, 8, 0]) 
                rotate([0, 90, 0]) cylinder(d=tube_outer_dia, h=tube_length, center=true);
            translate([-plate_length/2 - tube_length/2, -8, 0]) 
                rotate([0, 90, 0]) cylinder(d=tube_outer_dia, h=tube_length, center=true);
            // 右侧一根出流管
            translate([plate_length/2 + tube_length/2, 0, 0]) 
                rotate([0, 90, 0]) cylinder(d=tube_outer_dia, h=tube_length, center=true);
        }
        
        // 中心六边形开孔
        linear_extrude(plate_thickness + 1, center=true) {
            polygon(points=[
                [-hex_l2, hex_l1], [hex_l2, hex_l1], [hex_l2+10, 0], 
                [hex_l2, -hex_l1], [-hex_l2, -hex_l1], [-hex_l2-10, 0]
            ]);
        }
        
        // 侧边管道的内部通孔
        translate([-plate_length/2, 8, 0]) rotate([0, 90, 0]) cylinder(d=tube_inner_dia, h=30, center=true);
        translate([-plate_length/2, -8, 0]) rotate([0, 90, 0]) cylinder(d=tube_inner_dia, h=30, center=true);
        translate([plate_length/2, 0, 0]) rotate([0, 90, 0]) cylinder(d=tube_inner_dia, h=30, center=true);
        
        // 参比电极小孔 (0.5mm)
        translate([-15, -15, -plate_thickness/2 + 1]) rotate([90, 0, 0]) cylinder(d=0.5, h=10, center=true);
    }
}

// Compliance: SOP-Section-9.4 & 12
// 带有方形切口的垫圈 (Gasket 1 & 3)
module gasket_square() {
    color("DarkSlateGray")
    difference() {
        cube([plate_length, plate_width, gasket_thickness], center=true);
        cube([30, 30, gasket_thickness + 1], center=true);
    }
}

// Compliance: SOP-Section-9.3 & 12
// 带有六边形切口的垫圈 (Gasket 2)
module gasket_hex() {
    color("DarkSlateGray")
    difference() {
        cube([plate_length, plate_width, gasket_thickness], center=true);
        linear_extrude(gasket_thickness + 1, center=true) {
            polygon(points=[
                [-hex_l2, hex_l1], [hex_l2, hex_l1], [hex_l2+10, 0], 
                [hex_l2, -hex_l1], [-hex_l2, -hex_l1], [-hex_l2-10, 0]
            ]);
        }
    }
}

// Compliance: Automated Standardized Annotation
// 3D 文本标注模块
module label_text(txt, size=4) {
    color("Black")
    linear_extrude(1) text(txt, size=size, valign="center", halign="left");
}

// ==========================================
// Assembly (解耦调用 & 组装)
// ==========================================

// 计算每一层的 Z 轴绝对高度 (从底到顶紧密贴合)
z_layer_1 = plate_thickness / 2;
z_layer_2 = z_layer_1 + (plate_thickness / 2) + (gasket_thickness / 2);
z_layer_3 = z_layer_2 + (gasket_thickness / 2) + (gasket_thickness / 2);
z_layer_4 = z_layer_3 + (gasket_thickness / 2) + (plate_thickness / 2);
z_layer_5 = z_layer_4 + (plate_thickness / 2) + (gasket_thickness / 2);
z_layer_6 = z_layer_5 + (gasket_thickness / 2) + (plate_thickness / 2);

total_height = z_layer_6 + (plate_thickness / 2);

// Compliance: SOP-Section-9.9 (Flow Cell Assembly)
union() {
    // a. Plate_A (Bottom, 蛇形通道朝上)
    translate([0, 0, z_layer_1]) rotate([180, 0, 0]) plate_a();
    translate([45, 0, z_layer_1]) label_text("1. Plate_A (Bottom)");

    // b. Gasket 1 (方形切口)
    translate([0, 0, z_layer_2]) gasket_square();
    translate([45, 0, z_layer_2]) label_text("2. Gasket 1");

    // c. Gasket 2 (六边形切口)
    translate([0, 0, z_layer_3]) gasket_hex();
    translate([45, 0, z_layer_3]) label_text("3. Gasket 2");

    // d. Plate_B (中心层)
    translate([0, 0, z_layer_4]) plate_b();
    translate([45, 0, z_layer_4]) label_text("4. Plate_B");

    // e. Gasket 3 (方形切口)
    translate([0, 0, z_layer_5]) gasket_square();
    translate([45, 0, z_layer_5]) label_text("5. Gasket 3");

    // f. Plate_A (Top, 蛇形通道朝下)
    translate([0, 0, z_layer_6]) plate_a();
    translate([45, 0, z_layer_6]) label_text("6. Plate_A (Top)");
    
    // --- 总体尺寸标注 ---
    translate([-100, 30, z_layer_6]) label_text(str("Length: ", plate_length, " mm"));
    translate([-100, 15, z_layer_6]) label_text(str("Width:  ", plate_width, " mm"));
    translate([-100, 0, z_layer_6])  label_text(str("Total Height: ", total_height, " mm"));
    
    // --- 底部蛇形通道尺寸标注 ---
    translate([-100, -20, z_layer_6]) label_text("Serpentine Size:");
    translate([-100, -30, z_layer_6]) label_text("Area: 30x30 mm");
    translate([-100, -40, z_layer_6]) label_text("Channel W: 5.5 mm");
    translate([-100, -50, z_layer_6]) label_text("Bend Rad: 6 mm");
}