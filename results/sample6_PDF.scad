// ==========================================
// Global Parameters (参数化定义)
// ==========================================

/* 视图控制参数 */
explode_spacing = 40;  // 层与层之间的展开间距，方便观察每一层 (设为0即为紧凑装配)

/* 1. Atobe 微流控反应器 (参考 Fig. 13 & 4.1.1) */
atb_length = 30;           // 电极长度 30mm
atb_width = 30;            // 电极宽度 30mm
atb_glass_thick = 3;       // 玻璃盖板厚度
atb_electrode_thick = 1;   // 电极厚度
atb_spacer_thick = 0.5;    // 垫片厚度 (文献为 80um, 为3D显示可见度适度放大为0.5mm)
atb_channel_width = 10;    // 流道宽度 10mm (根据 Fig 13 截面图推算比例)

/* 2. Waldvogel 模块化反应器 (参考 Fig. 18 & 4.2.3) */
wv_teflon_l = 100;         // 特氟龙基座长 100mm
wv_teflon_w = 40;          // 特氟龙基座宽 40mm
wv_teflon_h = 16;          // 特氟龙基座厚 16mm
wv_elec_l = 60;            // 电极长 60mm
wv_elec_w = 20;            // 电极宽 20mm
wv_elec_h = 3;             // 电极厚 3mm
wv_membrane_h = 0.5;       // 隔膜厚度
wv_gap = 1;                // 电极间距 1mm
wv_steel_h = 2;            // 底部不锈钢板厚度

/* 3. Nematollahi 放大版反应器 (参考 Fig. 19 & 4.2.4) */
nm_l = 200;                // 反应器长 200mm
nm_w = 100;                // 反应器宽 100mm
nm_graphite_h = 6;         // 石墨电极板厚 6mm
nm_ss_h = 1;               // 不锈钢电极板厚 1mm
nm_gap_h = 1.0;            // 间隙 1.0mm

// ==========================================
// Utility Modules (辅助标注模块)
// ==========================================

// Compliance: SOP-Section-2.2
module label_text(txt, size=4) {
    // 用于部件名称的文字标注
    color("black")
    linear_extrude(1)
    text(txt, size=size, valign="center", halign="left");
}

// Compliance: SOP-Section-2.2
module dimension_line(length, label, rot=[0,0,0]) {
    // 真实的尺寸标线，位于零部件具体位置旁边
    rotate(rot) {
        color("red") cylinder(h=length, r=0.5, $fn=12);
        translate([2, length/2, 0])
            color("red")
            linear_extrude(0.5)
            text(label, size=3.5, valign="center", halign="left");
    }
}

// ==========================================
// Part Modules: Atobe Reactor (Fig 13)
// ==========================================

// Compliance: SOP-Section-2.2
module atobe_glass_plate() {
    color("lightblue", 0.6)
    cube([atb_length, atb_width, atb_glass_thick], center=true);
}

// Compliance: SOP-Section-2.2
module atobe_electrode(col) {
    color(col)
    cube([atb_length, atb_width, atb_electrode_thick], center=true);
}

// Compliance: SOP-Section-2.2
module atobe_spacer() {
    color("orange", 0.8)
    difference() {
        cube([atb_length, atb_width, atb_spacer_thick], center=true);
        // 切割出中间的流道
        cube([atb_length+1, atb_channel_width, atb_spacer_thick+1], center=true);
    }
}

// ==========================================
// Part Modules: Waldvogel Reactor (Fig 18)
// ==========================================

// Compliance: SOP-Section-2.2
module wv_base_steel() {
    color("silver")
    cube([wv_teflon_l, wv_teflon_w, wv_steel_h], center=true);
}

// Compliance: SOP-Section-2.2
module wv_teflon_block() {
    color("whitesmoke")
    difference() {
        cube([wv_teflon_l, wv_teflon_w, wv_teflon_h], center=true);
        // 预留电极槽位
        translate([0, 0, wv_teflon_h/2 - wv_elec_h/2 + 0.1])
            cube([wv_elec_l, wv_elec_w, wv_elec_h], center=true);
    }
}

