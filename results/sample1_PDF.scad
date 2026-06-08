// ==========================================================
// Global Parameters (参数化定义)
// ==========================================================
$fn = 60; // 圆滑曲线的网格解析度

// --- Electrode Parameters (3D打印铜电极参数, 数据源自Fig 1B) ---
electrode_width  = 10;   // 活性方形区域宽度 (10 mm)
electrode_height = 10;   // 活性方形区域高度 (10 mm)
electrode_thick  = 1;    // 整体厚度 (1 mm)
connector_width  = 2;    // 连接导线接口宽度 (2 mm)
connector_height = 20;   // 连接导线接口长度 (20 mm)

// --- H-Cell Reactor Parameters (反应池参数, 数据源自"80 mL"体积估算) ---
cell_radius    = 20;     // H型反应池单侧腔室半径
cell_height    = 65;     // 腔室高度 (对应~80mL体积)
wall_thickness = 2;      // 玻璃管壁厚度
bridge_radius  = 8;      // 连通桥管半径
bridge_length  = 40;     // 连通桥管长度

// --- Coordinates Calculation (装配间距) ---
cathode_x = -(bridge_length/2 + cell_radius);
anode_x   =  (bridge_length/2 + cell_radius);


// ==========================================================
// Annotation Helper Module (标准化标注模块)
// ==========================================================
// Compliance: SOP-Section-2.2
module annotate(text_str, loc, rot=[90,0,0], size=2.5, txt_color="black") {
    // 将二维文字挤出并在3D空间中定位，确保图示中文字可读
    translate(loc)
    rotate(rot)
    color(txt_color)
    linear_extrude(0.5)
    text(text_str, size=size, halign="center", valign="center");
}


// ==========================================================
// Component Modules (完全模块化设计的各个物理部件)
// ==========================================================

// Compliance: SOP-Section-2.2
module part1_electrode_active_area() {
    // 3D打印铜电极的主活性区域 (10x10x1 mm)
    color([0.8, 0.4, 0.2]) // 模拟铜的颜色
    cube([electrode_width, electrode_thick, electrode_height], center=true);
    
    // 按图1B尺寸标注
    annotate("10 mm", [electrode_width/2 + 5, -5, 0]);                  // 标注高度
    annotate("10 mm", [0, -5, -electrode_height/2 - 3]);                // 标注宽度
    annotate("1 mm (Thickness)", [electrode_width/2 + 10, -5, electrode_height/2 - 2], size=2); // 标注厚度
    
    // 组件名标注
    annotate("Part1: 3D-Printed Cu Active Area", [0, -5, -electrode_height/2 - 8], size=3, txt_color="red");
}

// Compliance: SOP-Section-2.2
module part2_electrode_stem() {
    // 3D打印铜电极的导电接头区域 (20x2x1 mm)
    color([0.8, 0.4, 0.2])
    translate([0, 0, electrode_height/2 + connector_height/2]) {
        cube([connector_width, electrode_thick, connector_height], center=true);
        
        // 按图1B尺寸标注
        annotate("20 mm", [-connector_width/2 - 6, -5, 0]);             // 标注长度
        annotate("2 mm", [0, -5, connector_height/2 + 3]);              // 标注接头宽度
        
        // 组件名标注
        annotate("Part2: Electrical Connector Stem", [0, -5, connector_height/2 + 8], size=3, txt_color="red");
    }
}

// Compliance: SOP-Section-2.2
module part3_cathode_chamber() {
    // 阴极室(80mL)
    color([0.6, 0.8, 1.0, 0.3]) // 玻璃半透明效果
    difference() {
        cylinder(h=cell_height, r=cell_radius+wall_thickness, center=true);
        cylinder(h=cell_height+0.1, r=cell_radius, center=true);
        // 连接桥管的开口处
        translate([cell_radius, 0, -cell_height/4])
            rotate([0, 90, 0])
            cylinder(h=wall_thickness+2, r=bridge_radius, center=true);
    }
    // 腔室底座封口
    color([0.6, 0.8, 1.0, 0.3])
    translate([0, 0, -cell_height/2 - wall_thickness/2])
        cylinder(h=wall_thickness, r=cell_radius+wall_thickness, center=true);

    annotate("Part3: Cathode Chamber (80 mL)", [0, -cell_radius - 10, -cell_height/2 + 5], size=3, txt_color="blue");
}

