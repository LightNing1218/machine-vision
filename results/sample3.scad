// ---------------------------------------------------------
// 3D-Printed Diaphragm Pulsator (文献核心装置复刻)
// 基于文献: Teenakul et al. - HardwareX 22 (2025)
// 参考章节: Section 5.4 & Figure 5
// ---------------------------------------------------------

$fn = 60; // 圆滑度

// --- 核心尺寸参数 (来自文中描述) ---
diaphragm_diameter = 80;      // 隔膜直径 80mm 
rod_diameter = 6;             // 连杆直径 6mm 
rod_length = 150;             // 连杆显示长度 (文中全长375mm，此处截取用于展示)
bolt_circle_diam = 70;        // 螺栓分布圆直径 (估算，基于80mm隔膜)
chamber_outer_diam = 90;      // 腔体外径 (估算)
chamber_height = 20;          // 单个腔体高度 (估算)
wall_thickness = 5;

// --- 颜色定义 ---
color_elec_chamber = "DarkSlateGray"; // SLA Printed (Resin)
color_fluid_chamber = "Silver";       // FDM Printed (PLA-CF)
color_top_chamber = "Silver";         // FDM Printed (PLA-CF)
color_diaphragm_1 = "Red";            // FKM (Electrolyte side)
color_diaphragm_2 = "Black";          // EPDM (Working fluid side)
color_rod = "Gold";                   // Stainless Steel
color_bolt = "LightGrey";

// --- 模块定义 ---

module M6_Bolt(length) {
    color(color_bolt) {
        cylinder(h=length, r=3); // M6杆
        translate([0,0,length]) cylinder(h=4, r=5.5, $fn=6); // 六角头
    }
}

module Diaphragm(color_name) {
    color(color_name)
    cylinder(h=1.5, r=diaphragm_diameter/2);
}

module Chamber_Ring(is_bottom=false) {
    difference() {
        union() {
            // 主体法兰环
            cylinder(h=chamber_height, r=chamber_outer_diam/2);
            // 底部腔体的安装耳 (Mounting Tabs) - 参照图4/5
            if (is_bottom) {
                translate([chamber_outer_diam/2 + 5, 0, chamber_height/2])
                cube([20, 30, chamber_height], center=true);
                translate([-(chamber_outer_diam/2 + 5), 0, chamber_height/2])
                cube([20, 30, chamber_height], center=true);
            }
        }
        // 内部空腔
        translate([0,0,-0.1])
        cylinder(h=chamber_height+0.2, r=diaphragm_diameter/2 - wall_thickness);
        
        // 8个螺栓孔 (参照 Figure 5)
        for(i=[0:45:360]) {
            rotate([0,0,i])
            translate([bolt_circle_diam/2, 0, -1])
            cylinder(h=chamber_height+2, r=3.2); // 6mm bolt clearance
        }
        
        // 侧面接口孔 (G1/8" Ports) - 参照 Figure 5
        rotate([0,0,90])
        translate([0, chamber_outer_diam/2-2, chamber_height/2])
        rotate([90,0,0])
        cylinder(h=10, r=4.5);
    }
}

module Top_Chamber() {
    // 顶部腔体 (锥形结构) - 参照 Figure 1b / Figure 4
    difference() {
        union() {
            // 底部法兰
            cylinder(h=10, r=chamber_outer_diam/2);
            // 锥形主体
            translate([0,0,10])
            cylinder(h=50, r1=chamber_outer_diam/2, r2=30);
            // 顶部开口
            translate([0,0,60])
            cylinder(h=5, r=30);
        }
        // 内部空腔
        translate([0,0,-0.1]) {
            cylinder(h=10, r=diaphragm_diameter/2 - wall_thickness);
            translate([0,0,10])
            cylinder(h=49, r1=diaphragm_diameter/2 - wall_thickness, r2=24);
            translate([0,0,59])
            cylinder(h=7, r=24); // 顶部开口
        }
        // 螺栓孔
        for(i=[0:45:360]) {
            rotate([0,0,i])
            translate([bolt_circle_diam/2, 0, -1])
            cylinder(h=15, r=3.2);
        }
    }
}

// --- 组装 (Assembly) ---

// 1. Electrolyte Chamber (最底层) [cite: 275]
color(color_elec_chamber)
Chamber_Ring(is_bottom=true);

// 2. Electrolyte Diaphragm (FKM) [cite: 276]
translate([0,0, chamber_height])
Diaphragm(color_diaphragm_1);

// 3. Working Fluid Chamber (中间层) [cite: 275]
translate([0,0, chamber_height + 1.5])
color(color_fluid_chamber)
Chamber_Ring(is_bottom=false);

// 4. Working Fluid Diaphragm (EPDM) + 连接杆组件 [cite: 276]
translate([0,0, chamber_height*2 + 1.5])
union() {
    Diaphragm(color_diaphragm_2);
    
    // 连杆 (Rod 6mm) 
    // 杆穿过膜片，并用垫圈螺母固定
    color(color_rod)
    translate([0,0, -10]) // 伸入一点
    cylinder(h=rod_length, r=rod_diameter/2);
    
    // 固定螺母示意
    color("DimGray")
    translate([0,0, 1.5])
    cylinder(h=3, r=8);
}

// 5. Top Chamber (顶层) [cite: 275]
translate([0,0, chamber_height*2 + 3.0])
color(color_top_chamber)
Top_Chamber();

// 6. 螺栓组 (8x M6 Bolts) [cite: 315]
for(i=[0:45:360]) {
    rotate([0,0,i])
    translate([bolt_circle_diam/2, 0, -5])
    M6_Bolt(length=chamber_height*2 + 10 + 20);
}

// --- 文字标注 ---
color("Black")
translate([chamber_outer_diam/2 + 25, 0, chamber_height/2])
text("Electrolyte Chamber", size=5);

color("Black")
translate([chamber_outer_diam/2 + 25, 0, chamber_height*1.5])
text("Working Fluid Chamber", size=5);

color("Black")
translate([chamber_outer_diam/2 + 25, 0, chamber_height*2 + 20])
text("Top Chamber", size=5);

color("Red")
translate([-chamber_outer_diam/2 - 60, 0, chamber_height])
text("<- FKM Diaphragm", size=5);

color("Black")
translate([-chamber_outer_diam/2 - 60, 0, chamber_height*2 + 3])
text("<- EPDM Diaphragm", size=5);