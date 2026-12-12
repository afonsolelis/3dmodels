// GRADD V1 graded card holder with removable lid - 7 slabs, flush lid
// 7-slot copy of gradd_v1_slab_box_10pc (same slab fit and lid).
// Slab and slot fit re-measured on 2026-10-30 (the 20-slot boxes still use the
// old 80.2 x 6.2 x 136 numbers). "GRADD V1 / EXTENDED" (two lines) engraved on all four outer walls.
//
// The slabs stand on edge in 7 slots, guided by short side ribs. Flush lid
// (2026-11-22): the top 7 mm of the holder wall is stepped in and the lid
// slides over it, resting on the step, so the closed box is a smooth block.
//
// Export (combined STL = holder + lid side by side, print orientation):
//   "C:/Program Files/OpenSCAD/openscad.com" -o <abs>/gradd_v1_slab_box_7pc.stl <abs>/gradd_v1_slab_box_7pc.scad

render_mode = "print"; // "print", "holder", "lid", "assembled", or "section"

// --- SLAB (PSA size) ---
// Caliper-measured bare slab (2026-10-13): 80.3 x 135.3 x 6.2 mm, same for
// GRADD, GBA, PSA and CAPY except thickness (~0.1 mm). slab_t = 6.4 on purpose
// (thickest brand + margin): the first print at 80.2 x 6.2 jammed the slab.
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
slots = 7;
fn = 60;
tab_length = 8.0;

// --- FLUSH LID ---
// The lid wall sits in a step cut into the top of the holder wall, so the
// closed box is one flat-sided block (no lip, no lid edge sticking out).
band_wall = 2.4;          // holder wall inside the lid (top lid_overlap mm)
lid_tol = 0.4;            // per side, same fit as the lipped version
lid_wall = 2.0;
wall = band_wall + lid_tol + lid_wall; // = 4.8, holder wall below the seam
outer_r = 4.0;            // outer corner radius, same on holder and lid
step = lid_tol + lid_wall;

inner_l = (slot_t * slots) + (divider * (slots - 1));
box_w = (slab_w + clearance_w) + (wall * 2);
box_l = inner_l + (wall * 2);
box_h = slot_depth + floor_t;

lid_overlap = 7.0;
seam_z = box_h - lid_overlap;  // where the lid's open edge rests

// --- LID ---
slab_top_gap = 2.75;      // clearance above a 136.5 mm fit-check slab
section_slab_h = 136.5;   // the fit-check slab, used for the lid height
lid_top = 3.0;
lid_w = box_w;
lid_l = box_l;
lid_h = (floor_t + section_slab_h + slab_top_gap) - seam_z + lid_top;

// --- ENGRAVE ---
engrave_lines = ["GRADD V1", "EXTENDED"];
engrave_line_gap = 1.5;   // x size, baseline to baseline
engrave_font = "Liberation Sans:style=Bold";
engrave_size = 9;         // long walls (72.4 mm face)
engrave_end_size = 10;    // short walls (90.9 mm face)
engrave_depth = 0.8;      // leaves 4.0 mm of the 4.8 mm wall
engrave_z = seam_z / 2;

echo(str("slot_t=", slot_t, " inner_l=", inner_l));
echo(str("box closed=", box_w, " x ", box_l, " x ", seam_z + lid_h));
echo(str("holder h=", box_h, " lid h=", lid_h));
echo(str("slab top z=", floor_t + slab_h, " lid ceiling z=", seam_z + lid_h - lid_top));

module rounded_box_solid(w, l, h, r) {
    translate([r, r, 0])
    minkowski() {
        cube([w - r*2, l - r*2, h - 0.1]);
        cylinder(r=r, h=0.1, $fn=fn);
    }
}

module slotted_body() {
    difference() {
        union() {
            rounded_box_solid(box_w, box_l, seam_z, outer_r);
            translate([step, step, 0])
                rounded_box_solid(box_w - step*2, box_l - step*2, box_h, outer_r - step);
        }

        for (i = [0 : slots - 1]) {
            translate([wall, wall + i * (slot_t + divider), floor_t])
                cube([slab_w + clearance_w, slot_t, slot_depth + 1]);
        }

        // The cut overlaps the neighbouring slots by `eps`: float rounding of
        // the pitch can leave a zero-thickness wall (it did on the CGC box).
        eps = 0.01;
        for (i = [0 : slots - 2]) {
            divider_y = wall + slot_t + i * (slot_t + divider);

            translate([wall + tab_length, divider_y - eps, floor_t])
                cube([(slab_w + clearance_w) - (tab_length * 2), divider + eps*2, slot_depth + 1]);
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

// One label per wall, readable from outside.
module engraves() {
    translate([engrave_depth, box_l/2, engrave_z])
        rotate([90, 0, -90]) engrave_label(engrave_size);

    translate([box_w - engrave_depth, box_l/2, engrave_z])
        rotate([90, 0, 90]) engrave_label(engrave_size);

    translate([box_w/2, engrave_depth, engrave_z])
        rotate([90, 0, 0]) engrave_label(engrave_end_size);

    translate([box_w/2, box_l - engrave_depth, engrave_z])
        rotate([90, 0, 180]) engrave_label(engrave_end_size);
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

module slab_proxy(i=slots-1, proxy_h=slab_h) {
    translate([
        wall + clearance_w/2,
        wall + i*(slot_t + divider) + clearance_t/2,
        floor_t
    ])
        cube([slab_w, slab_t, proxy_h]);
}

// Lid centered on the holder's length so the pair stays within 210 mm in Y.
module print_layout() {
    holder();
    translate([box_w + 15, 0, 0]) lid();
}

module assembled_view() {
    holder();
    seated_lid();
}

module section_view() {
    section_slot = slots - 1;
    section_y = wall + section_slot*(slot_t + divider) + slot_t/2;
    section_thickness = 1.0;

    module slice() {
        translate([-10, section_y - section_thickness/2, -1])
            cube([box_w + 20, section_thickness, seam_z + lid_h + 3]);
    }

    intersection() {
        holder();
        slice();
    }

    intersection() {
        seated_lid();
        slice();
    }

    intersection() {
        slab_proxy(section_slot, section_slab_h);
        slice();
    }
}

if (render_mode == "print") {
    print_layout();
} else if (render_mode == "holder") {
    holder();
} else if (render_mode == "lid") {
    lid();
} else if (render_mode == "assembled") {
    assembled_view();
} else if (render_mode == "section") {
    section_view();
}