// Compliance: SOP-Section-2.2
module wv_electrode(col) {
    color(col)
    cube([wv_elec_l, wv_elec_w, wv_elec_h], center=true);
}

// Compliance: SOP-Section-2.2
module wv_spacer() {
    color("gray")
    difference() {
        cube([wv_teflon_l, wv_teflon_w, wv_gap], center=true);
        cube([wv_elec_l, wv_elec_w, wv_gap+1], center=true);
    }
}

// Compliance: SOP-Section-2.2
module wv_membrane() {
    color("yellow", 0.5)
    cube([wv_teflon_l, wv_teflon_w, wv_membrane_h], center=true);
}

// ==========================================
// Part Modules: Nematollahi Reactor (Fig 19)
// ==========================================

// Compliance: SOP-Section-2.2
module nm_ss_electrode() {
    color("silver")
    cube([nm_l, nm_w, nm_ss_h], center=true);
}

// Compliance: SOP-Section-2.2
module nm_spacer() {
    color("orange", 0.6)
    difference() {
        cube([nm_l, nm_w, nm_gap_h], center=true);
        // 掏空形成边缘密封圈
        cube([nm_l-10, nm_w-10, nm_gap_h+1], center=true);
    }
}

// Compliance: SOP-Section-2.2
module nm_graphite_electrode() {
    color("darkslategray")
    cube([nm_l, nm_w, nm_graphite_h], center=true);
}

// ==========================================
// Sub-Assembly Modules
// ==========================================

// Compliance: SOP-Section-2.2
module assembly_atobe() {
    // 第一层：底部玻璃板
    translate([0, 0, 0]) {
        atobe_glass_plate();
        translate([atb_length/2 + 5, 0, 0]) label_text("Part 1: Glass Plate");
        // 尺寸标线
        translate([-atb_length/2, -atb_width/2, 0]) dimension_line(atb_length, "30mm", [0,90,0]);
    }
    
    // 第二层：Ag阴极
    translate([0, 0, explode_spacing]) {
        atobe_electrode("silver");
        translate([atb_length/2 + 5, 0, 0]) label_text("Part 2: Ag Cathode");
        translate([-atb_length/2, -atb_width/2, 0]) dimension_line(atb_width, "30mm", [-90,0,0]);
    }
    
    // 第三层：垫片(含流道)
    translate([0, 0, explode_spacing*2]) {
        atobe_spacer();
        translate([atb_length/2 + 5, 0, 0]) label_text("Part 3: Spacer (80 um)");
        // 标注流道宽度
        translate([0, -atb_channel_width/2, 0]) dimension_line(atb_channel_width, "10mm", [-90,0,0]);
    }
    
    // 第四层：ITO阳极
    translate([0, 0, explode_spacing*3]) {
        atobe_electrode("gold");
        translate([atb_length/2 + 5, 0, 0]) label_text("Part 4: ITO Anode");
    }
    
    // 第五层：顶部玻璃板
    translate([0, 0, explode_spacing*4]) {
        atobe_glass_plate();
        translate([atb_length/2 + 5, 0, 0]) label_text("Part 5: Glass Plate (Top)");
    }
    
    // 整体标题
    translate([0, atb_width, 0]) label_text("1. Atobe Microfluidic Reactor (Fig 13)", size=6);
}

// Compliance: SOP-Section-2.2
module assembly_waldvogel() {
    // 第一层：底部不锈钢支撑板
    translate([0, 0, 0]) {
        wv_base_steel();
        translate([wv_teflon_l/2 + 5, 0, 0]) label_text("Part 1: Stainless Steel Plate");
    }
    
