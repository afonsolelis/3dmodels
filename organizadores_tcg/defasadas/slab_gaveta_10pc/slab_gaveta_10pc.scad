// Stackable slab drawer, 10 slabs per unit (copy of slab_gaveta_5pc with slots = 10) ("card catalog" style).
//
// The slabs stand on their LONG edge in the drawer, side by side, running
// front-to-back. Pull the drawer out and flip the slabs sideways like file
// cards: the guide ribs are only rib_h tall, so every slab can lean ~8 deg
// (~11 mm at the top) and open a gap to pinch its neighbour and lift it.
// (First print, 2026-11-29, had 35/50 mm ribs: 2.8 mm gaps, no way to grip.)
//
// Housing: a sleeve open at the front. Stacking: the top has a 2 mm rim and
// the bottom a 2 mm foot inset to fit inside the rim of the unit below, so a
// stack cannot slide.
//
// Print: housing standing on its BACK face (no bridges, no supports), drawer
// floor down. 10pc: two STLs (together they do not fit the bed).
//
// Export (per grader):
//   "C:/Program Files/OpenSCAD/openscad.com" -D 'grader="ags"' -D 'render_mode="print_housing"' -o <abs>/slab_gaveta_10pc_ags_carcaca.stl <abs>/slab_gaveta_10pc.scad
//   "C:/Program Files/OpenSCAD/openscad.com" -D 'grader="ags"' -D 'render_mode="print_drawer"'  -o <abs>/slab_gaveta_10pc_ags_gaveta.stl  <abs>/slab_gaveta_10pc.scad

grader = "ags";
slots = 10;
render_mode = "print"; // "print", "print_housing", "print_drawer", "assembled", "open", "stack", "housing", "drawer"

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
slab_w = g[2];   // standing height in the drawer
slab_t = g[3];
slab_h = g[4];   // length front-to-back
clearance_w = g[5];

fn = 60;

// --- DRAWER ---
clearance_t = 1.2;
slot_t = slab_t + clearance_t;
divider = 1.6;
d_wall = 1.6;             // sides and back
d_front = 3.0;            // front panel
d_floor = 2.0;
slot_l = slab_h + clearance_w;
top_gap = 1.0;            // slab top to housing ceiling (minus the slide tolerance)
side_h = 35.0;            // drawer side walls (low, so slabs can be pinched)
back_h = 50.0;            // back wall
rib_h = 8.0;              // guide ribs above the floor (low = slabs can lean)
rib_tip = 2.0;            // pointed lead-in on top of the ribs
rib_len = 8.0;            // guide ribs on the front and back inner faces

inner_w = slot_t * slots + divider * (slots - 1);
dw = inner_w + d_wall * 2;
dl = d_front + slot_l + d_wall;
dh = d_floor + slab_w + top_gap;

// --- PULL HANDLE (relief on the front panel) ---
// Side profile: 45 deg underside (prints without support, drawer floor down),
// flat channel, raised front lip. Hook the fingers over the lip, into the
// channel, and pull.
pull_out = 20.0;          // how far it sticks out of the front
pull_lip = 8.0;           // lip height above the channel floor
pull_t = 3.0;             // lip thickness
pull_w = min(dw - 10, 60);
pull_top = dh - 4;        // top of the lip
pull_zf = pull_top - pull_lip;                 // channel floor
pull_z0 = pull_zf - (pull_out - pull_t) - 2;   // where the underside meets the face

// --- HOUSING ---
slide_tol = 0.5;          // per side (and top)
shell = 2.0;
shell_floor = 3.0;
back_clear = 0.5;
open_w = dw + slide_tol * 2;
open_h = dh + slide_tol;  // drawer rests on the floor
cav_d = dl + back_clear;
W = open_w + shell * 2;
D = cav_d + shell;
H = shell_floor + open_h + shell;

rim_h = 2.0;
rim_t = 2.0;
stack_tol = 0.3;
foot_in = rim_t + stack_tol;
foot_h = rim_h;

// --- ENGRAVE ---
engrave_font = "Liberation Sans:style=Bold";
engrave_size = 9;
engrave_depth = 0.8;

echo(str(label, ": drawer ", dw, " x ", dl, " x ", dh, " | housing ", W, " x ", D,
         " x ", H + rim_h, " (stack pitch ", H, ")"));

module housing() {
    difference() {
        union() {
            translate([foot_in, foot_in, 0]) cube([W - foot_in*2, D - foot_in*2, foot_h + 0.01]);
            translate([0, 0, foot_h]) cube([W, D, H - foot_h]);
            difference() {
                translate([0, 0, H - 0.01]) cube([W, D, rim_h + 0.01]);
                translate([rim_t, rim_t, H - 1]) cube([W - rim_t*2, D - rim_t*2, rim_h + 2]);
            }
        }
        translate([shell, -1, shell_floor]) cube([open_w, cav_d + 1, open_h]);
    }
}

module pull_handle() {
    P = pull_out;
    translate([dw/2 - pull_w/2, 0.01, 0])
        rotate([90, 0, 90])   // 2D (y, z) -> extrude along +X
            linear_extrude(pull_w)
                polygon([[0, pull_z0], [-P, pull_z0 + P], [-P, pull_top],
                         [-P + pull_t, pull_top], [-P + pull_t, pull_zf], [0, pull_zf]]);
}

module rib() {
    z = d_floor + rib_h;
    translate([0, rib_len, 0]) rotate([90, 0, 0])
        linear_extrude(rib_len)
            polygon([[0, 0], [divider, 0], [divider, z], [divider/2 + 0.2, z + rib_tip],
                     [divider/2 - 0.2, z + rib_tip], [0, z]]);
}

module drawer() {
    eps = 0.01;
    pull_handle();
    difference() {
        union() {
            cube([dw, dl, d_floor]);                                    // floor
            cube([dw, d_front, dh]);                                     // front panel
            translate([0, dl - d_wall, 0]) cube([dw, d_wall, back_h]);   // back
            cube([d_wall, dl, side_h]);                                  // sides
            translate([dw - d_wall, 0, 0]) cube([d_wall, dl, side_h]);
            // guide ribs between slots
            for (i = [0 : slots - 2]) {
                x = d_wall + slot_t + i * (slot_t + divider);
                translate([x, d_front - eps, 0]) rib();
                translate([x, dl - d_wall - rib_len + eps, 0]) rib();
            }
        }
        // label on the front
        translate([dw/2, engrave_depth, pull_z0 / 2])
            rotate([90, 0, 0])
                linear_extrude(engrave_depth + 1)
                    text(label, size=engrave_size, font=engrave_font, halign="center", valign="center");
    }
}

module drawer_in_place(out = 0) {
    translate([shell + slide_tol, -out, shell_floor]) drawer();
}

if (render_mode == "print") {
    // housing on its back face
    translate([0, 0, D]) rotate([-90, 0, 0]) housing();
    translate([W + 10, 0, 0]) drawer();
} else if (render_mode == "print_housing") {
    translate([0, 0, D]) rotate([-90, 0, 0]) housing();
} else if (render_mode == "print_drawer") {
    drawer();
} else if (render_mode == "housing") {
    housing();
} else if (render_mode == "drawer") {
    drawer();
} else if (render_mode == "assembled") {
    housing(); drawer_in_place();
} else if (render_mode == "open") {
    housing(); drawer_in_place(110);
} else if (render_mode == "stack") {
    for (k = [0 : 2]) translate([0, 0, k * H]) { housing(); drawer_in_place(k == 1 ? 100 : 0); }
}
