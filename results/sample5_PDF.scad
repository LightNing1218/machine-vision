// ==============================================================================
// Global Parameters (物理参数定义)
// ==============================================================================
// 基础渲染设置
$fn = 60; 

// --- Mixer Electrode Reactor (MER) 参数 ---
mer_length = 100;           // 反应器总长度 10cm (100mm)
mer_we_width = 20;          // 混合工作电极宽度 20mm
mer_we_thick = 1.6;         // 混合工作电极厚度 1.6mm
mer_we_pitch = 40;          // 混合工作电极螺距 40mm
mer_we_twist = 360 * (mer_length / mer_we_pitch); // 扭转总角度
mer_spacer_thick = 2.75;    // 聚合物隔离层厚度 2.75mm
mer_ptfe_id = 30;           // PTFE外壳内径 30mm
mer_ptfe_od = 36;           // PTFE外壳外径 (假设壁厚3mm)
// 推算内部组件直径以适配30mm内径
mer_ce_od = 29.5;           // 对电极铂网外径 (紧贴外壳)
mer_ce_id = 28.5;           // 对电极铂网内径
mer_spacer_od = 28.5;       // 隔离层外径 (紧贴铂网)
mer_spacer_id = mer_spacer_od - (mer_spacer_thick * 2); // 隔离层内径 (23mm, 可容纳20mm宽的电极)

// --- Swiss-Roll Reactor (SRR) 参数 ---
srr_length = 100;           // 反应器总长度 10cm (100mm)
srr_ptfe_id = 20;           // PTFE外壳内径 20mm
srr_ptfe_od = 26;           // PTFE外壳外径 (假设壁厚3mm)
srr_roll_od = 19.5;         // 卷绕组件最大外径 (适配20mm内径)


// ==============================================================================
// Utility Modules (辅助标注模块)
// ==============================================================================

// Compliance: SOP-Section-Annotation
// 用于生成带有指示线的3D尺寸标注
module dimension_marker(text_str, length, pos, rot) {
    translate(pos) {
        rotate(rot) {
            // 尺寸指示线
            color("red") cylinder(h=length, d=0.5, center=true);
            // 两端箭头/挡板
            color("red") translate([0, 0, length/2]) cube([2, 0.5, 0.5], center=true);
            color("red") translate([0, 0, -length/2]) cube([2, 0.5, 0.5], center=true);
            // 尺寸文字
            color("black") translate([1, 0, -1]) 
                linear_extrude(0.5) text(text_str, size=2, halign="left");
        }
    }
}

// ==============================================================================
// MER Components (Mixer Electrode Reactor 模块化构建)
// ==============================================================================

// Compliance: SOP-Section-2.2-MER-Part1
module mer_part1_we() {
    color("silver") {
        linear_extrude(height = mer_length, twist = -mer_we_twist, slices = mer_length) {
            square([mer_we_width, mer_we_thick], center = true);
        }
    }
}

// Compliance: SOP-Section-2.2-MER-Part2
module mer_part2_spacer() {
    color("LightGreen", 0.8) {
        difference() {
            cylinder(h = mer_length, d = mer_spacer_od);
            translate([0, 0, -1]) cylinder(h = mer_length + 2, d = mer_spacer_id);
        }
    }
}

// Compliance: SOP-Section-2.2-MER-Part3
module mer_part3_ce() {
    color("DarkGray") {
        difference() {
            cylinder(h = mer_length, d = mer_ce_od);
            translate([0, 0, -1]) cylinder(h = mer_length + 2, d = mer_ce_id);
        }
    }
}

// Compliance: SOP-Section-2.2-MER-Part4
module mer_part4_housing() {
    color("White", 0.9) {
        difference() {
            cylinder(h = mer_length, d = mer_ptfe_od);
            translate([0, 0, -1]) cylinder(h = mer_length + 2, d = mer_ptfe_id);
        }
    }
}

// ==============================================================================
// SRR Components (Swiss-Roll Reactor 模块化构建)
// ==============================================================================

