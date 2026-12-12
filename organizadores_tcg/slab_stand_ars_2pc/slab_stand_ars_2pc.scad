// Display frame for 2 ARS graded slabs, side by side.
// Each slab slides in FROM THE TOP into its own bay: full-height side walls
// (protect the slab edges), a back plate and thin front lips form a channel on
// both sides, so the slab is held on every side but the top and the front stays
// open to show the card. The whole frame leans back 10 deg on a low foot.
//
// To take a slab out: pinch its faces through the U notch at the top of the
// back plate and pull up.
//
// ARS slab (user's measurement, 2026-12-11): 10 x 83.6 x 131.3 mm. It is much
// thicker and a bit wider/shorter than every other grader in the repo, so it
// fits none of the slab_modulo / slab_stand_escada grooves.
//
// Prints standing, exactly as it is displayed: no supports, no bridges (every
// wall runs bottom to top, the only overhang is the 10 deg lean, and the notch
// is open at the top).
//
// Export:
//   "C:/Program Files/OpenSCAD/openscad.com" -o <abs>/slab_stand_ars_2pc.stl <abs>/slab_stand_ars_2pc.scad
// Fit test (one bay, only 30 mm tall: checks thickness and width in a short print):
//   "C:/Program Files/OpenSCAD/openscad.com" -D slabs=1 -D rail_h=30 -o <abs>/teste.stl <abs>/slab_stand_ars_2pc.scad

render_mode = "print"; // "print" or "display" (with slab proxies)

// --- SLABS ---
slabs = 2;
slab_t = 10.0;
slab_w = 83.6;
slab_h = 131.3;
clearance_t = 1.0;        // the slab rests on the back plate, the slack stays in front
clearance_w = 1.0;        // 0.5/side

// --- FRAME (local axes: u = slab thickness, y = width, w = up along the slab) ---
lean = 10;                // degrees the frame leans back
slot_w = slab_t + clearance_t;      // 11.0
pocket_w = slab_w + clearance_w;    // 84.6
wall_t = 2.4;             // side walls and the divider between the bays
back_t = 2.0;             // back plate
lip_t = 2.0;              // front lip thickness
lip_w = 3.0;              // how far each lip reaches over the slab face
sill_h = 5;               // front lip across the bottom of each bay
rail_h = slab_h + 0.7;    // frame height above the slab bottom (slab top ends just below)
mouth = 0.8;              // 45 deg lead-in around the top of each bay
notch_w = 50;             // U notch in the back plate to pinch the slab
notch_d = 40;
notch_r = 10;

// --- FOOT ---
base_h = 8;
base_d = 60;              // depth at the bed
face_slope = 25;          // degrees the front/back faces slope inward
side_flare = 5;           // foot sticks out this much past the frame on each side
side_inset = 3;           // how much each end face slopes inward
front_land = 3;           // foot top in front of the frame
floor_t = 3;              // minimum material under the slab
corner_r = 4;
rib_t = 4;                // buttress ribs behind the frame, one per wall
rib_h = 25;
fn = 48;

frame_w = slabs * pocket_w + (slabs + 1) * wall_t;
frame_u1 = slot_w + back_t;         // back face of the frame (front face is -lip_t)
base_w = frame_w + 2 * side_flare;
inset = base_h * tan(face_slope);

// world position of the slab's front-bottom edge (local origin)
xs = inset + front_land + lip_t / cos(lean);
zs = floor_t + slot_w * sin(lean);

function bay_y(i) = wall_t + i * (pocket_w + wall_t);
// x of the frame's back face at world height z
function x_back(z) = xs + frame_u1 * cos(lean) + (z - zs + frame_u1 * sin(lean)) * tan(lean);

top_z = zs + rail_h * cos(lean) + lip_t * sin(lean);
echo(str("frame: ", base_w, " wide x ", base_d, " deep x ", top_z, " tall; back top at x=",
         x_back(top_z), " of ", base_d));
assert(x_back(top_z) <= base_d - 5, "frame leans past the foot: raise base_d");

module to_world() {
    translate([xs, side_flare, zs]) rotate([0, lean, 0]) children();
}

module rrect(d, w, r) {
    translate([r, r]) offset(r = r, $fn = fn) square([d - 2 * r, w - 2 * r]);
}

module foot() {
    hull() {
        linear_extrude(height = 0.01) rrect(base_d, base_w, corner_r);
        translate([inset, side_inset, base_h - 0.01])
            linear_extrude(height = 0.01)
                rrect(base_d - 2 * inset, base_w - 2 * side_inset, corner_r);
    }
}

// Triangular rib behind the frame, from the foot up to rib_h
module rib(y) {
    z1 = base_h + rib_h;
    translate([0, y + rib_t, 0]) rotate([90, 0, 0])
        linear_extrude(height = rib_t)
            polygon([[x_back(base_h) - 2, base_h - 0.5],
                     [base_d - inset - 1, base_h - 0.5],
                     [x_back(z1), z1],
                     [x_back(z1) - 2, z1]]);
}

module frame_solid() {
    to_world()
        translate([-lip_t, 0, -15])
            cube([lip_t + frame_u1, frame_w, 15 + rail_h]);
}

// Everything removed from one bay, in frame-local axes
module bay_cut(i) {
    y0 = bay_y(i);
    // the slab channel
    translate([0, y0, 0]) cube([slot_w, pocket_w, rail_h + 1]);
    // front window between the lips, above the sill
    translate([-lip_t - 1, y0 + lip_w, sill_h])
        cube([lip_t + 1.01, pocket_w - 2 * lip_w, rail_h + 1 - sill_h]);
    // lead-in at the top
    hull() {
        translate([0, y0, rail_h - mouth]) cube([slot_w, pocket_w, 0.01]);
        translate([-mouth, y0 - mouth, rail_h])
            cube([slot_w + 2 * mouth, pocket_w + 2 * mouth, 0.01]);
    }
    // U notch in the back plate (open at the top, round bottom corners)
    if (rail_h > notch_d + 20)
        translate([slot_w - 0.1, y0 + pocket_w / 2, rail_h - notch_d])
            rotate([90, 0, 90])
                linear_extrude(height = back_t + 0.2)
                    hull() {
                        for (s = [-1, 1])
                            translate([s * (notch_w / 2 - notch_r), notch_r])
                                circle(r = notch_r, $fn = fn);
                        translate([-notch_w / 2, notch_d]) square([notch_w, 1]);
                    }
}

module stand() {
    difference() {
        union() {
            foot();
            frame_solid();
            for (i = [0 : slabs])
                // centered on each wall, the two outer ones flush with the frame sides
                rib(side_flare + max(0, min(frame_w - rib_t,
                    i * (pocket_w + wall_t) + wall_t / 2 - rib_t / 2)));
        }
        to_world() for (i = [0 : slabs - 1]) bay_cut(i);
        translate([-50, -50, -50]) cube([base_d + 100, base_w + 100, 50]);
    }
}

module slab_proxies() {
    for (i = [0 : slabs - 1])
        color("lightblue", 0.5)
        to_world()
            translate([slot_w - slab_t, bay_y(i) + clearance_w / 2, 0])
                cube([slab_t, slab_w, slab_h]);
}

stand();
if (render_mode == "display") slab_proxies();
