// Modular slab holder, 20 slots, NO LID: walls go up to the slab top and both
// short walls have a U finger notch to pinch a slab by its edges and pull it.
// Copy of slab_modulo_5pc with slots = 20 (AGS: 90.9 x 208 (+2 rail) x 138.2,
// fits the 220 mm bed; long and tall -> print with a brim). The notch is a
// flat-bottomed U with rounded corners: a semicircle as wide as 20 slots would
// leave the end slabs with no notch at all.
//
// Derived from slab_modulo_2pc (same grader table, slot fit and dovetails):
// the +Y wall has two male dovetail rails, the -Y wall the matching grooves,
// at the same +/-22 mm from the center, so these modules also couple with the
// 2/3-slot modules. Rails now run the full height (no lid seam).
//
// The slabs stand on edge across X; their edges face the short (+/-X) walls,
// which stay free in a row (the long +/-Y walls touch the neighbours), so the
// notches go there.
//
// Export (per grader):
//   "C:/Program Files/OpenSCAD/openscad.com" -D 'grader="ags"' -o <abs>/slab_modulo_20pc_ags.stl <abs>/slab_modulo_20pc.scad

grader = "ags";        // ags, bra, ap, cgc, gba, gradd_v1, gradd_v2, manafix, ocd, pcg, psa
slots = 20;
render_mode = "holder"; // "holder", "row" (3 coupled modules), "top"

// --- SLABS (same numbers as each grader's slab box) ---
// [key, label, slab_w, slab_t, slab_h, clearance_w]
graders = [
    ["ags",      "AGS",      80.0, 7.2, 135.2, 1.3],
    ["ap",       "AP",       82.0, 6.6, 136.0, 1.0],
    ["bra",      "BRA",      81.2, 6.8, 136.1, 1.0],
    ["cgc",      "CGC",      80.2, 7.4, 135.3, 0.6],
    ["gba",      "GBA",      80.0, 7.3, 135.2, 1.3],
    ["gradd_v1", "GRADD V1", 80.3, 6.4, 135.3, 1.0],
    ["gradd_v2", "GRADD V2", 80.2, 7.4, 135.3, 0.6],
    ["manafix",  "MANAFIX",  80.2, 6.2, 136.0, 0.6],
    ["ocd",      "OCD",      82.0, 6.6, 136.0, 1.0],
    ["pcg",      "PCG",      80.0, 7.5, 135.0, 0.6],
    ["psa",      "PSA",      80.2, 6.2, 136.0, 0.6],
];
g = graders[search([grader], graders, 1, 0)[0]];
assert(g != undef, str("unknown grader: ", grader));

label = g[1];
slab_w = g[2];
slab_t = g[3];
slab_h = g[4];
clearance_w = g[5];

// --- SLOTS ---
clearance_t = 1.2;        // 0.6/side
slot_w = slab_w + clearance_w;
slot_t = slab_t + clearance_t;
divider = 1.6;
floor_t = 3.0;
top_drop = 0.0;           // wall top below the slab top (0 = flush with the slab)
slot_depth = slab_h - top_drop;
fn = 60;
tab_length = 8.0;         // side ribs between slots

wall = 4.8;               // same as the 2pc (groove leaves 2.8 mm)
outer_r = 4.0;

inner_l = (slot_t * slots) + (divider * (slots - 1));
box_w = slot_w + (wall * 2);
box_l = inner_l + (wall * 2);
box_h = slot_depth + floor_t;

// --- FINGER NOTCH (both short walls) ---
// U from the top: straight sides, round bottom. Width spans all slots so the
// edge of every slab is reachable; the wall corners stay (wall + margin).
notch_margin = 1.0;                  // wall left beside the notch, past the inner face
notch_w = inner_l - notch_margin*2;
notch_depth = 50.0;                  // from the top to the bottom of the U
notch_r = min(15, notch_w / 2);     // corner radius of the flat-bottomed U

// --- DOVETAIL ---
dt_offsets = [-22, 22];
dt_neck = 8.0;
dt_tip = 11.0;
dt_depth = 2.0;
dt_clear = 0.25;
dt_h = box_h;
dt_lead = 1.0;

// --- ENGRAVE (short walls, below the notch, reading up) ---
engrave_font = "Liberation Sans:style=Bold";
engrave_size = 8;
engrave_depth = 0.8;
engrave_z = (box_h - notch_depth) / 2;

echo(str(label, ": slot=", slot_w, " x ", slot_t, " module=", box_w, " x ", box_l,
         " (+", dt_depth, " rail) x ", box_h, ", notch ", notch_w, " w x ", notch_depth, " deep"));

module rounded_box_solid(w, l, h, r) {
    translate([r, r, 0])
    minkowski() {
        cube([w - r*2, l - r*2, h - 0.1]);
        cylinder(r=r, h=0.1, $fn=fn);
    }
}

module dt_profile(neck, tip, depth) {
    polygon([[-neck/2, 0], [neck/2, 0], [tip/2, depth], [-tip/2, depth]]);
}

module rails() {
    for (dx = dt_offsets)
        translate([box_w/2 + dx, box_l - 0.01, 0])
            linear_extrude(dt_h)
                dt_profile(dt_neck, dt_tip, dt_depth + 0.01);
}

module grooves() {
    c = dt_clear;
    for (dx = dt_offsets)
        translate([box_w/2 + dx, 0, 0]) {
            translate([0, -0.01, -1])
                linear_extrude(dt_h + 2)
                    dt_profile(dt_neck + c*2, dt_tip + c*2, dt_depth + c + 0.01);
            translate([0, -0.01, -0.01])
                linear_extrude(dt_lead, scale=[(dt_tip + c*2) / (dt_tip + c*2 + dt_lead*2), 1])
                    dt_profile(dt_neck + c*2 + dt_lead*2, dt_tip + c*2 + dt_lead*2, dt_depth + c + 0.01);
        }
}

// U profile in the YZ plane, cut through both short walls (and the side ribs).
module notches() {
    yc = box_l / 2;
    z0 = box_h - notch_depth;             // bottom of the U
    translate([-1, 0, 0])
        rotate([90, 0, 90])
            linear_extrude(box_w + 2)
                translate([yc, z0])
                    hull() {
                        for (s = [-1, 1])
                            translate([s * (notch_w/2 - notch_r), notch_r])
                                circle(r=notch_r, $fn=fn);
                        translate([-notch_w/2, notch_r]) square([notch_w, notch_depth]);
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
        union() {
            rounded_box_solid(box_w, box_l, box_h, outer_r);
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
        notches();
        engraves();
    }
}

if (render_mode == "holder") {
    holder();
} else if (render_mode == "row") {
    for (k = [0 : 2]) translate([0, k * box_l, 0]) holder();
} else if (render_mode == "top") {
    intersection() {
        union() { holder(); translate([0, box_l, 0]) holder(); }
        translate([-10, -10, 20]) cube([box_w + 20, box_l*2 + 20, 1]);
    }
}
