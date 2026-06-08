// ==========================================
// Global Parameters (参数化定义)
// ==========================================
$fn = 100;                      // 圆柱体平滑度

// Part 1: Micromonolithic Cell 参数
cell_total_length = 40.0;       // 核心电池总长度 (为了展现完整模型，使其比活性区长)
cell_od = 2.6;                  // 核心电池外径 (参考资料 3)
channel_od = 0.85;              // 内部通道直径 (参考资料 3)
layer_thickness = 0.15;         // 三层结构(内电极/电解质/外电极)的单层演示厚度 (参考资料 1 & 9)

// Part 2: Catalyst Bed 参数
active_length = 20.0;           // 活性区域长度 (参考资料 2 & 4)
catalyst_radial_depth = 3.0;    // 催化剂床径向厚度 (参考资料 6)
catalyst_od = cell_od + (2 * catalyst_radial_depth); // 催化剂床总外径: 2.6 + 2*3 = 8.6 mm

// ==========================================
// Modules (完全模块化)
// ==========================================

// Compliance: SOP-Section-1.1 (Micromonolithic Cell Core Modularity)
module part1_micromonolithic_cell() {
    // 组装具有三层结构的核心管以及六孔通道 (Six-bore tube-in-orifice)
    union() {
        // Layer 3: Outer electrode (Positrode / Anode)
        color("darkgray")
        difference() {
            cylinder(h=cell_total_length, d=cell_od, center=true);
            cylinder(h=cell_total_length+1, d=cell_od-(2*layer_thickness), center=true);
        }

        // Layer 2: Middle dense YSZ8 electrolyte membrane
        color("lightgreen")
        difference() {
            cylinder(h=cell_total_length, d=cell_od-(2*layer_thickness), center=true);
            cylinder(h=cell_total_length+1, d=cell_od-(4*layer_thickness), center=true);
        }

        // Layer 1: Inner electrode (Negtrode / Cathode) with 6-bore channels
        color("silver")
        difference() {
            cylinder(h=cell_total_length, d=cell_od-(4*layer_thickness), center=true);
            // 简单的单层平铺循环生成6个通道，避免复杂嵌套
            for(i = [0 : 5]) {
                rotate([0, 0, i * 60])
                translate([0.55, 0, 0]) // 放置在内部电极半径内
                cylinder(h=cell_total_length+2, d=channel_od*0.5, center=true); 
                // 注: 此处通道直径按比例进行了视觉缩小以防在微小空间内模型破损重叠
            }
        }
    }
}

// Compliance: SOP-Section-1.2 (Catalyst Bed Modularity)
module part2_catalyst_bed() {
    // 包裹在活性区域的SiC-diluted MNS催化剂床
    color("orange", 0.7) // 设置轻微透明度以增加工程立体感
    difference() {
        cylinder(h=active_length, d=catalyst_od, center=true);
        cylinder(h=active_length+1, d=cell_od, center=true);
    }
}

// Compliance: SOP-Section-2.1 (Standardized 3D Annotation Modularity)
module annotations() {
    // Part 1 标注及尺寸数值 (位于顶部)
    translate([0, 0, cell_total_length/2 + 2])
    color("black")
    text("Part1: Micromonolithic Cell (3-layer)", size=1.2, halign="center");

    translate([0, 0, cell_total_length/2 + 0.5])
    color("blue")
    text("Cell D = 2.6 mm", size=1.0, halign="center");
    
    translate([0, 0, cell_total_length/2 - 1.0])
    color("blue")
    text("Channel D < 1 mm (0.85 mm)", size=1.0, halign="center");

    // Part 2 标注及尺寸数值 (位于催化剂外侧壁面)
    translate([catalyst_od/2 + 1, 0, 0])
    rotate([90, 0, 90])
    color("black")
    text("Part2: SiC-diluted MNS Catalyst Bed", size=1.2, halign="center");

    translate([catalyst_od/2 + 1, 0, -2])
    rotate([90, 0, 90])
    color("red")
    text("Radial Depth = 3.0 mm", size=1.0, halign="center");

    translate([catalyst_od/2 + 1, 0, -4])
    rotate([90, 0, 90])
    color("red")
    text("Active Length = 20.0 mm", size=1.0, halign="center");
}

// ==========================================
// Assembly (解耦调用)
// ==========================================

// Compliance: SOP-Section-3.1 (Main Decoupled Assembly)
module reactor_assembly() {
    union() {
        part1_micromonolithic_cell();
        part2_catalyst_bed();
        annotations();
    }
}

// 最终执行装配
reactor_assembly();