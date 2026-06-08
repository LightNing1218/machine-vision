// EMMR Reactor 3D Model Parameters
// All units in mm

$fn = 100; // Resolution for circles

// --- Dimensions from Paper ---
// Quartz Tube
tube_od = 9.0;
tube_id = 7.0;
tube_length = 30.0; // Illustrated length (longer than active area)

// Micromonolith Cell
monolith_od = 2.6;
monolith_length = 30.0;
channel_count = 6;
channel_diameter = 0.85;
channel_radius_offset = 0.75; // Distance from center to channel center (estimated)

// Active Zone (Catalyst Bed)
active_length = 20.0;
catalyst_bed_id = monolith_od;
catalyst_bed_od = tube_id;


// --- Modules ---

module micromonolith() {
    color("MediumSeaGreen") 
    difference() {
        // Main body
        cylinder(h=monolith_length, d=monolith_od, center=true);
        
        // Channels
        for (i = [0 : channel_count-1]) {
            rotate([0, 0, i * (360/channel_count)])
            translate([channel_radius_offset, 0, -monolith_length/2 - 1])
            cylinder(h=monolith_length + 2, d=channel_diameter);
        }
    }
}

module quartz_tube() {
    color("LightCyan", 0.5) // Transparent-ish
    difference() {
        cylinder(h=tube_length, d=tube_od, center=true);
        cylinder(h=tube_length + 2, d=tube_id, center=true);
    }
}

module catalyst_bed() {
    color("Orange", 0.6) // Represents packed particles
    difference() {
        cylinder(h=active_length, d=catalyst_bed_od, center=true);
        cylinder(h=active_length + 2, d=catalyst_bed_id, center=true);
    }
}

// --- Assembly ---

// 1. Draw Micromonolith (Core)
micromonolith();

// 2. Draw Quartz Tube (Housing)
// Offset slightly for visualization if needed, here concentric
quartz_tube();

// 3. Draw Catalyst Bed (Active Zone)
// Only in the central 20mm active region
catalyst_bed();

// --- Cutaway View (Optional: Uncomment to see inside) ---
/*
translate([0, -tube_od/2, -tube_length/2])
    cube([tube_od, tube_od, tube_length]);
*/