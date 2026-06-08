// Compliance: SOP-Section-2.1 Global Parameters
/* ==========================================================
 * GLOBAL PARAMETERS (物理参数定义区)
 * ========================================================== */

// Geometric Parameters (几何参数)
outer_width = 80.0;          // 反应器的外部正方形宽度（留出空间给螺丝和密封边缘）
inner_diameter = 51.5;       // [尺寸标注] 内部圆形腔体/流道直径
screw_dist = 58.2;           // [尺寸标注] 4个角上螺丝孔的中心距
electrode_hole_dist = 22.2;  // [尺寸标注] 中间两个突出电极连接孔的中心距
interelectrode_gap = 24.0;   // [尺寸标注] 极间距

screw_hole_dia = 5.0;        // 螺丝孔直径
fluid_port_dia = 10.5;       // 用于液体进出的孔道直径
fluid_port_dist = 50.75;     // 液体进出孔间的距离

// Thickness Parameters (各层厚度参数)
t_part1 = 17.1;
t_part2 = 1.0;
t_part3 = 12.0;
t_part4 = 1.0;
t_membrane = 0.5;
t_part5 = 1.0;
t_part6 = 12.0;
t_part7 = 1.0;
t_part8 = 17.1;

// Z-height Accumulation Calculations (Z轴高度堆叠计算)
z1 = 0;
z2 = z1 + t_part1;
z3 = z2 + t_part2;
z4 = z3 + t_part3;
z_mem = z4 + t_part4;
z5 = z_mem + t_membrane;
z6 = z5 + t_part5;
z7 = z6 + t_part6;
z8 = z7 + t_part7;
z_top = z8 + t_part8;

/* ==========================================================
 * MODULE DEFINITIONS (标准化模块定义区)
 * ========================================================== */

// Compliance: SOP-Section-2.2 Modularity and Parametrization
// 通用螺丝孔阵列模块
module screw_pattern(thickness) {
    for (x = [-screw_dist/2, screw_dist/2]) {
        for (y = [-screw_dist/2, screw_dist/2]) {
            translate([x, y, -1]) cylinder(h=thickness, d=screw_hole_dia, $fn=30);
        }
    }
}

// Compliance: SOP-Section-2.2 Modularity and Parametrization
// 端盖基座模块 (Part 1 & Part 8)
module base_plate() {
    union() {
        difference() {
            // 方形主盖
            translate([0, 0, t_part1/2]) cube([outer_width, outer_width, t_part1], center=true);
            screw_pattern(t_part1 + 2);
            // 内部圆柱凹槽：直径 51.5 (留出 5mm 作为底座硬壳，不完全打穿)
            translate([0, 0, 5]) cylinder(h=t_part1, d=inner_diameter, $fn=100);
        }
        // 突出的电极连接孔 (向下延伸到外侧)
        translate([electrode_hole_dist/2, 0, -5]) cylinder(h=10, d=11, $fn=50);
        translate([-electrode_hole_dist/2, 0, -5]) cylinder(h=10, d=11, $fn=50);
    }
}

// Compliance: SOP-Section-2.2 Modularity and Parametrization
// 密封垫/流场框架垫片模块 (Part 2, 4, 5, 7)
module gasket(thickness) {
    difference() {
        translate([0, 0, thickness/2]) cube([outer_width, outer_width, thickness], center=true);
        // 完全贯穿的内圆腔体
        translate([0, 0, -1]) cylinder(h=thickness+2, d=inner_diameter, $fn=100);
        screw_pattern(thickness+2);
    }
}

// Compliance: SOP-Section-2.2 Modularity and Parametrization
// 主反应腔体模块 (Part 3, 6)
module chamber(thickness) {
    difference() {
        translate([0, 0, thickness/2]) cube([outer_width, outer_width, thickness], center=true);
        translate([0, 0, -1]) cylinder(h=thickness+2, d=inner_diameter, $fn=100);
        screw_pattern(thickness+2);
        
        // 顶端两个液体进出孔径向通道 (Y轴正方向)
        translate([fluid_port_dist/2, 20, thickness/2]) rotate([-90,0,0]) cylinder(h=25, d=fluid_port_dia, $fn=50);
        translate([-fluid_port_dist/2, 20, thickness/2]) rotate([-90,0,0]) cylinder(h=25, d=fluid_port_dia, $fn=50);
    }
}

// Compliance: SOP-Section-2.2 Modularity and Parametrization
// 质子交换膜模块 (Membrane)
module membrane(thickness) {
    difference() {
        translate([0, 0, thickness/2]) cube([outer_width, outer_width, thickness], center=true);
        screw_pattern(thickness+2); // 只留螺丝孔，中心为实心膜分离物质
    }
}

/* ==========================================================
 * ANNOTATION DEFINITIONS (注释与标注模块)
 * ========================================================== */

// Compliance: SOP-Section-2.3 Standardization and Annotation
// 带指示线的侧边文字标注模块（阶梯式排列防止字体重叠）
module annotation_with_line(text_str, z_pos, label_offset=40, y_pos=0) {
    color("red") {
        translate([outer_width/2 + label_offset, y_pos, z_pos]) 
            linear_extrude(1) text(text_str, size=4, valign="center", halign="left");
        // 几何连接线
        hull() {
            translate([outer_width/2, 0, z_pos]) sphere(r=0.5, $fn=10);
            translate([outer_width/2 + label_offset - 2, y_pos, z_pos]) sphere(r=0.5, $fn=10);
        }
    }
}

