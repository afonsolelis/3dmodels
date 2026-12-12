// Modular slab holder (2 or 3 slots): modules couple side by side with vertical dovetails,
// so the row grows as you buy more slabs.
//
// One module = `slots` slots (2 or 3; same slot fit as the <grader>_slab_box boxes). The +Y
// wall has two male dovetail rails, the -Y wall the matching grooves: put the
// next module's grooves over the rails and slide it down. Rails and grooves sit
// at a fixed distance from the module center, so modules of different graders
// also couple (their widths differ by ~2 mm), and 2- and 3-slot modules mix
// freely in the same row (the rails run along the long side).
//
// The top of the holder has the same flush-lid step as the slab boxes, so the
// same holder is used two ways:
//   - open (no lid): print only the holder;
//   - closed: also print the lid, which slides over the step (flush, the
//     closed module is a smooth block). The rails stop at the seam, so lids
//     of neighbouring modules do not touch the rails.
//
// Export (per grader):
//   "C:/Program Files/OpenSCAD/openscad.com" -D 'grader="psa"' -D 'render_mode="holder"' -o <abs>/slab_modulo_2pc_psa.stl       <abs>/slab_modulo_2pc.scad
//   "C:/Program Files/OpenSCAD/openscad.com" -D 'grader="psa"' -D 'render_mode="lid"'    -o <abs>/slab_modulo_2pc_psa_tampa.stl <abs>/slab_modulo_2pc.scad
// 3 slots: add -D 'slots=3' and name the files slab_modulo_3pc_<grader>[_tampa].stl

grader = "psa";        // ags, bra, ap, cgc, gba, gradd_v1, gradd_v2, manafix, ocd, pcg, psa
slots = 2;             // 2 or 3
render_mode = "holder"; // "holder", "lid", "print" (holder + lid), "row" (3 coupled modules), "top"

// --- SLABS (same numbers as each grader's slab box) ---
// [key, label, slab_w, slab_t, slab_h, clearance_w, lid fit-check slab height, slab_top_gap]
graders = [
    ["ags",      "AGS",      80.0, 7.2, 135.2, 1.3, 136.5, 2.75],
    ["ap",       "AP",       82.0, 6.6, 136.0, 1.0, 136.0, 3.0 ],
    ["bra",      "BRA",      81.2, 6.8, 136.1, 1.0, 136.1, 3.0 ],
    ["cgc",      "CGC",      80.2, 7.4, 135.3, 0.6, 135.3, 3.0 ],
    ["gba",      "GBA",      80.0, 7.3, 135.2, 1.3, 136.5, 2.75],
    ["gradd_v1", "GRADD V1", 80.3, 6.4, 135.3, 1.0, 136.5, 2.75],
    ["gradd_v2", "GRADD V2", 80.2, 7.4, 135.3, 0.6, 135.3, 3.0 ],
    ["manafix",  "MANAFIX",  80.2, 6.2, 136.0, 0.6, 136.5, 2.75],
    ["ocd",      "OCD",      82.0, 6.6, 136.0, 1.0, 136.0, 3.0 ],
    ["pcg",      "PCG",      80.0, 7.5, 135.0, 0.6, 135.0, 3.0 ],
    ["psa",      "PSA",      80.2, 6.2, 136.0, 0.6, 136.5, 2.75],
];
g = graders[search([grader], graders, 1, 0)[0]];
assert(g != undef, str("unknown grader: ", grader));

label = g[1];
slab_w = g[2];
slab_t = g[3];
slab_h = g[4];
clearance_w = g[5];
section_slab_h = g[6];
slab_top_gap = g[7];

// --- SLOTS ---
clearance_t = 1.2;        // 0.6/side
slot_w = slab_w + clearance_w;
slot_t = slab_t + clearance_t;
slot_depth = 100.0;
divider = 1.6;
floor_t = 3.0;
assert(slots == 2 || slots == 3, "slots must be 2 or 3");
fn = 60;
tab_length = 8.0;

// --- FLUSH LID (as the slab boxes) ---
band_wall = 2.4;
lid_tol = 0.4;
lid_wall = 2.0;
wall = band_wall + lid_tol + lid_wall; // = 4.8
outer_r = 4.0;
step = lid_tol + lid_wall;

inner_l = (slot_t * slots) + (divider * (slots - 1));
box_w = slot_w + (wall * 2);
box_l = inner_l + (wall * 2);
box_h = slot_depth + floor_t;

lid_overlap = 7.0;
seam_z = box_h - lid_overlap;

lid_top = 3.0;
lid_w = box_w;
lid_l = box_l;
lid_h = (floor_t + section_slab_h + slab_top_gap) - seam_z + lid_top;

