// Escadinha (stepped stand) for graded slabs
// Each step has one continuous groove across the whole width, so any slab
// (PSA, CGC, GBA, AGS, GRADD, PCG, Manafix: 80-80.3 mm wide, 6.2-7.4 mm thick)
// fits anywhere along it. The grooves lean back so the slabs rest on the back
// wall of the groove; each step is `rise` higher than the one in front so the
// label/grade of every row stays visible.
//
// The whole part is a 2D side profile extruded along the width, so it prints
// LYING ON ITS SIDE (profile on the bed): no supports, and the groove walls are
// printed in-plane (strong). The body is solid in the model; save filament with
// the slicer (3 walls, 10-15% gyroid infill).
//
// Export (print orientation):
//   "C:/Program Files/OpenSCAD/openscad.com" -o <abs>/slab_stand_escada.stl <abs>/slab_stand_escada.scad

render_mode = "print"; // "print" (on its side) or "display" (standing, with slab proxies)

// --- SHELF (user's shelf, 2026-11-16: 280 mm deep x 250 mm tall) ---
shelf_d = 280;
shelf_h = 250;
lift_out = 12;            // headroom to lift the back slab out of its groove

// --- SLABS ---
slab_w_max = 80.3;        // widest slab in the repo (GRADD)
slab_t_max = 7.4;         // thickest slab in the repo (CGC, with margin)
slab_h = 135.3;
slot_w = slab_t_max + 1.2; // groove width, perpendicular to the lean

// --- LAYOUT ---
steps = 5;                // rows (front to back)
slabs_per_step = 2;       // only sets the width; the groove is continuous
side_gap = 6;             // space at both ends and between slabs
width = slabs_per_step * slab_w_max + (slabs_per_step + 1) * side_gap; // 178.6

// --- PROFILE ---
lean = 10;                // degrees the slabs lean back
rise = 23;                // height difference between steps (label shows above the slab in front)
step_d = 20;              // depth of each step
front_lip = 4;            // material in front of the groove
slot_depth = 12;          // groove depth, measured along the lean
first_h = slot_depth + 5; // top of the front step
back_extra = 4;           // extra material behind the last groove
fn = 48;

total_d = steps * step_d + back_extra;
total_h = first_h + (steps - 1) * rise;
echo(str("stand: ", total_d, " deep x ", total_h, " tall x ", width, " wide; ",
         steps * slabs_per_step, " slabs"));

// highest / deepest point of the slabs in the back row
slab_top_z = first_h + (steps - 1) * rise - slot_depth * cos(lean) + slab_h * cos(lean);
slab_back_x = (steps - 1) * step_d + front_lip + slot_w / cos(lean) + slab_h * sin(lean);
echo(str("back slab top z=", slab_top_z, " (+", lift_out, " to lift out = ", slab_top_z + lift_out,
         " / shelf ", shelf_h, "), back slab reaches x=", slab_back_x, " / shelf ", shelf_d));
assert(slab_top_z + lift_out <= shelf_h, "slabs too tall for the shelf: lower rise or steps");
assert(max(total_d, slab_back_x) <= shelf_d, "stand too deep for the shelf");

function step_top(i) = first_h + i * rise;
function slot_x(i) = i * step_d + front_lip;  // front edge of the groove at the surface

// Staircase outline (x = depth from the front, y = height)
module body_2d() {
    pts = concat(
        [[0, 0]],
        [for (i = [0 : steps - 1]) each [
            [i * step_d, step_top(i)],
            [(i == steps - 1) ? total_d : (i + 1) * step_d, step_top(i)]
        ]],
        [[total_d, 0]]
    );
    polygon(pts);
}

// One leaning groove. Rectangle hanging down from the surface, rotated so its
// top leans toward the back, front-top corner at the surface.
module slot_2d(i, grow = 0) {
    translate([slot_x(i), step_top(i)])
        rotate(-lean)
            translate([-grow, -slot_depth - grow])
                square([slot_w + 2 * grow, slot_depth + grow + 20]);
}

// Little 45 deg chamfer at the groove mouth so slabs drop in easily
module mouth_2d(i) {
    c = 1.2;
    translate([slot_x(i), step_top(i)])
        polygon([[-c, 0.01], [slot_w / cos(lean) + c, 0.01],
                 [slot_w / cos(lean), -c], [0, -c]]);
}

module profile_2d() {
    difference() {
        body_2d();
        for (i = [0 : steps - 1]) { slot_2d(i); mouth_2d(i); }
    }
}

module stand() {
    // standing: profile in the XZ plane, extruded along Y (width)
    rotate([90, 0, 0]) translate([0, 0, -width])
        linear_extrude(height = width) profile_2d();
}

module slab_proxies() {
    for (i = [0 : steps - 1], s = [0 : slabs_per_step - 1])
        color("lightblue", 0.5)
        translate([slot_x(i), side_gap + s * (slab_w_max + side_gap), step_top(i)])
            rotate([0, lean, 0])
                translate([0.6, 0, -slot_depth])
                    cube([slab_t_max - 0.4, slab_w_max, slab_h]);
}

if (render_mode == "print") {
    linear_extrude(height = width) profile_2d();
} else {
    stand();
    slab_proxies();
}
