/* 
 * ==============================================================================
 * CAD Automated Modeling: Lab-scale H-Type Electrolytic Cell
 * Reference: 3D Printed Cu-based Electrodes in H-cell configuration
 * ==============================================================================
 */

// ==============================================================================
// Global Parameters (物理参数定义区)
// ==============================================================================
$fn = 60; // 圆滑度

// 玻璃反应器参数 (H-Cell)
wall_thickness = 2.0;
cell_inner_radius = 20.0; // r=20mm, 面积约1256mm^2。高度65mm时约80mL
cell_outer_radius = cell_inner_radius + wall_thickness;
cell_height = 100.0;
bridge_outer_radius = 12.0;
bridge_inner_radius = 10.0;
bridge_length = 50.0;
frit_thickness = 4.0;

// 盖子参数
lid_radius = cell_outer_radius + 5;
lid_thickness = 6.0;

// 3D打印电极参数 (Reference Image B)
electrode_square_l = 10.0;
electrode_square_w = 10.0;
electrode_square_t = 1.0; // 依据图2(B)标示的 1 mm
electrode_stem_l = 20.0;
electrode_stem_w = 2.0;
electrode_stem_t = 1.0;

// ==============================================================================
// Component Modules (严格模块化定义区)
// ==============================================================================

// Compliance: SOP-Section-2.2-Compartment
module glass_compartment() {
    difference() {
        // 外壁
        cylinder(h=cell_height, r=cell_outer_radius, center=false);
        // 内腔 (顶部开口)
        translate([0, 0, wall_thickness])
            cylinder(h=cell_height, r=cell_inner_radius, center=false);
        // 侧边桥管接口开孔
        translate([0, 0, cell_height*0.3])
            rotate([0, 90, 0])
            cylinder(h=cell_outer_radius*2, r=bridge_inner_radius, center=true);
    }
}

// Compliance: SOP-Section-2.2-Bridge_and_Frit
module bridge_and_frit() {
    // 桥管外壳
    difference() {
        rotate([0, 90, 0])
            cylinder(h=bridge_length, r=bridge_outer_radius, center=true);
        rotate([0, 90, 0])
            cylinder(h=bridge_length+2, r=bridge_inner_radius, center=true);
    }
    // 砂芯 (Frit) 隔离膜
    color("White", 0.8) {
        rotate([0, 90, 0])
            cylinder(h=frit_thickness, r=bridge_inner_radius, center=true);
    }
}

// Compliance: SOP-Section-2.2-Lid
module cell_lid() {
    color("BurlyWood", 0.9) { // 模拟木塞或聚合物盖板
        difference() {
            union() {
                cylinder(h=lid_thickness, r=lid_radius, center=false);
                translate([0, 0, -lid_thickness/2])
                    cylinder(h=lid_thickness/2, r=cell_inner_radius-0.5, center=false);
            }
            // 电极插孔
            translate([0, 0, -10])
                cylinder(h=30, r=3.0, center=false);
        }
    }
}

// Compliance: SOP-Section-2.2-3D_Printed_Electrode
module custom_printed_electrode() {
    color("Chocolate", 1.0) { // 铜电极颜色
        union() {
            // 方形工作区 (10x10x1 mm)
            translate([-electrode_square_w/2, 0, 0])
                cube([electrode_square_w, electrode_square_t, electrode_square_l]);
            
            // 矩形连接柄 (2x20 mm)
            translate([-electrode_stem_w/2, 0, electrode_square_l])
                cube([electrode_stem_w, electrode_stem_t, electrode_stem_l]);
        }
    }
}

// Compliance: SOP-Section-2.2-Counter_Electrode
module counter_electrode() {
    color("DimGray") {
        // 简化的对电极 (铂丝/石墨棒)
        cylinder(h=60, r=2.0, center=false);
        // 底端模拟螺旋或网状结构
        translate([0, 0, -15])
            cylinder(h=15, r=4.0, center=false);
    }
}

// Compliance: SOP-Section-2.2-Annotations
module dimension_annotations() {
    // 标注颜色定义
    text_color = "Black";
    
    // Part 1: 右侧阴极腔室 (Cathode Cell)
    color(text_color) translate([cell_outer_radius + bridge_length/2 + 10, -30, cell_height/2]) 
        linear_extrude(1) text("Part 1: Cathode Cell (80 mL)", size=4);

    // Part 2: 左侧阳极腔室 (Anode Cell)
    color(text_color) translate([-cell_outer_radius - bridge_length/2 - 70, -30, cell_height/2]) 
        linear_extrude(1) text("Part 2: Anode Cell (80 mL)", size=4);

    // Part 3: 带有砂芯的桥管
    color(text_color) translate([-20, -bridge_outer_radius - 15, cell_height*0.3]) 
        linear_extrude(1) text("Part 3: Frit Bridge", size=4);

    // Part 4: 密封盖板
    color(text_color) translate([cell_outer_radius + bridge_length/2 + 15, 0, cell_height + 5]) 
        linear_extrude(1) text("Part 4: Lids", size=4);

    // Part 5: 3D打印电极及物理尺寸标注 (严格定位)
    // 基础定位点转移到阴极内部电极位置
    translate([cell_outer_radius + bridge_length/2, 0, cell_height*0.4]) {
        color("Red") translate([15, 0, 0]) 
            linear_extrude(1) text("Part 5: 3D Printed Cu Electrode", size=4);
        
        // 标注：10 mm (方形边长)
        color("Red") translate([6, 0, 5]) 
            linear_extrude(0.5) text("10 mm", size=2.5);
        
        // 标注：20 mm (连接柄长度)
        color("Red") translate([3, 0, 15]) 
            linear_extrude(0.5) text("20 mm", size=2.5);
            
        // 标注：1 mm (厚度)
        color("Red") translate([-15, 0, 0]) 
            rotate([0, 90, 0])
            linear_extrude(0.5) text("1 mm", size=2.5);
    }
}

// ==============================================================================
// Decoupled Assembly (解耦装配区)
// ==============================================================================

module complete_reactor_assembly() {
    union() {
        // --- 玻璃器皿部分 ---
        #color("LightBlue", 0.3) {
            // 左侧阳极腔室
            translate([-cell_outer_radius - bridge_length/2, 0, 0])
                glass_compartment();
                
            // 右侧阴极腔室
            translate([cell_outer_radius + bridge_length/2, 0, 0])
                glass_compartment();
                
            // 中间桥管 (含有 Frit)
            translate([0, 0, cell_height*0.3])
                bridge_and_frit();
        }

        // --- 配件与电极部分 ---
        // 左侧盖子与对电极
        translate([-cell_outer_radius - bridge_length/2, 0, cell_height]) {
            cell_lid();
            translate([0, 0, -40]) counter_electrode();
        }

        // 右侧盖子与3D打印铜电极
        translate([cell_outer_radius + bridge_length/2, 0, cell_height]) {
            cell_lid();
        }
        
        // 3D打印电极精确定位在右侧液体中
        translate([cell_outer_radius + bridge_length/2, 0, cell_height*0.4]) {
            custom_printed_electrode();
            // 模拟顶部连接导线/碳棒
            color("Black") translate([0, 0.5, electrode_stem_l + electrode_square_l])
                cylinder(h=40, r=2.5, center=false);
        }

        // --- 注释与尺寸标注 ---
        dimension_annotations();
    }
}

// 渲染总成
complete_reactor_assembly();