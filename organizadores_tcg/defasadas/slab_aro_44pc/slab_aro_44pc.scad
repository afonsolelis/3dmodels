// Slab "ring drawers": every slab lies FLAT in its own thin frame (aro), and the
// frames slide on side rails in a stackable housing, one above the other.
// 44 slabs: 2 columns of 22, the most that fits the AD5X 220 x 220 bed
// with room for a ~5 mm brim.
//
// Pull one ring out by its tab and push the slab up with a finger through the
// open bottom. Gravity keeps the slab in, so there are no clips.
// Tabs alternate left / right (ring and mirrored ring) to leave finger room;
// the hole in the tab lets a fingertip hook it.
//
// Print: rings lip down; housing standing on its BACK (use brim). No supports.
//
// Export (two STLs, they do not fit the bed together; print the ring pair 22 times):
//   "C:/Program Files/OpenSCAD/openscad.com" -D 'grader="ags"' -D 'render_mode="print_housing"' -o <abs>/slab_aro_44pc_ags_caixa.stl <abs>/slab_aro_44pc.scad
//   "C:/Program Files/OpenSCAD/openscad.com" -D 'grader="ags"' -D 'render_mode="print_pair"' -o <abs>/slab_aro_44pc_ags_aros_par.stl <abs>/slab_aro_44pc.scad

grader = "ags";
slots = 22;               // per column
cols = 2;                 // columns side by side
render_mode = "assembled"; // "print", "print_housing", "print_ring", "print_ring_mirror", "print_pair", "assembled", "open", "none"

// [key, slab_w, slab_t, slab_h]
graders = [
    ["ags",      80.0, 7.2, 135.2],
    ["ap",       82.0, 6.6, 136.0],
    ["bra",      81.2, 6.8, 136.1],
    ["cgc",      80.2, 7.4, 135.3],
    ["gba",      80.0, 7.3, 135.2],
    ["gradd_v1", 80.3, 6.4, 135.3],
    ["gradd_v2", 80.2, 7.4, 135.3],
    ["manafix",  80.2, 6.2, 136.0],
    ["ocd",      82.0, 6.6, 136.0],
    ["pcg",      80.0, 7.5, 135.0],
    ["psa",      80.2, 6.2, 136.0],
];
g = graders[search([grader], graders, 1, 0)[0]];
assert(g != undef, str("unknown grader: ", grader));
slab_w = g[1];
slab_t = g[2];
slab_h = g[3];

// --- RING (X = width, Y = depth, front at y=0, Z = up) ---
clear = 1.0;              // slab to ring, total
wall = 3.0;
lip = 4.0;                // inward lip the slab rests on
lip_t = 1.2;
corner = 2.0;
foot_cut = 0.4;           // elephant-foot relief on the bed side

// --- RAILS ---
slide_w = 0.8;            // ring width play, total
slide_z = 0.6;            // ring height play, total
rail_t = 1.6;
rail_w = 2.8;             // < wall: stays clear of the slab even with the ring pushed aside
slab_gap = 0.8;           // slab top to the ring above

pitch = lip_t + slab_t + slab_gap;
rw = slab_w + clear + wall * 2;
rl = slab_h + clear + wall * 2;
rh = pitch - rail_t - slide_z;     // ring height; the slab sticks out above it
assert(rail_w < wall, "rail would hit the slab with the ring pushed aside");

// --- TAB ---
tab_out = 18.0;
tab_w = 25.0;
tab_t = 2.0;
tab_edge = 6.0;           // from the ring edge
tab_hole = 12.0;

// --- HOUSING ---
shell = 2.4;
shell_top = 2.0;
shell_floor = 3.0;
back_clear = 0.5;
open_w = rw + slide_w;
open_h = pitch * slots;
cav_d = rl + back_clear;
cpitch = open_w + shell;   // columns share the middle wall
W = cpitch * cols + shell;
D = cav_d + shell;
H = shell_floor + open_h + shell_top;

// --- STACKING (ridges on the top side edges, matching rebates underneath) ---
// Prints as plain vertical walls with the housing on its back: no supports.
// Closed at the rear, so pulling a drawer cannot drag the box above forward.
ridge_h = 1.2;
ridge_w = 4.0;            // base; outer side flush with the wall, inner side 45 deg
ridge_end = 4.0;          // ridge stops this far from the back
ridge_play = 0.3;

// --- ENGRAVE (both outer side walls) ---
// label = grader key in capitals, "_" -> space
function cap(c) = c == "_" ? " " : (ord(c) >= 97 && ord(c) <= 122) ? chr(ord(c) - 32) : c;
function join(v, i = 0) = i < len(v) ? str(v[i], join(v, i + 1)) : "";
label = join([for (c = grader) cap(c)]);
engrave_font = "Liberation Sans:style=Bold";
engrave_depth = 0.6;      // shallow: prints sideways without support, leaves 1.8 mm
engrave_size = min(36, H * 0.5, D * 0.8 / (len(label) * 0.9));

