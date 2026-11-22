// GRADD V1 graded card holder with removable lid - 40 slabs (2 rows of 20)
// Two-row version of ../20pc: same slot fit, a middle wall between the rows.
// Holder and lid together do not fit one bed, so they print separately:
// first the holder, then the lid (two STLs).
// Big part: print with a brim, the 20-slot boxes warped before.
//
// Slab caliper-measured 2026-10-13: 80.3 x 135.3 x 6.2 mm (same fit as the GRADD V1 20pc).
// "GRADD V1" engraved on all four outer walls.
//
// Export:
//   "C:/Program Files/OpenSCAD/openscad.com" -D 'render_mode="holder"' -o <abs>/gradd_v1_slab_box_40pc_caixa.stl <abs>/gradd_v1_slab_box_40pc.scad
//   "C:/Program Files/OpenSCAD/openscad.com" -D 'render_mode="lid"'    -o <abs>/gradd_v1_slab_box_40pc_tampa.stl <abs>/gradd_v1_slab_box_40pc.scad

render_mode = "holder"; // "holder", "lid", "assembled", or "section"

// --- SLAB (GRADD V1) ---
// slab_t = 6.4 on purpose: the first print at 6.2 jammed the slab.
slab_w = 80.3;
slab_t = 6.4;
slab_h = 135.3;

// --- SLOTS ---
clearance_w = 1.0;        // 0.5/side, slot 81.3 mm as the GRADD 20pc
clearance_t = 1.2;        // 0.6/side
slot_w = slab_w + clearance_w;
slot_t = slab_t + clearance_t;
slot_depth = 100.0;
divider = 1.6;            // as the GRADD 20pc (thinner slabs, lid still < 210 mm)
wall = 3.0;
mid_wall = 2.0;           // between the two rows
rows = 2;
slots = 20;               // per row
fn = 60;
tab_length = 8.0;

inner_l = (slot_t * slots) + (divider * (slots - 1));
box_w = slot_w * rows + mid_wall * (rows - 1) + (wall * 2);
box_l = inner_l + (wall * 2);
box_h = slot_depth + wall;

// --- LIP ---
lip_projection = 1.8;
lid_overlap = 7.0;
lip_seat_z = box_h - lid_overlap;
lip_band_h = 1.2;
lip_chamfer_h = lip_projection; // approximately 45 degrees
lip_full_z = lip_seat_z - lip_band_h;
lip_start_z = lip_full_z - lip_chamfer_h;

// --- LID ---
slab_top_gap = 2.75;      // clearance above a 136.5 mm fit-check slab
section_slab_h = 136.5;   // the fit-check slab, used for the lid height
lid_tol = 0.4;
lid_w = box_w + (lid_tol * 2) + (wall * 2);
lid_l = box_l + (lid_tol * 2) + (wall * 2);
lid_h = (wall + section_slab_h + slab_top_gap) - lip_seat_z + wall; // = 49.25

// --- ENGRAVE ---
engrave_text = "GRADD V1";
engrave_font = "Liberation Sans:style=Bold";
engrave_size = 10;        // long walls
engrave_end_size = 10;    // short walls
engrave_depth = 0.8;      // leaves 2.2 mm of the 3 mm wall
engrave_z = lip_start_z / 2;

echo(str("slot=", slot_w, " x ", slot_t, " inner_l=", inner_l));
echo(str("holder=", box_w, " x ", box_l, " x ", box_h,
         " (with lip ", box_w + lip_projection*2, " x ", box_l + lip_projection*2, ")"));
echo(str("lid=", lid_w, " x ", lid_l, " x ", lid_h));
echo(str("slab top z=", wall + slab_h, " lid ceiling z=", lip_seat_z + lid_h - wall));

module rounded_box_solid(w, l, h, r) {
    translate([r, r, 0])
    minkowski() {
        cube([w - r*2, l - r*2, h - 0.1]);
        cylinder(r=r, h=0.1, $fn=fn);
    }
}

function row_x(r) = wall + r * (slot_w + mid_wall);

module slotted_body() {
    difference() {
        rounded_box_solid(box_w, box_l, box_h, 3);

        // The cut overlaps the neighbouring slots by `eps`: float rounding of
        // the pitch can leave a zero-thickness wall (it did on the CGC box).
        eps = 0.01;
        for (r = [0 : rows - 1]) {
            for (i = [0 : slots - 1])
                translate([row_x(r), wall + i * (slot_t + divider), wall])
                    cube([slot_w, slot_t, slot_depth + 1]);

            for (i = [0 : slots - 2]) {
                divider_y = wall + slot_t + i * (slot_t + divider);
                translate([row_x(r) + tab_length, divider_y - eps, wall])
                    cube([slot_w - (tab_length * 2), divider + eps*2, slot_depth + 1]);
            }
        }
    }
}

// Simple external ring with a short 45-degree underside transition.
module concept_lip() {
    difference() {
        union() {
            hull() {
                translate([0, 0, lip_start_z])
                    rounded_box_solid(box_w, box_l, 0.2, 3);

                translate([-lip_projection, -lip_projection, lip_full_z])
                    rounded_box_solid(
                        box_w + lip_projection*2,
                        box_l + lip_projection*2,
                        0.2,
                        3 + lip_projection
                    );
            }

            translate([-lip_projection, -lip_projection, lip_full_z])
                rounded_box_solid(
                    box_w + lip_projection*2,
                    box_l + lip_projection*2,
                    lip_band_h,
                    3 + lip_projection
                );
        }

        // Keep the added material at the exterior perimeter only.
        translate([0.1, 0.1, lip_start_z - 0.1])
            rounded_box_solid(
                box_w - 0.2,
                box_l - 0.2,
                lip_seat_z - lip_start_z + 0.3,
                2.9
            );
    }
}

module engrave_label(size) {
    linear_extrude(engrave_depth + 1)
        text(engrave_text, size=size, font=engrave_font,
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
        union() {
            slotted_body();
            concept_lip();
        }
        engraves();
    }
}

module lid() {
    difference() {
        rounded_box_solid(lid_w, lid_l, lid_h, 4);

        translate([wall, wall, wall])
            rounded_box_solid(
                box_w + (lid_tol * 2),
                box_l + (lid_tol * 2),
                lid_h,
                3
            );
    }
}

module seated_lid() {
    translate([box_w/2, box_l/2, lip_seat_z + lid_h])
        rotate([180, 0, 0])
            translate([-lid_w/2, -lid_l/2, 0])
                lid();
}

module slab_proxy(r=0, i=slots-1, proxy_h=slab_h) {
    translate([
        row_x(r) + clearance_w/2,
        wall + i*(slot_t + divider) + clearance_t/2,
        wall
    ])
        cube([slab_w, slab_t, proxy_h]);
}

module section_view() {
    section_slot = slots - 1;
    section_y = wall + section_slot*(slot_t + divider) + slot_t/2;
    section_thickness = 1.0;

    module slice() {
        translate([-10, section_y - section_thickness/2, -1])
            cube([box_w + 20, section_thickness, lip_seat_z + lid_h + 3]);
    }

    intersection() { holder(); slice(); }
    intersection() { seated_lid(); slice(); }
    for (r = [0 : rows - 1])
        intersection() { slab_proxy(r, section_slot, section_slab_h); slice(); }
}

if (render_mode == "holder") {
    holder();
} else if (render_mode == "lid") {
    lid();
} else if (render_mode == "assembled") {
    holder();
    seated_lid();
} else if (render_mode == "section") {
    section_view();
}
