// ==============================================================================
// Global Parameters (物理参数与全局控制)
// ==============================================================================

// 核心反应器几何参数 (基于文献 Reference 1-4)
p_n = 10.4;             // Nominal pitch (mm) - 名义螺距
C_r_n = 12.5;           // Nominal coil radius (mm) - 名义螺旋半径
rotations = 2;          // Number of coil rotations - 螺旋圈数
r_tube_min = 2.0;       // Lower bound cross-section radius (mm) - 管道最小半径
r_tube_max = 4.0;       // Upper bound cross-section radius (mm) - 管道最大半径
delta_z = 1.0;          // Height deviation limit (mm) - 轴向偏差限度
delta_rho = 3.5;        // Radial deviation limit (mm) - 径向偏差限度

// 进出口接头参数 (基于文献 Reference 9)
fit_inlet_od = 8.0;     // Inlet outside diameter tube fitting (mm)
fit_outlet_od = 10.0;   // Outlet outside diameter tube fitting (mm)

// 渲染精度设置
$fn = 30;               // Resolution for smooth curves (静态分析器友好)
step_angle = 5;         // Step size for angular sweep (degrees)

// ==============================================================================
// Mathematical Functions (路径与截面映射算子 - 避免复杂嵌套循环)
// ==============================================================================

// 计算不同设计下管道截面半径 r
// type 1: 均值恒定 (3mm)
// type 2 & 3: 每半圈周期性扩张/收缩 (Reference 7 & 8)
function get_r(t, type) = 
    (type == 1) ? (r_tube_min + r_tube_max)/2 : 
    (r_tube_min + r_tube_max)/2 + ((r_tube_max - r_tube_min)/2) * sin(t * 2);

// 计算不同设计下管道中心空间坐标 [x, y, z]
// type 1 & 2: 标准螺旋路径
// type 3: 变曲率与变螺距的联合优化路径 (Reference 10 & 11)
function get_pos(t, type) = 
    (type == 1 || type == 2) ? 
        [ C_r_n * cos(t), C_r_n * sin(t), p_n * (t/360) ] :
    (type == 3) ? 
        // 联合优化：初始半径大随后减小 (cos(t/2)映射); 螺距动态变化且末尾向下弯曲
        [ (C_r_n + delta_rho * cos(t/2)) * cos(t), 
          (C_r_n + delta_rho * cos(t/2)) * sin(t), 
          p_n * (t/360) + delta_z * sin(t) - (t > 540 ? (t-540)/30 : 0) ] : 
    [0,0,0];

// ==============================================================================
// Modular Components (独立的物理部件封装)
// ==============================================================================

// Compliance: SOP-Section-2.1
// 模块：生成单根螺旋管主控核心
module reactor_core(design_type) {
    max_t = rotations * 360;
    color("LightGray") {
        for(t = [0 : step_angle : max_t - step_angle]) {
            hull() {
                translate(get_pos(t, design_type)) 
                    sphere(r=get_r(t, design_type));
                translate(get_pos(t + step_angle, design_type)) 
                    sphere(r=get_r(t + step_angle, design_type));
            }
        }
    }
}

// Compliance: SOP-Section-2.2
// 模块：生成进出液口标准接头 (8mm & 10mm OD)
module port_fittings(design_type) {
    max_t = rotations * 360;
    pos_in = get_pos(0, design_type);
    pos_out = get_pos(max_t, design_type);
    
    // 进液口 (Inlet - 8mm)
    color("SteelBlue")
    translate(pos_in)
    rotate([0, 90, 0])
    cylinder(h=5, r=fit_inlet_od/2, center=true);

    // 出液口 (Outlet - 10mm)
    color("IndianRed")
    translate(pos_out)
    rotate([0, 90, 0])
    cylinder(h=5, r=fit_outlet_od/2, center=true);
}