// Compliance: SOP-Section-2.2
module part4_anode_chamber() {
    // 阳极室(80mL)
    color([0.6, 0.8, 1.0, 0.3])
    difference() {
        cylinder(h=cell_height, r=cell_radius+wall_thickness, center=true);
        cylinder(h=cell_height+0.1, r=cell_radius, center=true);
        // 连接桥管的开口处
        translate([-cell_radius, 0, -cell_height/4])
            rotate([0, 90, 0])
            cylinder(h=wall_thickness+2, r=bridge_radius, center=true);
    }
    color([0.6, 0.8, 1.0, 0.3])
    translate([0, 0, -cell_height/2 - wall_thickness/2])
        cylinder(h=wall_thickness, r=cell_radius+wall_thickness, center=true);

    annotate("Part4: Anode Chamber (80 mL)", [0, -cell_radius - 10, -cell_height/2 + 5], size=3, txt_color="blue");
}

// Compliance: SOP-Section-2.2
module part5_bridge_and_frit() {
    // H型电解池隔离桥及玻璃砂芯 (Frit separation)
    translate([0, 0, -cell_height/4]) {
        color([0.6, 0.8, 1.0, 0.3])
        rotate([0, 90, 0]) {
            difference() {
                cylinder(h=bridge_length, r=bridge_radius+wall_thickness, center=true);
                cylinder(h=bridge_length+0.1, r=bridge_radius, center=true);
            }
        }
        // 中心放置隔离的玻璃砂芯(Frit)
        color("white", 0.9)
        rotate([0, 90, 0])
            cylinder(h=2, r=bridge_radius, center=true);

        annotate("Part5: Frit Separation", [0, -bridge_radius - 8, -5], size=3, txt_color="purple");
    }
}

// Compliance: SOP-Section-2.2
module part6_reference_electrode() {
    // Ag/AgCl 商业参比电极
    color("silver")
    translate([0, 0, 15]) {
        cylinder(h=40, r=2, center=true);
        annotate("Part6: Ag/AgCl Reference", [0, -5, 23], size=2.5, txt_color="darkgreen");
    }
}

// Compliance: SOP-Section-2.2
module part7_counter_electrode() {
    // 铂丝对电极 (Platinum wire counter electrode)
    color("lightgray")
    translate([0, 0, 15]) {
        cylinder(h=40, r=0.5, center=true);
        annotate("Part7: Pt Wire Counter Electrode", [0, -5, 23], size=2.5, txt_color="black");
    }
}

// Compliance: SOP-Section-2.2
module part8_electrolyte(show_label=true) {
    // 电解液模型 (1 M KOH + 0.1 M KNO3)
    color([0.2, 0.9, 0.4, 0.2]) 
    translate([0, 0, -5]) 
        cylinder(h=cell_height - 10, r=cell_radius - 0.5, center=true);
        
    if (show_label) {
        annotate("Part8: Electrolyte (1M KOH + 0.1M KNO3)", [0, -cell_radius + 5, cell_height/2 - 12], size=2.5, txt_color="darkgreen");
    }
}


// ==========================================================
// Decoupled Assembly (解耦调用组装)
// ==========================================================
// Compliance: SOP-Section-2.2
module reactor_assembly() {
    union() {
        // 1. 组装阴极室及电解液
        #translate([cathode_x, 0, 0]) {
            part3_cathode_chamber();
            part8_electrolyte(show_label=true);
        }
        
        // 2. 组装阳极室及电解液
        #translate([anode_x, 0, 0]) {
            part4_anode_chamber();
            part8_electrolyte(show_label=false);
        }
        
        // 3. 组装连接管路和半透膜/砂芯
        part5_bridge_and_frit();

        // 4. 将3D打印工作电极(Part 1 & 2)插入阴极室左侧
        translate([cathode_x - 8, 0, 0]) {
            part1_electrode_active_area();
            part2_electrode_stem();
        }

        // 5. 将参比电极插入阴极室右侧
        translate([cathode_x + 8, 0, 0]) {
            part6_reference_electrode();
        }

        // 6. 将铂丝对电极插入阳极室中心
        translate([anode_x, 0, 0]) {
            part7_counter_electrode();
        }
    }
}

// 执行组装并在视窗中渲染
reactor_assembly();