// Compliance: SOP-Section-2.2-SRR-Part1
// 简化卷绕组件为同心圆环，避免复杂螺旋循环，符合静态特征提取要求
module srr_part1_roll() {
    color("DimGray") {
        // 模拟 2.5 圈的电极与隔离层卷绕
        difference() { cylinder(h = srr_length, d = srr_roll_od); translate([0,0,-1]) cylinder(h = srr_length+2, d = srr_roll_od-2); }
        difference() { cylinder(h = srr_length, d = srr_roll_od-3); translate([0,0,-1]) cylinder(h = srr_length+2, d = srr_roll_od-5); }
        difference() { cylinder(h = srr_length, d = srr_roll_od-6); translate([0,0,-1]) cylinder(h = srr_length+2, d = srr_roll_od-8); }
        cylinder(h = srr_length, d = 2); // 中心线芯
    }
}

// Compliance: SOP-Section-2.2-SRR-Part2
module srr_part2_housing() {
    color("White", 0.9) {
        difference() {
            cylinder(h = srr_length, d = srr_ptfe_od);
            translate([0, 0, -1]) cylinder(h = srr_length + 2, d = srr_ptfe_id);
        }
    }
}

// ==============================================================================
// Decoupled Assembly & Annotations (解耦调用与场景组装)
// ==============================================================================

// 统一的场景装配模块
module final_assembly() {
    union() {
        
        // ---------------------------------------------------------
        // 1. MER Reactor Assembly (左侧)
        // 采用Z轴阶梯状伸缩装配，呈现完整的模型同时暴露各层以便标注
        // ---------------------------------------------------------
        translate([-40, 0, 0]) {
            // 组件名文字标识
            color("black") translate([0, -25, 0]) linear_extrude(1) text("Mixer Electrode Reactor (MER)", size=3, halign="center");
            
            // Layer 4: Housing
            mer_part4_housing();
            color("blue") translate([20, 0, 80]) linear_extrude(1) text("Part 4: PTFE Housing", size=2.5);
            // 物理位置尺寸标注: 30 mm 内径
            dimension_marker("30 mm", mer_ptfe_id, [0, 0, 100], [0, 90, 0]);

            // Layer 3: Counter Electrode
            translate([0, 0, 30]) {
                mer_part3_ce();
                color("blue") translate([20, 0, 80]) linear_extrude(1) text("Part 3: Pt-Coated Mesh (CE)", size=2.5);
            }

            // Layer 2: Spacer
            translate([0, 0, 60]) {
                mer_part2_spacer();
                color("blue") translate([20, 0, 80]) linear_extrude(1) text("Part 2: Polymer Spacer", size=2.5);
            }

            // Layer 1: Working Electrode
            translate([0, 0, 90]) {
                mer_part1_we();
                color("blue") translate([20, 0, 80]) linear_extrude(1) text("Part 1: Twisted WE", size=2.5);
                
                // 物理位置尺寸标注: 20 mm 宽度 (顶部表面)
                dimension_marker("20 mm", mer_we_width, [0, 0, mer_length], [0, 90, 0]);
                
                // 物理位置尺寸标注: 1.6 mm 厚度 (顶部表面边缘)
                dimension_marker("1.6 mm", mer_we_thick, [0, 0, mer_length + 2], [90, 0, 0]);
                
                // 物理位置尺寸标注: 40 mm 螺距 (侧面物理跨度)
                dimension_marker("40 mm Pitch", mer_we_pitch, [mer_we_width/2 + 2, 0, mer_length - mer_we_pitch/2], [0, 0, 0]);
            }
        }

        // ---------------------------------------------------------
        // 2. Swiss-roll Reactor Assembly (右侧)
        // 同样采用Z轴阶梯状组装
        // ---------------------------------------------------------
        translate([40, 0, 0]) {
            // 组件名文字标识
            color("black") translate([0, -25, 0]) linear_extrude(1) text("Swiss Roll Reactor (SRR)", size=3, halign="center");
            
            // Layer 2: Housing
            srr_part2_housing();
            color("blue") translate([15, 0, 80]) linear_extrude(1) text("Part 2: PTFE Housing", size=2.5);
            // 物理位置尺寸标注: 20 mm 内径
            dimension_marker("20 mm", srr_ptfe_id, [0, 0, 100], [0, 90, 0]);

            // Layer 1: Rolled Assembly (WE + Spacer + CE)
            translate([0, 0, 40]) {
                srr_part1_roll();
                color("blue") translate([15, 0, 80]) linear_extrude(1) text("Part 1: Ni Foam + Spacer Assembly", size=2.5);
            }
        }
    }
}

// 执行最终渲染调用
final_assembly();