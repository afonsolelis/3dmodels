// GRADD V1 graded card holder with removable lid - 19 slabs, SQUARE footprint
// Same slab fit, "GRADD V1" engraving and flush lid as gradd_v1_slab_box_19pc (single row,
// 90.9 x 182.8 mm), but the slots are split into 4 blocks (5+5+5+4) laid out
// as a pinwheel around a small central pocket, so the box is ~137 x 137 mm.
//
// Each block is the single-row layout (slots guided by short side ribs); the
// blocks are separated by full-height walls, which also carry the ribs. The
// block with 4 slots keeps one slot's worth of solid wall next to the center.
//
// Holder + lid side by side do not fit the bed, so it exports two STLs
// (print the holder first, then the lid), like the 40pc box:
//   "C:/Program Files/OpenSCAD/openscad.com" -D 'render_mode="holder"' -o <abs>/gradd_v1_slab_box_19pc_quadrada_caixa.stl <abs>/gradd_v1_slab_box_19pc_quadrada.scad
//   "C:/Program Files/OpenSCAD/openscad.com" -D 'render_mode="lid"'    -o <abs>/gradd_v1_slab_box_19pc_quadrada_tampa.stl <abs>/gradd_v1_slab_box_19pc_quadrada.scad

render_mode = "holder"; // "holder", "lid", "assembled", or "section"

// --- SLAB (same as the other GRADD V1 boxes) ---
slab_w = 80.3;
slab_t = 6.4;
slab_h = 135.3;

// --- SLOTS ---
clearance_w = 1.0;        // 0.5/side: 100 mm slide, elephant foot narrows the bottom
clearance_t = 1.2;        // 0.6/side
slot_t = slab_t + clearance_t;
slot_depth = 100.0;
divider = 1.6;
floor_t = 3.0;
block_slots = [5, 5, 5, 4]; // 19 slabs
fn = 60;
tab_length = 8.0;

// --- PINWHEEL ---
// Block k is block 0 rotated k*90 degrees around the box center.
block_max = max(block_slots);
blk_b = slab_w + clearance_w;                                  // slot width (81.3)
blk_a = (slot_t * block_max) + (divider * (block_max - 1));    // block depth (44.4)
sep = 1.6;                                                     // wall between blocks
inner_s = blk_b + blk_a + sep;                                 // inner square side
center_pocket = blk_b - blk_a - sep;                           // open pocket in the middle

// --- FLUSH LID ---
band_wall = 2.4;
lid_tol = 0.4;
lid_wall = 2.0;
wall = band_wall + lid_tol + lid_wall; // = 4.8
outer_r = 4.0;
step = lid_tol + lid_wall;

box_w = inner_s + (wall * 2);
box_l = box_w;
box_h = slot_depth + floor_t;

lid_overlap = 7.0;
seam_z = box_h - lid_overlap;

// --- LID ---
slab_top_gap = 2.75;      // clearance above a 136.5 mm fit-check slab
section_slab_h = 136.5;
lid_top = 3.0;
lid_w = box_w;
lid_l = box_l;
lid_h = (floor_t + section_slab_h + slab_top_gap) - seam_z + lid_top;

// --- ENGRAVE ---
engrave_lines = ["GRADD V1"];
engrave_line_gap = 1.5;
engrave_font = "Liberation Sans:style=Bold";
engrave_size = 10;        // all four walls are the same (~137 mm face)
engrave_depth = 0.8;
engrave_z = seam_z / 2;

echo(str("slots=", block_slots, " block=", blk_b, " x ", blk_a, " center pocket=", center_pocket));
echo(str("box closed=", box_w, " x ", box_l, " x ", seam_z + lid_h));
echo(str("holder h=", box_h, " lid h=", lid_h));

module rounded_box_solid(w, l, h, r) {
    translate([r, r, 0])
    minkowski() {
        cube([w - r*2, l - r*2, h - 0.1]);
        cylinder(r=r, h=0.1, $fn=fn);
    }
}

// Cut for one block in inner coordinates: slabs parallel to X, stacked in Y
// from the outer wall (y = 0) toward the center.
module block_cut(n) {
    eps = 0.01;
    for (i = [0 : n - 1])
        translate([0, i * (slot_t + divider), 0])
            cube([blk_b, slot_t, slot_depth + 1]);

    for (i = [0 : n - 2])
        translate([tab_length, slot_t + i * (slot_t + divider) - eps, 0])
            cube([blk_b - tab_length*2, divider + eps*2, slot_depth + 1]);
}

module slotted_body() {
    difference() {
        union() {
            rounded_box_solid(box_w, box_l, seam_z, outer_r);
            translate([step, step, 0])
                rounded_box_solid(box_w - step*2, box_l - step*2, box_h, outer_r - step);
        }

        translate([wall, wall, floor_t]) {
            for (k = [0 : 3])
                translate([inner_s/2, inner_s/2, 0])
                    rotate([0, 0, k * 90])
                        translate([-inner_s/2, -inner_s/2, 0])
                            block_cut(block_slots[k]);

            // Center pocket (too small for a slab; saves plastic, holds small stuff).
            translate([blk_a + sep, blk_a + sep, 0])
                cube([center_pocket, center_pocket, slot_depth + 1]);
        }
    }
}

module engrave_label(size) {
    linear_extrude(engrave_depth + 1)
        for (k = [0 : len(engrave_lines) - 1])
            translate([0, ((len(engrave_lines) - 1)/2 - k) * size * engrave_line_gap])
                text(engrave_lines[k], size=size, font=engrave_font,
                     halign="center", valign="center");
}

module engraves() {
    translate([engrave_depth, box_l/2, engrave_z])
        rotate([90, 0, -90]) engrave_label(engrave_size);

    translate([box_w - engrave_depth, box_l/2, engrave_z])
        rotate([90, 0, 90]) engrave_label(engrave_size);

    translate([box_w/2, engrave_depth, engrave_z])
        rotate([90, 0, 0]) engrave_label(engrave_size);

    translate([box_w/2, box_l - engrave_depth, engrave_z])
        rotate([90, 0, 180]) engrave_label(engrave_size);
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

// Slab in the outermost slot of block 0.
module slab_proxy(proxy_h=slab_h) {
    translate([wall + clearance_w/2, wall + clearance_t/2, floor_t])
        cube([slab_w, slab_t, proxy_h]);
}

module assembled_view() {
    holder();
    seated_lid();
}

module section_view() {
    section_y = wall + slot_t/2;
    section_thickness = 1.0;

    module slice() {
        translate([-10, section_y - section_thickness/2, -1])
            cube([box_w + 20, section_thickness, seam_z + lid_h + 3]);
    }

    intersection() { holder(); slice(); }
    intersection() { seated_lid(); slice(); }
    intersection() { slab_proxy(section_slab_h); slice(); }
}

if (render_mode == "holder") {
    holder();
} else if (render_mode == "lid") {
    lid();
} else if (render_mode == "assembled") {
    assembled_view();
} else if (render_mode == "section") {
    section_view();
}
