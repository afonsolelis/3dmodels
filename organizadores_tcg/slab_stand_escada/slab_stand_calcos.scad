// Calcos (shims) for slab_stand_escada
// The stand's groove is 8.6 mm wide (slab_t_max 7.4 + 1.2) so every brand fits;
// thin slabs rattle in it. A shim drops into the groove against the FRONT wall
// and takes up the extra width, so the slab sits snug against the back wall.
// A tab sticks out of the groove (with the brand name, facing forward) to pull
// it out again. One shim per brand on a single plate, printed flat.
//
// Export:
//   "C:/Program Files/OpenSCAD/openscad.com" -o <abs>/slab_stand_calcos.stl <abs>/slab_stand_calcos.scad

// --- STAND GROOVE (must match slab_stand_escada.scad) ---
slot_w = 7.4 + 1.2;       // groove width
slot_depth = 12;          // groove depth along the lean

// --- SHIM ---
fit = 0.3;                // total slide clearance left for the slab
layer = 0.2;              // thickness rounded DOWN to whole layers (looser, never tighter)
shim_len = 76;            // along the groove; slabs are 80-80.3 wide
tab_h = 7;                // part above the groove mouth (grab tab + label)
shim_h = slot_depth + tab_h;
corner_r = 1;

// --- LABEL ---
font = "Liberation Sans:style=Bold";
text_size = 4.5;
text_emboss = 0.4;

gap = 3;                  // spacing between shims on the plate

// [brand, measured slab thickness] (from the repo's slab boxes)
brands = [
    ["PSA",     6.2],
    ["GRADD",   6.2],
    ["MANAFIX", 6.2],
    ["GBA",     7.1],
    ["AGS",     7.2],
    ["CGC",     7.4],
    ["PCG",     7.5],
];

function shim_t(slab_t) = floor((slot_w - slab_t - fit) / layer + 1e-6) * layer;

module rounded_rect(w, h, r) {
    offset(r = r) offset(delta = -r) square([w, h]);
}

module shim(name, slab_t) {
    t = shim_t(slab_t);
    assert(t >= 0.6, str(name, ": shim too thin (", t, " mm)"));
    echo(str(name, " slab ", slab_t, " mm -> shim ", t, " mm"));
    linear_extrude(height = t) rounded_rect(shim_len, shim_h, corner_r);
    // label on the tab only (stays out of the groove); install with text facing forward
    translate([shim_len / 2, slot_depth + tab_h / 2, t - 0.01])
        linear_extrude(height = text_emboss + 0.01)
            text(str(name, "  ", t), size = text_size, font = font,
                 halign = "center", valign = "center");
}

for (i = [0 : len(brands) - 1])
    translate([0, i * (shim_h + gap), 0])
        shim(brands[i][0], brands[i][1]);