// Compliance: SOP-Section-2.3 Standardization and Annotation
// 数值尺寸标注指示模块 (绘制图文中提到的四项数值)
module dimension_annotations() {
    // [1] 标注: 58.2 (孔距)
    color("blue") {
        translate([0, screw_dist/2 + 10, z_top + 10]) 
            linear_extrude(1) text("58.2", size=5, valign="center", halign="center");
        translate([-screw_dist/2, screw_dist/2, z_top + 5]) rotate([0,90,0]) cylinder(h=screw_dist, d=0.8, $fn=10);
        translate([-screw_dist/2, screw_dist/2, z_top + 3]) cylinder(h=4, d=0.8, $fn=10);
        translate([screw_dist/2, screw_dist/2, z_top + 3]) cylinder(h=4, d=0.8, $fn=10);
    }

    // [2] 标注: 51.5 (内部直径)
    color("blue") {
        translate([0, 0, z_top + 25]) 
            linear_extrude(1) text("51.5", size=5, valign="center", halign="center");
        translate([0, 0, z_top]) cylinder(h=22, d=0.8, $fn=10);
        translate([-inner_diameter/2, 0, z_top + 22]) rotate([0,90,0]) cylinder(h=inner_diameter, d=0.8, $fn=10);
    }

    // [3] 标注: 24 (极间距: 跨越左右两个12mm的流体室腔体高度)
    color("blue") {
        translate([-outer_width/2 - 20, 0, (z3+z7)/2]) 
            linear_extrude(1) text("24", size=5, valign="center", halign="right");
        translate([-outer_width/2 - 15, 0, z3]) cylinder(h=(z7-z3), d=0.8, $fn=10);
        translate([-outer_width/2 - 15, 0, z3]) rotate([0,90,0]) cylinder(h=15, d=0.8, $fn=10);
        translate([-outer_width/2 - 15, 0, z7]) rotate([0,90,0]) cylinder(h=15, d=0.8, $fn=10);
    }

    // [4] 标注: 22.2 (电极连接孔中心距)
    color("blue") {
        translate([0, -20, z_top + 10]) 
            linear_extrude(1) text("22.2", size=5, valign="center", halign="center");
        translate([-electrode_hole_dist/2, 0, z_top + 8]) rotate([0,90,0]) cylinder(h=electrode_hole_dist, d=0.8, $fn=10);
        translate([-electrode_hole_dist/2, 0, z_top + 5]) cylinder(h=6, d=0.8, $fn=10);
        translate([electrode_hole_dist/2, 0, z_top + 5]) cylinder(h=6, d=0.8, $fn=10);
    }
}

/* ==========================================================
 * MAIN ASSEMBLY (解耦组装及最终输出)
 * ========================================================== */

// Compliance: SOP-Section-2.4 Decoupled Assembly
// 主模型装配 (自下而上顺序累加，非解剖)
module flow_cell_assembly() {
    union() {
        // 第一层：Part 1
        translate([0,0,z1]) {
            color("darkgray") base_plate();
            annotation_with_line("Part 1", t_part1/2, 40, -30);
        }
        
        // 第二层：Part 2
        translate([0,0,z2]) {
            color("dimgray") gasket(t_part2);
            annotation_with_line("Part 2", t_part2/2, 40, -22);
        }
        
        // 第三层：Part 3
        translate([0,0,z3]) {
            color("silver") chamber(t_part3);
            annotation_with_line("Part 3", t_part3/2, 40, -14);
        }
        
        // 第四层：Part 4
        translate([0,0,z4]) {
            color("dimgray") gasket(t_part4);
            annotation_with_line("Part 4", t_part4/2, 40, -6);
        }
        
        // 第五层：Membrane
        translate([0,0,z_mem]) {
            color("olivedrab") membrane(t_membrane);
            annotation_with_line("Membrane", t_membrane/2, 40, 2);
        }
        
        // 第六层：Part 5
        translate([0,0,z5]) {
            color("dimgray") gasket(t_part5);
            annotation_with_line("Part 5", t_part5/2, 40, 10);
        }
        
        // 第七层：Part 6
        translate([0,0,z6]) {
            color("silver") chamber(t_part6);
            annotation_with_line("Part 6", t_part6/2, 40, 18);
        }
        
        // 第八层：Part 7
        translate([0,0,z7]) {
            color("dimgray") gasket(t_part7);
            annotation_with_line("Part 7", t_part7/2, 40, 26);
        }
        
        // 第九层：Part 8 (作为顶盖翻转盖住，其腔室朝下，电极孔朝上)
        translate([0,0,z8]) {
            translate([0,0,t_part8]) rotate([180,0,0]) color("darkgray") base_plate();
            annotation_with_line("Part 8", t_part8/2, 40, 34);
        }
        
        // 装载空间尺寸标注
        dimension_annotations();
    }
}

// Execute the renderer
flow_cell_assembly();