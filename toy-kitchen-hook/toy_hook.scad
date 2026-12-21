// Small strap holder for a toy kitchen panel.
//
// An upside-down U clips over the top of the panel. On the front sits a
// short, blunt cradle with a rounded groove on top: the bag's strap drops into
// the groove and a low, rounded lip keeps it from sliding off. Nothing sticks
// out to a point, and every edge and corner is rounded.
//
// Print it lying on its side (as exported), so the layers follow the profile
// and the clip can flex onto the panel without cracking.
//
// All dimensions in millimetres. Open in OpenSCAD, F6, export STL.

/* [Panel] */
panel_t    = 9.4;   // thickness of the toy kitchen wall
fit_play   = 0.4;   // extra gap so it slides on; lower for a tighter grip

/* [Clip] */
wall       = 3;     // thickness of the clip
width      = 28;    // width along the panel edge
back_len   = 15;    // how far the back leg reaches down behind the panel
front_len  = 26;    // how far the front reaches down, cradle included

/* [Cradle] */
cradle_h   = 17;    // height of the cradle block
cradle_d   = 9;     // how far the cradle stands out from the clip
groove_w   = 3.5;   // width of the groove the strap drops into
groove_d   = 12;    // depth of the groove below the lip

/* [Rounding] */
round_r    = 1.4;   // outside corners of the side profile (must stay under wall / 2)
fillet_r   = 1;     // inside corners of the side profile
edge_r     = 1.5;   // rounding of the two side faces' edges
edge_steps = 10;    // smoothness of that rounding

$fn = 48;

gap = panel_t + fit_play;

assert(round_r < wall / 2, "round_r must be less than half of wall, or the clip disappears");
eps = 0.01;

// Side profile (x out from the wall, y up). The panel's back face is at
// x = 0, its front face at x = gap, its top at y = 0.
module profile_raw() {
    x0 = gap + wall;                  // front face of the clip
    yb = -front_len;                  // bottom of the cradle
    yt = yb + cradle_h;               // top of the lip
    gx = x0 + groove_w / 2 + 1;       // groove centre, 1 mm off the clip
    difference() {
        union() {
            translate([-wall, -back_len]) square([wall, back_len + wall]);  // back leg
            translate([-wall, 0])         square([gap + 2 * wall, wall]);   // bridge
            translate([gap, yb])          square([wall, front_len + wall]); // front leg
            translate([x0 - eps, yb])     square([cradle_d, cradle_h]);     // cradle
        }
        // round-bottomed groove, open at the top
        translate([gx, yt - groove_d + groove_w / 2]) {
            circle(d = groove_w);
            translate([-groove_w / 2, 0]) square([groove_w, cradle_h]);
        }
    }
}

// Round the outside corners, then fillet the inside ones.
module profile() {
    offset(r = -fillet_r) offset(delta = fillet_r)
        offset(r = round_r) offset(delta = -round_r)
            profile_raw();
}

// Extrude the profile with every edge of both side faces rounded, built as
// thin slices whose outline steps in along a quarter circle.
module rounded_extrude(h, r, n) {
    for (i = [0 : n - 1]) {
        z  = (i + 0.5) / n * r;                       // slice mid-height
        in = r - sqrt(r * r - (r - z) * (r - z));     // inset at that height
        for (zz = [i * r / n, h - (i + 1) * r / n])
            translate([0, 0, zz])
                linear_extrude(r / n + eps) offset(delta = -in) profile();
    }
    translate([0, 0, r - eps]) linear_extrude(h - 2 * r + 2 * eps) profile();
}

// Lying on its side for printing.
if (is_undef(skip_main)) rounded_extrude(width, edge_r, edge_steps);
