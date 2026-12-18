// Round key holder held together by a steel M2 bolt and hex nut.
//
// Plate A has a hex pocket that traps the nut and a loop for the car key
// ring. Plate B has a counterbore that hides the bolt head. By default there
// is no plastic rod: the keys sit directly on the 2 mm steel bolt, which fits
// through any key hole, and the plates clamp the stack. Printed spacer
// washers fill whatever height your keys don't, so the bolt always ends flush.
// Set rod_d above 0 to bring back a plastic sleeve around the bolt instead.
//
// Assembly: drop the nut into plate A's hex pocket, pass the bolt through
// plate B, then thread on keys and enough spacers to fill the gap, lay the
// stack on plate A and tighten the bolt into the nut with a hex key.
//
// All dimensions in millimetres. Open in OpenSCAD, pick `part`, F6, export STL.

/* [What to render] */
part = "print"; // ["print", "assembled", "plate_a", "plate_b", "spacers"]

/* [Main dimensions] */
plate_r    = 13;    // plate radius
rod_len    = 15;    // clear space between the plates (keys plus spacers)
rod_d      = 0;     // plastic sleeve diameter; 0 = none, keys sit on the bolt

/* [Spacers] */
spacer_t   = [1, 1, 2, 2, 4];  // fill any gap from 0 to 10 mm in 1 mm steps
spacer_d   = 6;                // spacer outer diameter

/* [Hardware] */
bolt_len   = 21;    // bolt length measured under the head
bolt_hole  = 2.4;   // clearance hole for the M2 shank
head_d     = 4.4;   // counterbore for the head (M2 socket or pan head, with play)
head_h     = 2.2;   // counterbore depth
nut_af     = 4.0;   // nut width across flats (M2 = 4.0)
nut_h      = 1.6;   // nut thickness (M2 = 1.6)
nut_play   = 0.3;   // extra width so the nut drops in

/* [Plates] */
plate_b_t  = 3.5;   // thickness of the head-side plate
floor_a    = 1.5;   // plastic between the nut pocket and the inner face

/* [Keyring loop] */
loop_hole_d = 5;    // hole for the car key ring
loop_wall   = 2.5;  // material around the hole

/* [Quality] */
$fn = 96;

eps = 0.01;

// Plate A is as thick as it needs to be for the bolt tip to end flush with
// its outer face, so nothing sharp sticks out.
plate_a_t    = bolt_len - (plate_b_t - head_h) - rod_len;
nut_pocket_h = plate_a_t - floor_a;

assert(nut_pocket_h >= nut_h + 0.2,
       "Bolt too short for these settings: reduce rod_len or plate_b_t");

// Disc with chamfered top and bottom edges.
module disc(r, t, c = 0.6) {
    hull() {
        cylinder(r1 = r - c, r2 = r, h = c);
        translate([0, 0, t - c]) cylinder(r1 = r, r2 = r - c, h = c);
    }
}

module plate_a() {
    loop_r = loop_hole_d / 2 + loop_wall;
    loop_x = plate_r + loop_hole_d / 2 + 0.8;

    difference() {
        union() {
            disc(plate_r, plate_a_t);
            // key ring tab, blended into the plate
            hull() {
                translate([plate_r - loop_r - 1, 0, 0]) cylinder(r = loop_r, h = plate_a_t);
                translate([loop_x, 0, 0])               cylinder(r = loop_r, h = plate_a_t);
            }
            // optional sleeve, with a fillet at the root
            if (rod_d > 0) translate([0, 0, plate_a_t - eps]) {
                cylinder(d1 = rod_d + 2, d2 = rod_d, h = 1);
                cylinder(d = rod_d, h = rod_len + eps);
            }
        }
        translate([loop_x, 0, -eps]) cylinder(d = loop_hole_d, h = plate_a_t + 2 * eps);
        // bolt hole through plate and sleeve
        translate([0, 0, -eps]) cylinder(d = bolt_hole, h = plate_a_t + rod_len + 2 * eps, $fn = 32);
        // hex pocket trapping the nut, open on the outer face
        translate([0, 0, -eps])
            cylinder(d = (nut_af + nut_play) / cos(30), h = nut_pocket_h + eps, $fn = 6);
    }
}

// Modelled in its assembled orientation: the inner face is at z = 0 and the
// counterbore opens on the top (outer) face.
module plate_b() {
    difference() {
        disc(plate_r, plate_b_t);
        translate([0, 0, -eps]) cylinder(d = bolt_hole, h = plate_b_t + 2 * eps, $fn = 32);
        translate([0, 0, plate_b_t - head_h]) cylinder(d = head_d, h = head_h + eps, $fn = 48);
    }
}

module spacer(t) {
    difference() {
        cylinder(d = spacer_d, h = t, $fn = 48);
        translate([0, 0, -eps]) cylinder(d = bolt_hole, h = t + 2 * eps, $fn = 32);
    }
}

module spacer_set() {
    for (i = [0 : len(spacer_t) - 1])
        translate([i * (spacer_d + 3), 0, 0]) spacer(spacer_t[i]);
}

if (part == "plate_a") plate_a();
else if (part == "plate_b") translate([0, 0, plate_b_t]) rotate([180, 0, 0]) plate_b();
else if (part == "spacers") spacer_set();
else if (part == "assembled") {
    color("SteelBlue") plate_a();
    color("Orange") translate([0, 0, plate_a_t + rod_len]) plate_b();
    // hardware, for checking the fit
    %translate([0, 0, plate_a_t + rod_len + plate_b_t - head_h]) {
        cylinder(d = 3.8, h = 2);
        translate([0, 0, -bolt_len]) cylinder(d = 2, h = bolt_len);
    }
    %translate([0, 0, nut_pocket_h - nut_h]) cylinder(d = nut_af / cos(30), h = nut_h, $fn = 6);
}
else { // print layout: both plates flat with their outer faces on the bed
    plate_a();
    translate([-(2 * plate_r + 6), 0, plate_b_t]) rotate([180, 0, 0]) plate_b();
    if (rod_d == 0) translate([-(2 * plate_r + 6), -(plate_r + spacer_d / 2 + 4), 0]) spacer_set();
}

echo(str("Plate A thickness: ", plate_a_t, " mm, nut pocket depth: ", nut_pocket_h, " mm"));