// --- DOVETAIL ---
// Trapezoid, narrow at the wall, wide at the tip; vertical, so it prints
// without overhangs. Groove = rail + dt_clear per side.
dt_offsets = [-22, 22];   // rail centers from the module center (X)
dt_neck = 8.0;
dt_tip = 11.0;
dt_depth = 2.0;           // rail height; groove leaves 2.8 mm of the 4.8 mm wall
dt_clear = 0.25;          // per side, sliding fit
dt_h = seam_z;            // rails/grooves stop at the lid seam
dt_lead = 1.0;            // groove flare at the bottom (elephant foot, easy start)

// --- ENGRAVE ---
// On the two short walls (the ones that stay visible in a row), reading up.
engrave_font = "Liberation Sans:style=Bold";
engrave_size = 8;
engrave_depth = 0.8;
engrave_z = seam_z / 2;

echo(str(label, ": slot=", slot_w, " x ", slot_t, " module=", box_w, " x ", box_l,
         " (+", dt_depth, " rail) x ", box_h, ", closed h=", seam_z + lid_h, " lid h=", lid_h));
echo(str("row pitch=", box_l, " mm per module (", slots, " slabs)"));

module rounded_box_solid(w, l, h, r) {
    translate([r, r, 0])
    minkowski() {
        cube([w - r*2, l - r*2, h - 0.1]);
        cylinder(r=r, h=0.1, $fn=fn);
    }
}

// 2D dovetail profile, base on y = 0, growing toward +y.
module dt_profile(neck, tip, depth) {
    polygon([[-neck/2, 0], [neck/2, 0], [tip/2, depth], [-tip/2, depth]]);
}

module rails() {
    for (dx = dt_offsets)
        translate([box_w/2 + dx, box_l - 0.01, 0])
            linear_extrude(dt_h)
                dt_profile(dt_neck, dt_tip, dt_depth + 0.01);
}

// Mirrored into the -Y wall; open at the bottom and at the seam.
module grooves() {
    c = dt_clear;
    for (dx = dt_offsets)
        translate([box_w/2 + dx, 0, 0]) {
            translate([0, -0.01, -1])
                linear_extrude(dt_h + 1 + 0.01)
                    dt_profile(dt_neck + c*2, dt_tip + c*2, dt_depth + c + 0.01);
            // bottom lead-in
            translate([0, -0.01, -0.01])
                linear_extrude(dt_lead, scale=[(dt_tip + c*2) / (dt_tip + c*2 + dt_lead*2), 1])
                    dt_profile(dt_neck + c*2 + dt_lead*2, dt_tip + c*2 + dt_lead*2, dt_depth + c + 0.01);
        }
}

module slotted_body() {
    difference() {
        union() {
            rounded_box_solid(box_w, box_l, seam_z, outer_r);
            translate([step, step, 0])
                rounded_box_solid(box_w - step*2, box_l - step*2, box_h, outer_r - step);
            rails();
        }

        for (i = [0 : slots - 1])
            translate([wall, wall + i * (slot_t + divider), floor_t])
                cube([slot_w, slot_t, slot_depth + 1]);

        eps = 0.01;
        for (i = [0 : slots - 2]) {
            divider_y = wall + slot_t + i * (slot_t + divider);
            translate([wall + tab_length, divider_y - eps, floor_t])
                cube([slot_w - (tab_length * 2), divider + eps*2, slot_depth + 1]);
        }

        grooves();
    }
}

module engrave_label() {
    linear_extrude(engrave_depth + 1)
        rotate(90)
            text(label, size=engrave_size, font=engrave_font,
                 halign="center", valign="center");
}

module engraves() {
    translate([engrave_depth, box_l/2, engrave_z])
        rotate([90, 0, -90]) engrave_label();

    translate([box_w - engrave_depth, box_l/2, engrave_z])
        rotate([90, 0, 90]) engrave_label();
}

module holder() {
    difference() {
        slotted_body();
        engraves();
    }
}

module lid() {
    difference() {
        rounded_box_solid(lid_w, lid_l, lid_h, outer_r);
        translate([lid_wall, lid_wall, lid_top])
            rounded_box_solid(lid_w - lid_wall*2, lid_l - lid_wall*2, lid_h, outer_r - lid_wall);
    }
}

module seated_lid() {
    translate([box_w/2, box_l/2, seam_z + lid_h])
        rotate([180, 0, 0])
            translate([-lid_w/2, -lid_l/2, 0])
                lid();
}

if (render_mode == "holder") {
    holder();
} else if (render_mode == "lid") {
    lid();
} else if (render_mode == "print") {
    holder();
    translate([box_w + 15, 0, 0]) lid();
} else if (render_mode == "row") {
    // Three coupled modules, the middle one closed.
    for (k = [0 : 2])
        translate([0, k * box_l, 0]) {
            holder();
            if (k == 1) seated_lid();
        }
} else if (render_mode == "top") {
    // Two modules coupled, cut just above the floor: check the dovetail fit.
    intersection() {
        union() { holder(); translate([0, box_l, 0]) holder(); }
        translate([-10, -10, 20]) cube([box_w + 20, box_l*2 + 20, 1]);
    }
}
