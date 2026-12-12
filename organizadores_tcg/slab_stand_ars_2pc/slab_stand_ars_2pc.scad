// Display stand for 2 ARS graded slabs, side by side.
// One low block with one pocket per slab: the slabs drop in from the top and
// lean back 10 deg, resting on the back wall of the pocket. The pockets are
// closed at both ends, so each slab is located and cannot slide sideways.
//
// ARS slab (user's measurement, 2026-12-11): 10 x 83.6 x 131.3 mm. It is much
// thicker and a bit wider/shorter than every other grader in the repo, so it
// fits none of the slab_modulo / slab_stand_escada grooves.
//
// Prints as it stands (flat on the bed): no supports, no bridges. The outer
// faces slope inward and the pocket only leans 10 deg.
//
// Export:
//   "C:/Program Files/OpenSCAD/openscad.com" -o <abs>/slab_stand_ars_2pc.stl <abs>/slab_stand_ars_2pc.scad
// Fit test (single pocket, about half the print):
//   "C:/Program Files/OpenSCAD/openscad.com" -D slabs=1 -o <abs>/teste.stl <abs>/slab_stand_ars_2pc.scad

render_mode = "print"; // "print" or "display" (with slab proxies)

// --- SLABS ---
slabs = 2;
slab_t = 10.0;
slab_w = 83.6;
slab_h = 131.3;
clearance_t = 0.8;        // 0.4/side: must drop in freely, the lean takes up the slack
clearance_w = 1.0;        // 0.5/side

// --- POCKETS ---
lean = 10;                // degrees the slabs lean back
slot_depth = 14;          // pocket depth, measured along the lean
slot_w = slab_t + clearance_t;      // 10.8, perpendicular to the lean
pocket_w = slab_w + clearance_w;    // 84.6
gap = 6;                  // wall between the two pockets
mouth = 1.0;              // 45 deg chamfer around the pocket mouth

// --- BODY ---
floor_t = 3;              // minimum material under the pocket
front_lip = 4;            // top land in front of the pocket
side_wall = 3.2;          // top land at each end
base_d = 60;              // depth at the bed (the leaning slab stays inside it)
face_slope = 25;          // degrees the front/back faces slope inward
side_inset = 3;           // how much each end face slopes inward
corner_r = 4;
fn = 48;

base_h = ceil(slot_depth * cos(lean) + slot_w * sin(lean) + floor_t); // 19
inset = base_h * tan(face_slope);
top_d = base_d - 2 * inset;
top_w = slabs * pocket_w + (slabs - 1) * gap + 2 * side_wall;
base_w = top_w + 2 * side_inset;
slot_x = inset + front_lip;         // front edge of the pocket at the top surface
slot_mouth = slot_w / cos(lean);    // pocket size along X at the top surface

function pocket_y(i) = side_inset + side_wall + i * (pocket_w + gap);

// how far back the top of the slab reaches: must stay over the base
slab_back_x = slot_x + slot_mouth + (slab_h - slot_depth) * sin(lean);
echo(str("stand: ", base_w, " wide x ", base_d, " deep x ", base_h, " tall; slab top reaches x=",
         slab_back_x, " of ", base_d, "; top of slab at z=",
         base_h + (slab_h - slot_depth) * cos(lean)));
assert(slab_back_x <= base_d - 5, "slab leans past the base: raise base_d");
assert(top_d >= front_lip + slot_mouth + 6, "top too shallow for the pocket: raise base_d");

module rrect(d, w, r) {
    translate([r, r]) offset(r = r, $fn = fn) square([d - 2 * r, w - 2 * r]);
}

module body() {
    hull() {
        linear_extrude(height = 0.01) rrect(base_d, base_w, corner_r);
        translate([inset, side_inset, base_h - 0.01])
            linear_extrude(height = 0.01) rrect(top_d, top_w, corner_r);
    }
}

// Leaning box, front-top edge on the top surface, top leaning toward the back
module pocket(i) {
    translate([slot_x, pocket_y(i), base_h])
        rotate([0, lean, 0])
            translate([0, 0, -slot_depth])
                cube([slot_w, pocket_w, slot_depth + 20]);
    // chamfered mouth so the slab finds the pocket
    hull() {
        translate([slot_x - mouth, pocket_y(i) - mouth, base_h])
            cube([slot_mouth + 2 * mouth, pocket_w + 2 * mouth, 0.01]);
        translate([slot_x - mouth * tan(lean), pocket_y(i), base_h - mouth])
            cube([slot_mouth, pocket_w, 0.01]);
    }
}

module stand() {
    difference() {
        body();
        for (i = [0 : slabs - 1]) pocket(i);
    }
}

module slab_proxies() {
    for (i = [0 : slabs - 1])
        color("lightblue", 0.5)
        translate([slot_x, pocket_y(i), base_h])
            rotate([0, lean, 0])
                translate([clearance_t / 2, clearance_w / 2, -slot_depth])
                    cube([slab_t, slab_w, slab_h]);
}

stand();
if (render_mode == "display") slab_proxies();