    // 第二层：Teflon底座
    translate([0, 0, explode_spacing]) {
        wv_teflon_block();
        translate([wv_teflon_l/2 + 5, 0, 0]) label_text("Part 2: Bottom Teflon Block");
        translate([-wv_teflon_l/2, -wv_teflon_w/2 - 10, -wv_teflon_h/2]) dimension_line(wv_teflon_h, "16mm", [0,0,0]);
        translate([-wv_teflon_l/2, -wv_teflon_w/2, 0]) dimension_line(wv_teflon_l, "100mm", [0,90,0]);
    }
    
    // 第三层：底部电极
    translate([0, 0, explode_spacing*1.5]) {
        wv_electrode("dimgray");
        translate([wv_elec_l/2 + 5, 0, 0]) label_text("Part 3: Bottom Electrode");
        translate([-wv_elec_l/2, wv_elec_w/2 + 2, 0]) dimension_line(wv_elec_l, "60mm", [0,90,0]);
    }

    // 第四层：垫片(形成反应间隙)
    translate([0, 0, explode_spacing*2.5]) {
        wv_spacer();
        translate([wv_teflon_l/2 + 5, 0, 0]) label_text("Part 4: Gasket/Spacer (1mm gap)");
        translate([-wv_teflon_l/2, wv_teflon_w/2 + 5, 0]) dimension_line(wv_teflon_w, "40mm", [90,0,0]);
    }

    // 第五层：Nafion隔膜
    translate([0, 0, explode_spacing*3.2]) {
        wv_membrane();
        translate([wv_teflon_l/2 + 5, 0, 0]) label_text("Part 5: Nafion Membrane");
    }

    // 第六层：顶部特氟龙底座 (倒置)
    translate([0, 0, explode_spacing*4.2]) {
        rotate([180, 0, 0]) wv_teflon_block();
        translate([wv_teflon_l/2 + 5, 0, 0]) label_text("Part 6: Top Teflon Block");
    }
    
    // 整体标题
    translate([0, wv_teflon_w + 10, 0]) label_text("2. Waldvogel Modular Reactor (Fig 18)", size=6);
}

// Compliance: SOP-Section-2.2
module assembly_nematollahi() {
    // 第一层：不锈钢电极
    translate([0, 0, 0]) {
        nm_ss_electrode();
        translate([nm_l/2 + 5, 0, 0]) label_text("Part 1: SS Electrode Plate (1mm)");
        translate([-nm_l/2, -nm_w/2, 0]) dimension_line(nm_l, "200mm", [0,90,0]);
    }
    
    // 第二层：垫片腔体
    translate([0, 0, explode_spacing]) {
        nm_spacer();
        translate([nm_l/2 + 5, 0, 0]) label_text("Part 2: Channel Gap (1mm)");
        translate([-nm_l/2, nm_w/2+5, 0]) dimension_line(nm_w, "100mm", [90,0,0]);
    }
    
    // 第三层：石墨电极
    translate([0, 0, explode_spacing*2]) {
        nm_graphite_electrode();
        translate([nm_l/2 + 5, 0, 0]) label_text("Part 3: Graphite Electrode Plate");
        translate([-nm_l/2, -nm_w/2 - 10, -nm_graphite_h/2]) dimension_line(nm_graphite_h, "6mm", [0,0,0]);
    }
    
    // 整体标题
    translate([0, nm_w/2 + 30, 0]) label_text("3. Nematollahi Reactor (Fig 19)", size=6);
}

// ==========================================
// Main Execution (解耦调用组装)
// ==========================================

union() {
    // 分离式展示三个文献中的主要反应器模型，错开X轴防止重叠
    
    // 1. 放置 Atobe 双入口反应器
    translate([-200, 0, 0]) 
        assembly_atobe();
        
    // 2. 放置 Waldvogel 反应器
    translate([50, 0, 0]) 
        assembly_waldvogel();
        
    // 3. 放置 Nematollahi 反应器
    translate([450, 0, 0]) 
        assembly_nematollahi();
}