echo(str(grader, ": ring ", rw, " x ", rl, " (+", tab_out, ") x ", rh, " | housing ", W, " x ", D, " x ", H + ridge_h,
         " | pitch ", pitch, " finger gap ", pitch * 2 - tab_t));

module rrect(l, w, r) {
    translate([r, r]) offset(r = r, $fn = 32) square([l - r*2, w - r*2]);
}

module ring() {
    difference() {
        hull() {   // 45 deg relief at the bed
            linear_extrude(0.01) offset(delta = -foot_cut) rrect(rw, rl, corner);
            translate([0, 0, foot_cut]) linear_extrude(rh - foot_cut) rrect(rw, rl, corner);
        }
        translate([wall, wall, lip_t]) cube([slab_w + clear, slab_h + clear, rh]);
        translate([wall + lip, wall + lip, -1])
            linear_extrude(rh + 2) rrect(slab_w + clear - lip*2, slab_h + clear - lip*2, 6);
    }
    // tab, rooted in the front wall
    translate([tab_edge, -tab_out, 0]) {
        linear_extrude(tab_t) difference() {
            union() {
                rrect(tab_w, tab_out + wall - 0.5, 5);
                translate([0, tab_out - 4]) square([tab_w, 4 + wall - 0.5]);
            }
            translate([tab_w/2, 8.5]) circle(d = tab_hole, $fn = 48);
        }
        // root gusset
        translate([0, tab_out + 0.5, tab_t - 0.01]) rotate([90, 0, 90])
            linear_extrude(tab_w) polygon([[0, 0], [-3.5, 0], [-0.5, 3], [0, 3]]);
    }
}
module ring_m() { translate([rw, 0, 0]) mirror([1, 0, 0]) ring(); }
module ring_n(i) { if (i % 2 == 0) ring(); else ring_m(); }

// bar along Y on the left edge (x from x0), inner side and rear end at 45 deg
module bar(h, x0, x1, y0, y1) {
    hull() {
        translate([x0, y0, -0.01]) cube([x1 - x0, y1 - y0, 0.01]);
        translate([x0, y0, h - 0.01]) cube([x1 - x0 - h, y1 - y0 - h, 0.01]);
    }
}
module both_edges() { children(); translate([W, 0, 0]) mirror([1, 0, 0]) children(); }
module ridge() { bar(ridge_h, 0, ridge_w, 0, D - ridge_end); }
module groove() { bar(ridge_h + 0.2, -1, ridge_w + 0.2 + ridge_play, -1, D - ridge_end + 0.2 + ridge_play); }

module label_cut() {
    z = H / 2 + ridge_h / 2;
    for (side = [0, 1])
        translate([side == 0 ? engrave_depth : W - engrave_depth, D / 2, z])
            rotate([90, 0, side == 0 ? -90 : 90])
                linear_extrude(engrave_depth + 1)
                    text(label, size = engrave_size, font = engrave_font,
                         halign = "center", valign = "center", $fn = 48);
}

module housing() {
    difference() {
        cube([W, D, H]);
        for (c = [0 : cols - 1])
            translate([shell + c * cpitch, -1, shell_floor]) cube([open_w, cav_d + 1, open_h]);
        both_edges() groove();
        label_cut();
    }
    both_edges() translate([0, 0, H]) ridge();
    // side rails (the last pair, under the ceiling, only guides the top ring),
    // pointed at the entrance
    for (c = [0 : cols - 1], i = [1 : slots], x = [shell - 0.5, shell + open_w - rail_w])
        translate([c * cpitch + x, 0, shell_floor + i * pitch - rail_t])
            rotate([90, 0, 90]) linear_extrude(rail_w + 0.5)
                polygon([[0, rail_t/2 - 0.4], [0, rail_t/2 + 0.4], [3, rail_t], [cav_d + 0.5, rail_t],
                         [cav_d + 0.5, 0], [3, 0]]);
}

module ring_at(i, out = 0) {
    translate([shell + slide_w/2, -out, shell_floor + i * pitch + 0.02]) children();
}
module slab() {
    translate([wall + clear/2, wall + clear/2, lip_t + 0.02]) cube([slab_w, slab_h, slab_t]);
}

module print_housing() { translate([0, 0, D]) rotate([-90, 0, 0]) housing(); }

if (render_mode == "print") {
    for (i = [0 : slots - 1]) translate([i * (rw + 5), tab_out, 0]) ring_n(i);
    translate([0, tab_out + rl + 6, 0]) print_housing();
} else if (render_mode == "print_housing") {
    print_housing();
} else if (render_mode == "print_pair") {
    for (i = [0 : 1]) translate([i * (rw + 5), tab_out, 0]) ring_n(i);
} else if (render_mode == "print_ring") {
    ring();
} else if (render_mode == "print_ring_mirror") {
    ring_m();
} else if (render_mode == "assembled" || render_mode == "open") {
    housing();
    for (c = [0 : cols - 1], i = [0 : slots - 1])
        translate([c * cpitch, 0, 0])
        ring_at(i, render_mode == "open" && c == 0 && i == floor(slots/2) ? 100 : 0) {
            ring_n(i);
            if (render_mode == "open") color("lightblue") slab();
        }
}
