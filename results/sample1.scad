// --- 参数设置 (单位: mm) ---
$fn = 100; // 渲染精度

// 电极参数 (根据描述 3 & 6)
electrode_square_size = 10; 
electrode_conn_length = 20;
electrode_conn_width = 2;
electrode_thickness = 1; // 假设厚度，文献未标明但通常为1-2mm

// 电解池参数 (根据描述 1 & 2)
// 80mL 约为 80,000 mm^3。假设圆柱体直径为 45mm，高度约 50mm
cell_radius = 22.5; 
cell_height = 70;
bridge_radius = 8;
bridge_length = 30;
wall_thickness = 2;

// --- 模块 1: 3D打印电极 (Cu-based PLA) ---
module electrode() {
    color("Chocolate") { // 铜色
        union() {
            // 10x10 mm 正方形活性区
            cube([electrode_square_size, electrode_square_size, electrode_thickness], center=true);
            
            // 20x2 mm 矩形连接条
            translate([0, electrode_square_size/2 + electrode_conn_length/2, 0])
                cube([electrode_conn_width, electrode_conn_length, electrode_thickness], center=true);
        }
    }
}

// --- 模块 2: H型电解池主体 ---
module h_type_cell() {
    // 玻璃材质透明感
    color([0.8, 0.9, 1.0, 0.4]) {
        difference() {
            union() {
                // 左室 (阴极室)
                cylinder(h=cell_height, r=cell_radius);
                // 右室 (阳极室)
                translate([bridge_length + cell_radius*2, 0, 0])
                    cylinder(h=cell_height, r=cell_radius);
                // 连接桥
                translate([cell_radius, 0, cell_height/3])
                    rotate([0, 90, 0])
                    cylinder(h=bridge_length, r=bridge_radius);
            }
            // 掏空内部 (减去内径)
            union() {
                translate([0, 0, wall_thickness])
                    cylinder(h=cell_height, r=cell_radius - wall_thickness);
                translate([bridge_length + cell_radius*2, 0, wall_thickness])
                    cylinder(h=cell_height, r=cell_radius - wall_thickness);
                translate([cell_radius - 1, 0, cell_height/3])
                    rotate([0, 90, 0])
                    cylinder(h=bridge_length + 2, r=bridge_radius - wall_thickness);
            }
        }
    }
    
    // 砂芯隔膜 (Frit separation - 描述 1)
    color("Gainsboro", 0.8) {
        translate([cell_radius + bridge_length/2, 0, cell_height/3])
            rotate([0, 90, 0])
            cylinder(h=2, r=bridge_radius - wall_thickness, center=true);
    }
}

// --- 模块 3: 电解液 (80 mL - 描述 2) ---
module electrolyte() {
    electrolyte_height = 55; // 估算填充高度
    color("Cyan", 0.2) {
        // 左室液体
        translate([0, 0, wall_thickness])
            cylinder(h=electrolyte_height, r=cell_radius - wall_thickness);
        // 右室液体
        translate([bridge_length + cell_radius*2, 0, wall_thickness])
            cylinder(h=electrolyte_height, r=cell_radius - wall_thickness);
        // 桥接处液体
        translate([cell_radius, 0, cell_height/3])
            rotate([0, 90, 0])
            cylinder(h=bridge_length, r=bridge_radius - wall_thickness);
    }
}

// --- 最终组装 ---

// 1. 放置H型池
h_type_cell();

// 2. 放置电解液
electrolyte();

// 3. 放置阴极 (左侧)
translate([0, 0, 30]) 
    rotate([0, 0, 0])
    electrode();

// 4. 放置阳极 (右侧)
translate([bridge_length + cell_radius*2, 0, 30])
    rotate([0, 0, 0])
    electrode();

// 标注说明
echo("Design Note: Electrode active area 10x10mm.");
echo("Design Note: Total volume approx 80mL per compartment.");