// Compliance: SOP-Section-2.3
// 模块：3D空间尺寸物理标注线及文本
module dimension_annotation(start_pt, end_pt, label_text, txt_offset=[0,0,0]) {
    color("Red") {
        // 绘制尺寸线
        hull() {
            translate(start_pt) sphere(r=0.3);
            translate(end_pt) sphere(r=0.3);
        }
        // 端点标记
        translate(start_pt) cube([1.5, 1.5, 0.2], center=true);
        translate(end_pt) cube([1.5, 1.5, 0.2], center=true);
        
        // 3D文本标注
        mid_pt = [(start_pt[0]+end_pt[0])/2, (start_pt[1]+end_pt[1])/2, (start_pt[2]+end_pt[2])/2];
        translate(mid_pt + txt_offset)
        rotate([90, 0, 0])
        text(label_text, size=2, halign="center", valign="center");
    }
}

// Compliance: SOP-Section-2.4
// 模块：组件名称标注层 (Part 1, Part 2...)
module part_label(txt, pos) {
    color("Black")
    translate(pos)
    rotate([90, 0, 0])
    text(txt, size=4, halign="center");
}

// ==============================================================================
// Decoupled Assembly (解耦调用与最终装配)
// ==============================================================================

// Compliance: SOP-Section-3.0
module assembly() {
    union() {
        
        // -----------------------------------------------------------------
        // Part 1: Standard Coiled-Tube Reactor (Reference Fig 1.a i)
        // -----------------------------------------------------------------
        translate([0, 0, 0]) {
            reactor_core(design_type=1);
            port_fittings(design_type=1);
            part_label("Part 1: Standard Coil", [0, 15, p_n*rotations + 5]);
            
            // 物理尺寸标注：Nominal Coil Radius = 12.5 mm
            dimension_annotation([0,0,0], [C_r_n, 0, 0], "12.5 mm (Cr,n)", [0, -2, 2]);
            // 物理尺寸标注：Nominal Pitch = 10.4 mm
            dimension_annotation([C_r_n+5, 0, 0], [C_r_n+5, 0, p_n], "10.4 mm (pn)", [5, -2, 0]);
            // 物理接头标注：Inlet = 8 mm
            dimension_annotation([C_r_n, 0, -5], [C_r_n, 0, -1], "Inlet: 8mm", [0, -2, -3]);
        }

        // -----------------------------------------------------------------
        // Part 2: Optimal Cross-section Reactor (Reference Fig 1.a ii)
        // -----------------------------------------------------------------
        translate([40, 0, 0]) {
            reactor_core(design_type=2);
            port_fittings(design_type=2);
            part_label("Part 2: CS-Optimized", [0, 15, p_n*rotations + 5]);
            
            // 物理尺寸标注：最大管径 Upper bound = 8.0 mm (4mm radius)
            // 定位在截面最大膨胀处 (t=45度左右)
            pos_max_r1 = get_pos(45, 2) + [0, 0, r_tube_max];
            pos_max_r2 = get_pos(45, 2) - [0, 0, r_tube_max];
            dimension_annotation(pos_max_r2, pos_max_r1, "Max Dia: 8.0 mm", [8, -2, 0]);
        }

        // -----------------------------------------------------------------
        // Part 3: Joint Parameterization Reactor (Reference Fig 1.a iv)
        // -----------------------------------------------------------------
        translate([85, 0, 0]) {
            reactor_core(design_type=3);
            port_fittings(design_type=3);
            part_label("Part 3: Joint-Optimized", [0, 15, p_n*rotations + 5]);
            
            // 物理接头标注：Outlet = 10 mm (在反应器顶部结尾)
            end_pos = get_pos(rotations * 360, 3);
            dimension_annotation(end_pos + [0,0,2], end_pos + [0,0,7], "Outlet: 10mm", [0, -2, 4]);
            
            // 物理尺寸标注：径向收缩展示 (Radius reduced at end)
            start_pos_r = get_pos(0, 3);
            dimension_annotation([0,0,0], [start_pos_r[0],0,0], "Start R: 16.0mm", [0, -2, 2]);
        }
    }
}

// 执行生成
assembly();